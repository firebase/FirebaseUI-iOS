import FirebaseAuthSwiftUI
import Testing

@Suite("Interactive dismiss")
struct InteractiveDismissTests {
  @Test("Swipe to dismiss is allowed by default")
  func allowedByDefault() {
    #expect(AuthConfiguration().interactiveDismissEnabled)
  }

  @Test("Swipe to dismiss can be turned off")
  func canBeTurnedOff() {
    #expect(!AuthConfiguration(interactiveDismissEnabled: false).interactiveDismissEnabled)
  }
}
