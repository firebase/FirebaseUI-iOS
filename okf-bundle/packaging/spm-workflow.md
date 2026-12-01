---
type: Reference
title: SPM distribution workflow
description: Durable rules for Swift Package Manager products, source ownership, and release scripts.
tags: [spm, packaging, distribution, workflow]
timestamp: 2026-07-31T00:00:00Z
---

# SPM distribution workflow

FirebaseUI-iOS ships through **Swift Package Manager only** (`Package.swift`). CocoaPods is not supported: the repo has no podspecs, Podfiles, or `Gemfile`.

Ephemeral tracking: [SPM work queue](spm-work-queue.md). Policy for queues: [documentation policy](../documentation-policy.md).

## Product matrix

| Product | Consumer path | Sources | Min iOS (approx.) |
|---------|---------------|---------|-------------------|
| `FirebaseAuthSwiftUI` + provider libs (`FirebaseGoogleSwiftUI`, `FirebaseFacebookSwiftUI`, `FirebasePhoneAuthSwiftUI`, `FirebaseAppleSwiftUI`, `FirebaseTwitterSwiftUI`, `FirebaseOAuthSwiftUI`) | **SPM only** (`Package.swift`) | `FirebaseSwiftUI/**` | iOS 17+ (package platforms) |
| `FirebaseAuthUIComponents` | SPM product (shared UI components for Auth) | `FirebaseSwiftUI/FirebaseAuthUIComponents` | iOS 17+ |
| `FirebaseDatabaseUI` | SPM product | `FirebaseDatabaseUI/Sources` | iOS 17+ (package platforms) |
| `FirebaseFirestoreUI` | SPM product | `FirebaseFirestoreUI/Sources` | iOS 17+ (package platforms) |
| `FirebaseStorageUI` | SPM product | `FirebaseStorageUI/Sources` | iOS 17+ (package platforms) |
| `FirebaseStorageUISwift` | **SPM product** (Swift bridge; depends on `FirebaseStorageUI`) | `FirebaseStorageUI/SwiftBridge` | iOS 17+ (package platforms) |

Canonical consumer docs: [`README.md`](../../README.md), [`GETTING_STARTED.md`](../../GETTING_STARTED.md), [`FirebaseSwiftUI/README.md`](../../FirebaseSwiftUI/README.md).

## Rules

1. **SPM only.** Do not reintroduce podspecs, Podfiles, `Gemfile`, or `.xcworkspace` test harnesses ([Dist-AD-5](#decision-log-durable)).
2. **UIKit module tests run through the package.** Unit tests for `Firebase*UI/Sources` are `Package.swift` test targets; commands live in [running tests](../testing/running-tests.md#distribution-path-gate-blocking).
3. **One source tree per module.** `Package.swift` targets point at the module `Sources` directories; do not duplicate sources.
4. **Versioning and releases:**
   - SwiftUI Auth package version stamp:
     [`release-swift.sh`](../../release-swift.sh) updates
     `FirebaseSwiftUI/FirebaseAuthSwiftUI/Sources/Version.swift` (human-driven;
     agents need explicit user request).
   - Changelog: before tagging a release, make sure [`CHANGELOG.md`](../../CHANGELOG.md)
     has an entry for the version, with breaking changes listed first under a
     **Breaking:** prefix.
5. **Swift language mode:** SwiftUI Auth targets set `.swiftLanguageMode(.v6)` in `Package.swift`. Do not silently relax to silence concurrency errors — fix or record an accepted exception.

## `Package.swift` ownership

- Tools version / package name: `FirebaseUI`
- Platforms: `.iOS(.v17)`
- UIKit SPM targets use ObjC `publicHeadersPath` + header search paths — preserve these when moving files
- Storage exposes both `FirebaseStorageUI` (ObjC product) and `FirebaseStorageUISwift` (Swift bridge **product**)

- UIKit module test targets live next to each module (`Firebase*UI/Firebase*UITests`); they add no test-only package dependencies (OCMock cannot be a versioned SPM dependency because its manifest uses `unsafeFlags`)
- UIKit samples (`samples/objc`, `samples/swift`) consume the package through a local package reference (`../..`)

## Decision log (durable)

| ID | Decision | Status |
|----|----------|--------|
| Dist-AD-1 | SwiftUI Auth ships via SPM; UIKit Database/Firestore/Storage remain CocoaPods-supported and SPM-listed | Superseded by Dist-AD-5 |
| Dist-AD-2 | Shared UIKit sources must pass both CocoaPods `./test.sh` and CI SPM scheme jobs when changed | Superseded by Dist-AD-5 |
| Dist-AD-3 | Agents do not run trunk/release scripts without explicit user request | Accepted |
| Dist-AD-4 | Starting with Firebase 13 and FirebaseUI-iOS 16.2, CocoaPods podspecs are frozen and no longer published to trunk | Superseded by Dist-AD-5 |
| Dist-AD-5 | CocoaPods support is dropped: podspecs, Podfiles, `Gemfile`, and module test workspaces are removed; every product, test, and sample builds through `Package.swift` | Accepted |

New distribution decisions get a row here; active migration tasks go in the [work queue](spm-work-queue.md).
