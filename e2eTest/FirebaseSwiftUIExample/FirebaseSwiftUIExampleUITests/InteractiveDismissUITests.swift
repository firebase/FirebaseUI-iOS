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

import XCTest

/// `AuthConfiguration.interactiveDismissEnabled` decides whether a swipe down closes the auth
/// sheet.
final class InteractiveDismissUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  private func launchAndSwipeDownSheet(interactiveDismissEnabled: Bool) -> XCUIApplication {
    let app = createTestApp(interactiveDismissEnabled: interactiveDismissEnabled)
    app.launch()

    let emailField = app.textFields["email-field"]
    XCTAssertTrue(emailField.waitForExistence(timeout: 10), "Auth sheet should show")

    // Drag from the sheet's own navigation bar, so the gesture lands on the sheet on any device.
    let navigationBar = app.navigationBars.firstMatch
    // Wait for the sheet to finish presenting, so the drag isn't lost mid-animation.
    XCTAssertTrue(
      waitForElementToBecomeHittable(navigationBar, timeout: 10),
      "Sheet should have a hittable nav bar"
    )
    let start = navigationBar.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
    let bottom = app.windows.firstMatch
      .coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98))
    start.press(forDuration: 0.1, thenDragTo: bottom)
    return app
  }

  @MainActor
  func testSwipeDownDismissesSheetByDefault() {
    let app = launchAndSwipeDownSheet(interactiveDismissEnabled: true)

    let emailField = app.textFields["email-field"]
    let gone = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: emailField)
    wait(for: [gone], timeout: 5)
    XCTAssertTrue(
      waitForElementToBecomeHittable(app.staticTexts["Hello, world!"], timeout: 5),
      "The app's own content should show once the sheet is dismissed"
    )
  }

  @MainActor
  func testSwipeDownKeepsSheetWhenDisabled() {
    let app = launchAndSwipeDownSheet(interactiveDismissEnabled: false)

    // Give a dismissal time to happen; the sheet should still be there afterwards.
    let gone = XCTNSPredicateExpectation(
      predicate: NSPredicate(format: "exists == false"),
      object: app.textFields["email-field"]
    )
    XCTAssertEqual(XCTWaiter().wait(for: [gone], timeout: 3), .timedOut)
    XCTAssertTrue(
      app.textFields["email-field"].isHittable,
      "Swipe down should not close the sheet when interactiveDismissEnabled is false"
    )
  }
}
