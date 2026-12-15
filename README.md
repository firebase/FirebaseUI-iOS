# FirebaseUI for iOS — UI Bindings for Firebase

![Database](https://github.com/firebase/FirebaseUI-iOS/actions/workflows/database.yml/badge.svg) ![Firestore](https://github.com/firebase/FirebaseUI-iOS/actions/workflows/firestore.yml/badge.svg) ![Storage](https://github.com/firebase/FirebaseUI-iOS/actions/workflows/storage.yml/badge.svg) ![SwiftUI Auth](https://github.com/firebase/FirebaseUI-iOS/actions/workflows/swiftui-auth.yml/badge.svg) ![Samples](https://github.com/firebase/FirebaseUI-iOS/actions/workflows/sample.yml/badge.svg)

FirebaseUI is an open-source library for iOS that allows you to quickly connect common UI elements to the [Firebase](https://firebase.google.com?utm_source=FirebaseUI-iOS) database for data storage, allowing views to be updated in realtime as they change, and providing simple interfaces for common tasks like displaying lists or collections of items.

Additionally, FirebaseUI provides modern SwiftUI authentication components that simplify Firebase authentication by integrating with common identity providers like Facebook, Twitter, Google, and Apple.

FirebaseUI clients are also available for [Android](https://github.com/firebase/FirebaseUI-Android) and [web](https://github.com/firebase/firebaseui-web).

![](https://raw.githubusercontent.com/firebase/FirebaseUI-iOS/main/samples/demo.gif)

## Installing FirebaseUI for iOS

FirebaseUI supports iOS 17.0+ and Xcode 26.2+.

### Swift Package Manager

FirebaseUI is distributed through Swift Package Manager only. CocoaPods is no longer supported.

1. In Xcode, go to File > Add Package Dependencies
2. Enter the repository URL: `https://github.com/firebase/FirebaseUI-iOS`
3. Select the modules you need:
   - `FirebaseAuthSwiftUI` - Core SwiftUI authentication
   - `FirebaseGoogleSwiftUI` - Google Sign-In
   - `FirebaseFacebookSwiftUI` - Facebook Login
   - `FirebasePhoneAuthSwiftUI` - Phone Authentication
   - `FirebaseAppleSwiftUI` - Sign in with Apple
   - `FirebaseTwitterSwiftUI` - Twitter Login
   - `FirebaseOAuthSwiftUI` - Generic OAuth providers
   - `FirebaseDatabaseUI` - UIKit data binding for Realtime Database
   - `FirebaseFirestoreUI` - UIKit data binding for Cloud Firestore
   - `FirebaseStorageUI` - UIKit image loading for Cloud Storage (`FirebaseStorageUISwift` for Swift clients)

## Documentation

The READMEs for components of FirebaseUI can be found in their respective project folders.

### SwiftUI Components
- [SwiftUI Authentication](FirebaseSwiftUI/README.md)

### UIKit Data Binding Components
- [Database](FirebaseDatabaseUI/README.md)
- [Firestore](FirebaseFirestoreUI/README.md)
- [Storage](FirebaseStorageUI/README.md)

## Local Setup

If you'd like to contribute to FirebaseUI for iOS, you'll need to run the following commands to get your environment set up:

```bash
$ git clone https://github.com/firebase/FirebaseUI-iOS.git
$ cd FirebaseUI-iOS

# For SwiftUI components (uses Swift Package Manager)
$ cd samples/swiftui/FirebaseSwiftUISample
$ open FirebaseSwiftUISample.xcodeproj
$ cd ../../..

# For UIKit data binding components, run a module's unit tests (needs xcpretty: gem install xcpretty)
$ ./test.sh FirebaseDatabaseUI # or FirebaseFirestoreUI, FirebaseStorageUI
```

## Sample Projects

FirebaseUI includes several sample projects demonstrating different features:

### SwiftUI Authentication Sample

Located in `samples/swiftui/FirebaseSwiftUISample/`, this sample demonstrates the modern SwiftUI authentication components.

**Configuration:**
1. Download `GoogleService-Info.plist` from [Firebase Console](https://console.firebase.google.com)
2. Copy it to the sample project folder
3. Update URL Types (for OAuth providers) in `Project Settings -> Info tab -> Url Types`:
   - `REVERSED_CLIENT_ID` (from `GoogleService-Info.plist`) - Required for Google Sign-In
   - `fb{your-app-id}` - Required for Facebook Login
4. For Facebook Login, update `Info.plist` with `FacebookAppID` and enable Keychain Sharing

### UIKit Database & Storage Samples

Located in `samples/objc/` and `samples/swift/`, these samples demonstrate FirebaseUI's data binding capabilities for Realtime Database and Storage.

**Configuration:**
1. Download `GoogleService-Info.plist` from [Firebase Console](https://console.firebase.google.com)
2. Copy it to `samples/objc/GoogleService-Info.plist` or `samples/swift/GoogleService-Info.plist`
3. Open `FirebaseUI-demo-objc.xcodeproj` or `FirebaseUI-demo-swift.xcodeproj`
4. Configure your Firebase Database and Storage in the Firebase Console
5. For the Chat sample, enable anonymous authentication in Firebase Console
6. For the Storage sample, configure appropriate [Storage Security Rules](https://firebase.google.com/docs/storage/security/start#sample-rules)

## Contributing to FirebaseUI

### Contributor License Agreements

We'd love to accept your sample apps and patches! Before we can take them, we
have to jump a couple of legal hurdles.

Please fill out either the individual or corporate Contributor License Agreement
(CLA).

  * If you are an individual writing original source code and you're sure you
    own the intellectual property, then you'll need to sign an [individual CLA]
    (https://developers.google.com/open-source/cla/individual).
  * If you work for a company that wants to allow you to contribute your work,
    then you'll need to sign a [corporate CLA]
    (https://developers.google.com/open-source/cla/corporate).

Follow either of the two links above to access the appropriate CLA and
instructions for how to sign and return it. Once we receive it, we'll be able to
accept your pull requests.

### Contribution Process

1. Submit an issue describing your proposed change to the repo in question.
1. The repo owner will respond to your issue promptly.
1. If your proposed change is accepted, and you haven't already done so, sign a
   Contributor License Agreement (see details above).
1. Fork the desired repo, develop and test your code changes.
1. Ensure that your code adheres to the existing style of the library to which
   you are contributing.
1. Ensure that your code has an appropriate set of unit tests which all pass.
1. Submit a pull request
