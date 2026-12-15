---
type: Reference
title: FirebaseStorageUI package notes
description: Agent reference for Storage UIKit bindings and Swift bridge.
tags: [storage, uikit, spm, sdwebimage]
timestamp: 2026-07-31T00:00:00Z
---

# Storage UI

SPM products: `FirebaseStorageUI`, `FirebaseStorageUISwift`.

## Layout

| Path | Role |
|------|------|
| `FirebaseStorageUI/Sources/` | ObjC UIImageView categories, Storage download integration, SDWebImage hooks |
| `FirebaseStorageUI/SwiftBridge/` | Sources for the `FirebaseStorageUISwift` SPM product |
| `FirebaseStorageUI/FirebaseStorageUITests/` | XCTest, SPM test target `FirebaseStorageUITests` |
| `FirebaseStorageUI/README.md` | User-facing API overview |

Depends on Firebase Storage + **SDWebImage** (see `Package.swift`). Tests use hand-written fakes for `FIRStorageReference` and `FIRStorageDownloadTask`, so the package has no mocking dependency.

## Validation

```bash
./test.sh FirebaseStorageUI
xcodebuild -scheme FirebaseStorageUI -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,OS=latest,name=iPhone 18 Pro'
```

CI: [uikit-modules CI](../../ci-workflows/uikit-modules.md). Distribution: [SPM workflow](../../packaging/spm-workflow.md).

## Agent notes

* `FirebaseStorageUISwift` is a published SPM **product** (not an internal-only target) — update the Swift bridge when changing the public Swift surface for SPM consumers.
* SDWebImage integration and `FIRStorageDownloadTask` categories are load-bearing; add tests under `FirebaseStorageUITests` when changing download/image loader behavior.
* The [distribution path gate](../../testing/running-tests.md#distribution-path-gate-blocking) applies to `Sources/` the same as Database/Firestore.
