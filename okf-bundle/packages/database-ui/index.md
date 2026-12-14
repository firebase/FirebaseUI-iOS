---
type: Reference
title: FirebaseDatabaseUI package notes
description: Agent reference for Realtime Database UIKit bindings.
tags: [database, uikit, spm]
timestamp: 2026-07-31T00:00:00Z
---

# Database UI

SPM product: `FirebaseDatabaseUI`.

## Layout

| Path | Role |
|------|------|
| `FirebaseDatabaseUI/Sources/` | ObjC implementation + public headers |
| `FirebaseDatabaseUI/FirebaseDatabaseUITests/` | XCTest, SPM test target `FirebaseDatabaseUITests` (array/data source behavior) |
| `FirebaseDatabaseUI/README.md` | User-facing API overview |

Key types: `FUIArray`, `FUISortedArray`, `FUIIndexArray`, `FUITableViewDataSource`, `FUICollectionViewDataSource`, index variants — see module README.

## Validation

```bash
./test.sh FirebaseDatabaseUI
xcodebuild -scheme FirebaseDatabaseUI -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,OS=latest,name=iPhone 17 Pro'
```

CI: [uikit-modules CI](../../ci-workflows/uikit-modules.md). Distribution: [SPM workflow](../../packaging/spm-workflow.md).

## Agent notes

* Array/data-source updates are concurrency-sensitive (batch updates vs Firebase child events). Prefer regression tests in `FirebaseDatabaseUITests` when touching `FUIArray` / collection data sources.
* Keep SPM header search paths / `publicHeadersPath` intact when moving headers (`Package.swift` target settings).
* Do not "fix" desyncs by skipping UI updates without tests — recent history includes desync crash fixes that require lockstep item/UI updates.
