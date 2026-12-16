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

//
//  ContentView.swift
//  FirebaseSwiftUIExample
//
//  Created by Russell Wheatley on 23/04/2025.
//

import FirebaseAppleSwiftUI
import FirebaseAuth
import FirebaseAuthSwiftUI
import FirebaseFacebookSwiftUI
import FirebaseGoogleSwiftUI
import FirebaseOAuthSwiftUI
import FirebasePhoneAuthSwiftUI
import FirebaseTwitterSwiftUI
import SwiftUI

struct TestView: View {
  let authService: AuthService

  init() {
    Auth.auth().useEmulator(withHost: "localhost", port: 9099)
    // Signed out synchronously: a deferred Task would land mid-presentation and mutate
    // observable auth state while the auth picker sheet is still animating in.
    try? signOut()
    if anonymousSignInEnabled {
      Auth.auth().signInAnonymously()
    }

    let isMfaEnabled = ProcessInfo.processInfo.arguments.contains("--mfa-enabled")
    let legacyFetchSignInEnabled = ProcessInfo.processInfo.arguments.contains(
      "--legacy-fetch-sign-in-enabled"
    )
    let interactiveDismissEnabled = !ProcessInfo.processInfo.arguments.contains(
      "--interactive-dismiss-disabled"
    )

    let actionCodeSettings = ActionCodeSettings()
    actionCodeSettings.handleCodeInApp = true
    actionCodeSettings
      .url = URL(string: "https://flutterfire-e2e-tests.firebaseapp.com")
    actionCodeSettings.linkDomain = "flutterfire-e2e-tests.firebaseapp.com"
    actionCodeSettings.setIOSBundleID(Bundle.main.bundleIdentifier!)
    let configuration = AuthConfiguration(
      interactiveDismissEnabled: interactiveDismissEnabled,
      legacyFetchSignInWithEmail: legacyFetchSignInEnabled,
      tosUrl: URL(string: "https://example.com/tos"),
      privacyPolicyUrl: URL(string: "https://example.com/privacy"),
      emailLinkSignInActionCodeSettings: actionCodeSettings,
      mfaEnabled: isMfaEnabled
    )

    let args = ProcessInfo.processInfo.arguments

    // Configure providers based on launch arguments
    if args.contains("--no-providers") {
      // No providers enabled - just base AuthService
      authService = AuthService(configuration: configuration)
    } else {
      // Enable all providers
      authService = AuthService(configuration: configuration)
        .withGoogleSignIn()
        .withPhoneSignIn()
        .withAppleSignIn()
        .withTwitterSignIn()
        .withOAuthSignIn(OAuthProviderSwift.github())
        .withOAuthSignIn(OAuthProviderSwift.microsoft())
        .withOAuthSignIn(OAuthProviderSwift.yahoo())
        .withFacebookSignIn()
        .withEmailSignIn(requireDisplayName: args.contains("--require-display-name"))
        .withEmailLinkSignIn()
    }
    authService.isPresented = true
  }

  var body: some View {
    authPicker
      .environment(authService)
  }

  /// `--custom-picker` swaps the stock first screen for one with separate email sign-in and
  /// create-account buttons, so UI tests can drive the pushed `SignInView` and `SignUpView`.
  @ViewBuilder
  private var authPicker: some View {
    if ProcessInfo.processInfo.arguments.contains("--custom-picker") {
      AuthPickerView {
        Text("Hello, world!")
      }
      .pickerContent { picker in
        ScrollView {
          VStack(spacing: 16) {
            Button("Sign in with email", action: picker.goToEmailSignIn)
              .accessibilityIdentifier("custom-email-sign-in-button")
            Button("Create account", action: picker.goToEmailSignUp)
              .accessibilityIdentifier("custom-create-account-button")
            DefaultAuthMethodPicker()
          }
          .padding()
        }
      }
    } else {
      AuthPickerView {
        Text("Hello, world!")
      }
    }
  }
}
