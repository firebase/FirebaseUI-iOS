// Copyright 2025 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import FirebaseAuth
@testable import FirebaseAuthSwiftUI
import Foundation
import Observation
import Testing

private struct CancelledError: Error {}

/// A provider whose own sign-in UI the user cancels, noting the state while it was showing.
@MainActor
private final class CancelledCredentialProvider: CredentialAuthProviderSwift {
  weak var service: AuthService?
  var stateDuringSignIn: AuthenticationState?

  func createAuthCredential() async throws -> AuthCredential {
    stateDuringSignIn = service?.authenticationState
    throw CancelledError()
  }
}

/// Records `service.authenticationState` from `start()` until `stop()`, without repeats. Each
/// change is read on the main actor's next turn, so a change made in the same turn as `stop()`
/// is not recorded.
@MainActor
private final class StateRecorder {
  private let service: AuthService
  private(set) var states: [AuthenticationState] = []
  private var isStopped = false

  init(service: AuthService) {
    self.service = service
  }

  func start() {
    guard !isStopped else { return }
    record()
    track()
  }

  func stop() {
    isStopped = true
  }

  private func record() {
    if states.last != service.authenticationState {
      states.append(service.authenticationState)
    }
  }

  private func track() {
    withObservationTracking {
      _ = service.authenticationState
    } onChange: { [weak self] in
      Task { @MainActor in
        guard let self, !self.isStopped else { return }
        self.record()
        self.track()
      }
    }
  }
}

/// Runs `work` and returns the ``AuthenticationState``s seen while it was in flight, without
/// repeats. A state held across a suspension in `work` can't be missed. Changes are observed
/// rather than polled, because keeping the main actor busy starves the emulator requests on CI.
@MainActor
private func recordStates(of service: AuthService,
                          during work: @escaping @MainActor @Sendable () async throws -> Void)
  async -> (states: [AuthenticationState], error: Error?) {
  let recorder = StateRecorder(service: service)
  let task = Task { @MainActor in
    defer { recorder.stop() }
    try await work()
  }
  // Lets `work` run up to its first suspension, so the state it starts with is the first one seen.
  await Task.yield()
  recorder.start()
  do {
    try await task.value
    return (recorder.states, nil)
  } catch {
    return (recorder.states, error)
  }
}

/// Every sign-in in flight shows as ``AuthenticationState/authenticating``, so the sheet shows
/// its progress overlay and stays open until the result or error arrives.
@Suite(.serialized)
@MainActor
struct AuthenticatingStateTests {
  private func makeService(configuration: AuthConfiguration = AuthConfiguration()) async throws
    -> AuthService {
    configureFirebaseIfNeeded()
    try await clearAuthEmulatorState()
    try? Auth.auth().signOut()
    let service = AuthService(configuration: configuration)
    service.currentUser = nil
    service.updateAuthenticationState()
    return service
  }

  @Test
  func credentialProviderIsAuthenticatingUntilCancelled() async throws {
    let service = try await makeService()
    let provider = CancelledCredentialProvider()
    provider.service = service

    await #expect(throws: CancelledError.self) {
      try await service.signIn(provider)
    }

    #expect(provider.stateDuringSignIn == .authenticating)
    #expect(service.authenticationState == .unauthenticated)
  }

  @Test
  func emailLinkSignInIsAuthenticating() async throws {
    let settings = makeEmailLinkActionCodeSettings()
    let service = try await makeService(
      configuration: AuthConfiguration(emailLinkSignInActionCodeSettings: settings)
    )
    .withEmailLinkSignIn()
    let email = createEmail()
    try await service.sendEmailSignInLink(email: email)
    let link = try await fetchEmailSignInLinkFromEmulator(email: email)

    let (states, error) = await recordStates(of: service) {
      try await service.handleSignInLink(url: link)
    }

    #expect(error == nil)
    // The link waits on its own task first, so only the sign-in itself is checked. The auth
    // listener may report the user before the sign-in call returns.
    let signingIn = states.drop { $0 != .authenticating }
    #expect([[.authenticating], [.authenticating, .authenticated]].contains(Array(signingIn)))
    // Signed in as soon as the call returns, without waiting for the listener.
    #expect(service.authenticationState == .authenticated)
    try await service.signOut()
  }

  @Test
  func passwordSignUpAndSignInAreSignedInOnReturn() async throws {
    let service = try await makeService()
    let email = createEmail()

    // Signed in as soon as each call returns, without waiting for the listener.
    try await service.createUser(email: email, password: kPassword)
    #expect(service.authenticationState == .authenticated)
    try await service.signOut()

    let (states, error) = await recordStates(of: service) {
      _ = try await service.signIn(email: email, password: kPassword)
    }
    #expect(error == nil)
    #expect(states.first == .authenticating)
    #expect(service.authenticationState == .authenticated)
    try await service.signOut()
  }

  @Test
  func failedEmailLinkConfirmationIsAuthenticatingThenSignedOut() async throws {
    let settings = makeEmailLinkActionCodeSettings()
    let service = try await makeService(
      configuration: AuthConfiguration(emailLinkSignInActionCodeSettings: settings)
    )
    .withEmailLinkSignIn()
    let email = createEmail()
    try await service.sendEmailSignInLink(email: email)
    let link = try await fetchEmailSignInLinkFromEmulator(email: email)
    // Another device has no stored email for the link, so it waits for confirmation.
    service.emailLink = nil
    await #expect(throws: AuthServiceError.self) {
      try await service.handleSignInLink(url: link)
    }

    // The link was sent to another address, so the emulator rejects it.
    let (states, error) = await recordStates(of: service) {
      try await service.confirmEmailLinkSignIn(email: createEmail())
    }

    #expect(error != nil)
    #expect(states == [.authenticating])
    #expect(service.authenticationState == .unauthenticated)
  }

  @Test
  func legacyRecoveryLookupIsAuthenticating() async throws {
    let email = createEmail()
    let service = try await makeService(
      configuration: AuthConfiguration(legacyFetchSignInWithEmail: true)
    )
    .withEmailSignIn()
    try await createEmailLinkOnlyUser(email: email)
    _ = service.withEmailLinkSignIn()

    let (states, error) = await recordStates(of: service) {
      _ = try await service.signIn(email: email, password: kPassword)
    }

    guard case .legacySignInRecoveryPresented = error as? AuthServiceError else {
      Issue.record("Expected legacy recovery, got \(String(describing: error))")
      return
    }
    // Recovery looks up the address after the password sign-in fails; the sheet stays busy
    // until that is done too, rather than dropping back to signed out in between.
    #expect(states == [.authenticating])
    #expect(service.authenticationState == .unauthenticated)
    #expect(service.legacySignInRecovery?.email == email)
  }

  @Test
  func mfaSignInIsAuthenticatingThroughEachStep() async throws {
    let service = try await makeService()
    let email = createEmail()
    let phoneNumber = "+1555123\(Int.random(in: 1000 ... 9999))"
    try await service.createUser(email: email, password: kPassword)
    try await waitForStateChange { service.currentUser != nil }
    try await enrollSMSSecondFactor(email: email, password: kPassword, phoneNumber: phoneNumber)
    try await service.signOut()

    // The password step ends signed out, waiting for the second factor.
    let outcome = try await service.signIn(email: email, password: kPassword)
    guard case .mfaRequired = outcome else {
      Issue.record("Expected .mfaRequired, got \(outcome)")
      return
    }
    #expect(service.authenticationState == .unauthenticated)

    // A wrong code goes back to signed out and keeps the challenge for another try.
    let verificationId = try await service.resolveSmsChallenge(hintIndex: 0)
    let failed = await recordStates(of: service) {
      try await service.resolveSignIn(code: "000000", hintIndex: 0,
                                      verificationId: verificationId)
    }
    #expect(failed.error != nil)
    #expect(failed.states == [.authenticating])
    #expect(service.authenticationState == .unauthenticated)

    let code = try await fetchLatestSMSCode(for: phoneNumber)
    let resolved = await recordStates(of: service) {
      try await service.resolveSignIn(code: code, hintIndex: 0, verificationId: verificationId)
    }
    #expect(resolved.error == nil)
    // The auth listener may report the user before the sign-in call returns.
    #expect([[.authenticating], [.authenticating, .authenticated]].contains(resolved.states))
    #expect(service.authenticationState == .authenticated)
    try await service.signOut()
  }

  @Test
  func mfaReauthenticationLeavesSignedInUserSignedIn() async throws {
    let service = try await makeService()
    let email = createEmail()
    let phoneNumber = "+1555123\(Int.random(in: 1000 ... 9999))"
    try await service.createUser(email: email, password: kPassword)
    try await waitForStateChange { service.authenticationState == .authenticated }
    try await enrollSMSSecondFactor(email: email, password: kPassword, phoneNumber: phoneNumber)

    let credential = EmailAuthProvider.credential(withEmail: email, password: kPassword)
    do {
      try await service.reauthenticate(with: credential)
      Issue.record("Expected a second factor to be required")
    } catch AuthServiceError.multiFactorReauthenticationRequired {}
    let verificationId = try await service.resolveSmsChallenge(hintIndex: 0)
    let code = try await fetchLatestSMSCode(for: phoneNumber)

    // The sheet keeps showing the signed-in screen rather than the picker's overlay.
    let (states, error) = await recordStates(of: service) {
      try await service.resolveSignIn(code: code, hintIndex: 0, verificationId: verificationId)
    }

    #expect(error == nil)
    #expect(states == [.authenticated])
    try await service.signOut()
  }
}
