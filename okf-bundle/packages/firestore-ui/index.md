---
type: Reference
title: FirebaseFirestoreUI package notes
description: Agent reference for Firestore UIKit bindings.
tags: [firestore, uikit, spm]
timestamp: 2026-07-31T00:00:00Z
---

# Firestore UI

SPM product: `FirebaseFirestoreUI`.

## Layout

| Path | Role |
|------|------|
| `FirebaseFirestoreUI/Sources/` | ObjC implementation + public headers |
| `FirebaseFirestoreUI/FirebaseFirestoreUITests/` | XCTest, SPM test target `FirebaseFirestoreUITests` |
| `FirebaseFirestoreUI/README.md` | User-facing API overview |

## Validation

```bash
./test.sh FirebaseFirestoreUI
xcodebuild -scheme FirebaseFirestoreUI -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,OS=latest,name=iPhone 18 Pro'
```

CI: [uikit-modules CI](../../ci-workflows/uikit-modules.md). Distribution: [SPM workflow](../../packaging/spm-workflow.md).

## Agent notes

* Same validation as Database UI: `./test.sh` plus the SPM scheme build when sources change.
* Preserve public header layout for SPM `publicHeadersPath`.
