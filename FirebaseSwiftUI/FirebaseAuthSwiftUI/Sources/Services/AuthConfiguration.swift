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
import Foundation
import SwiftUI

public struct AuthConfiguration {
  public let logo: ImageResource?
  public let languageCode: String?
  /// Hides the close button on the auth sheet. Users can still swipe the sheet away unless
  /// ``interactiveDismissEnabled`` is also `false`.
  public let shouldHideCancelButton: Bool
  /// Whether users can swipe down to dismiss the auth sheet. Defaults to `true`. For mandatory
  /// sign-in, set this to `false` along with ``shouldHideCancelButton``.
  public let interactiveDismissEnabled: Bool
  public let shouldAutoUpgradeAnonymousUsers: Bool
  public let legacyFetchSignInWithEmail: Bool
  public let customStringsBundle: Bundle?
  public let tosUrl: URL?
  public let privacyPolicyUrl: URL?
  public let emailLinkSignInActionCodeSettings: ActionCodeSettings?
  public let verifyEmailActionCodeSettings: ActionCodeSettings?

  // MARK: - MFA Configuration

  public let mfaEnabled: Bool
  public let allowedSecondFactors: Set<SecondFactorType>
  public let mfaIssuer: String

  public init(logo: ImageResource? = nil,
              languageCode: String? = nil,
              shouldHideCancelButton: Bool = false,
              interactiveDismissEnabled: Bool = true,
              shouldAutoUpgradeAnonymousUsers: Bool = false,
              legacyFetchSignInWithEmail: Bool = false,
              customStringsBundle: Bundle? = nil,
              tosUrl: URL? = nil,
              privacyPolicyUrl: URL? = nil,
              emailLinkSignInActionCodeSettings: ActionCodeSettings? = nil,
              verifyEmailActionCodeSettings: ActionCodeSettings? = nil,
              mfaEnabled: Bool = false,
              allowedSecondFactors: Set<SecondFactorType> = [.sms, .totp],
              mfaIssuer: String = "Firebase Auth") {
    self.logo = logo
    self.shouldHideCancelButton = shouldHideCancelButton
    self.interactiveDismissEnabled = interactiveDismissEnabled
    self.shouldAutoUpgradeAnonymousUsers = shouldAutoUpgradeAnonymousUsers
    self.legacyFetchSignInWithEmail = legacyFetchSignInWithEmail
    self.customStringsBundle = customStringsBundle
    self.languageCode = languageCode
    self.tosUrl = tosUrl
    self.privacyPolicyUrl = privacyPolicyUrl
    self.emailLinkSignInActionCodeSettings = emailLinkSignInActionCodeSettings
    self.verifyEmailActionCodeSettings = verifyEmailActionCodeSettings
    self.mfaEnabled = mfaEnabled
    self.allowedSecondFactors = allowedSecondFactors
    self.mfaIssuer = mfaIssuer
  }

  /// Whether the auth sheet's close button is disabled in `state`. Closing while
  /// `authenticationState` is `.authenticating` would lose that sign-in's result or error with
  /// the sheet.
  static func blocksClosing(while state: AuthenticationState) -> Bool {
    state == .authenticating
  }

  /// Whether the auth sheet blocks swipe to dismiss in `state`: when the app turned it off with
  /// ``interactiveDismissEnabled``, and whenever ``blocksClosing(while:)`` holds.
  func blocksInteractiveDismiss(while state: AuthenticationState) -> Bool {
    !interactiveDismissEnabled || Self.blocksClosing(while: state)
  }
}
