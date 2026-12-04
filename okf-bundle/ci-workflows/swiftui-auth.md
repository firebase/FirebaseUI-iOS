---
type: Reference
title: SwiftUI Auth CI
description: Job shape and triage notes for .github/workflows/swiftui-auth.yml.
tags: [ci, swiftui, auth, emulator]
timestamp: 2026-07-31T00:00:00Z
---

# SwiftUI Auth CI

Workflow: [`.github/workflows/swiftui-auth.yml`](../../.github/workflows/swiftui-auth.yml).

Local mirror: [`./swiftui-tests.sh`](../../swiftui-tests.sh) — [running tests](../testing/running-tests.md#swiftui-auth-tests). Emulator defaults: [firebase testing project](../testing/firebase-testing-project.md).

## Jobs

| Job | What | Notes |
|-----|------|-------|
| `format-check` | `brew install swiftformat` + `./lint-swift.sh` | Paths in `lint-swift.sh` |
| `unit-tests` | `xcodebuild test -scheme FirebaseUI-Package` on prepared simulator, with `-skip-testing` for the three UIKit `Firebase*UITests` targets | Coverage on; uploads log/xcresult on failure |
| `integration-tests` | Auth emulator + `FirebaseSwiftUIExampleTests` | Node 20, Java 17, `firebase-tools`; `parallel-testing-enabled NO`; shares the Swift package cache |
| `ui-tests` | Auth emulator + `build-for-testing` / `test-without-building` for `FirebaseSwiftUIExampleUITests` | Same emulator setup; simulator boots during the build; uploads emulator debug log on failure |

## Setup time

The runner image already ships iOS simulator runtimes, so each job runs `xcodebuild -downloadPlatform iOS` only when the target `IOS_SIMULATOR_DEVICE` is not available on any installed runtime; the download is several GB.

A fresh simulator spends minutes on first-boot data migration. `ui-tests` runs `prepare-ios-simulator.sh` with `PREPARE_SIMULATOR_NO_WAIT=1`, which starts the boot in the background, builds meanwhile, and waits with `xcrun simctl bootstatus -b` before `test-without-building`. Without the variable, the script boots and waits, as the other jobs and `./swiftui-tests.sh` use it.

`ui-tests` and `integration-tests` clone Swift packages into `$RUNNER_TEMP/SourcePackages` (`-clonedSourcePackagesDirPath`), cached with `actions/cache` under a key based on `Package.resolved` and the e2e project file.

## Environment

| Variable / pin | Value |
|----------------|-------|
| `XCODE_VERSION` | `27.2` |
| `IOS_SIMULATOR_DEVICE` | `iPhone 18 Pro` |
| Runner | `xcode-27` |
| Emulator project (script default) | `flutterfire-e2e-tests` |
| Emulator port probe | `http://localhost:9099` |

## Path filters

PRs/pushes run when `FirebaseSwiftUI/**`, `samples/swiftui/**`, `e2eTest/**`, `Package.swift`, `Package.resolved`, or this workflow change.

## Triage

1. Prefer downloading failure artifacts (logs / `.xcresult` / `firebase-debug.log`) over re-running blind.
2. Format failures → `./format-swift.sh` then `./lint-swift.sh`.
3. Emulator failures → confirm Firebase CLI, port `9099`, and project id; locally use `./swiftui-tests.sh --integration`.
4. Simulator resolution failures → inspect `prepare-ios-simulator.sh` output and `xcrun simctl list devices available`. In `ui-tests`, a boot failure surfaces in the "Wait for iOS Simulator" step, not in "Prepare iOS Simulator".
