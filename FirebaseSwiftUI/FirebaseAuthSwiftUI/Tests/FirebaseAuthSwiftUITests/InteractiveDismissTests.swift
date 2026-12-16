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

@testable import FirebaseAuthSwiftUI
import Testing

@Suite("Auth sheet dismissal")
struct InteractiveDismissTests {
  @Test("Swipe to dismiss follows interactiveDismissEnabled outside sign-in")
  func swipeFollowsOption() {
    let enabled = AuthConfiguration()
    let disabled = AuthConfiguration(interactiveDismissEnabled: false)
    #expect(!enabled.blocksInteractiveDismiss(while: .unauthenticated))
    #expect(!enabled.blocksInteractiveDismiss(while: .authenticated))
    #expect(disabled.blocksInteractiveDismiss(while: .unauthenticated))
    #expect(disabled.blocksInteractiveDismiss(while: .authenticated))
  }

  @Test("Swipe to dismiss is blocked while signing in, whatever the option")
  func swipeBlockedWhileSigningIn() {
    #expect(AuthConfiguration().blocksInteractiveDismiss(while: .authenticating))
    #expect(
      AuthConfiguration(interactiveDismissEnabled: false)
        .blocksInteractiveDismiss(while: .authenticating)
    )
  }

  @Test("The close button is disabled only while signing in")
  func closeButtonBlockedOnlyWhileSigningIn() {
    #expect(AuthConfiguration.blocksClosing(while: .authenticating))
    #expect(!AuthConfiguration.blocksClosing(while: .unauthenticated))
    #expect(!AuthConfiguration.blocksClosing(while: .authenticated))
  }
}
