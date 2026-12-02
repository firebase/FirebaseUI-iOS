---
type: Reference
title: Samples CI
description: Job shape for .github/workflows/sample.yml.
tags: [ci, samples]
timestamp: 2026-07-31T00:00:00Z
---

# Samples CI

Workflow: [`.github/workflows/sample.yml`](../../.github/workflows/sample.yml).

## Jobs

| Job | Area | Notes |
|-----|------|-------|
| `swiftui` | `samples/swiftui/FirebaseSwiftUISample` | `xcodebuild` **`clean build`**; destination `iPhone 17` |
| `swift` | `samples/swift` (`FirebaseUI-demo-swift`) | `xcodebuild -project FirebaseUI-demo-swift.xcodeproj` **`clean build test`** (SPM package refs, no dependency-install step); destination `iPhone 18 Pro` |
| `objc` | `samples/objc` (`FirebaseUI-demo-objc`) | `xcodebuild -project FirebaseUI-demo-objc.xcodeproj` **`clean build`** (SPM package refs, no dependency-install step); destination `iPhone 18 Pro` |

Copy **exact** `xcodebuild` steps from the workflow when validating sample changes locally — [running tests § samples](../testing/running-tests.md#sample-builds).

Samples are CI smoke checks for the demo apps (the Swift UIKit sample also runs its test target). They are not a substitute for `./swiftui-tests.sh` or `./test.sh`.
