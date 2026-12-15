---
type: Reference
title: UIKit modules CI
description: Job shape for Database, Firestore, and Storage UI GitHub Actions workflows.
tags: [ci, database, firestore, storage, spm]
timestamp: 2026-07-31T00:00:00Z
---

# UIKit modules CI

Workflows (same job shape):

* [`.github/workflows/database.yml`](../../.github/workflows/database.yml)
* [`.github/workflows/firestore.yml`](../../.github/workflows/firestore.yml)
* [`.github/workflows/storage.yml`](../../.github/workflows/storage.yml)

Local mirror for the test job: [`./test.sh <Module>`](../../test.sh) from the repo root ([running tests](../testing/running-tests.md#uikit-module-tests)).

## Jobs (per module)

| Job | What |
|-----|------|
| `xcodebuild` | Repo-root `./test.sh <Module>`: `FirebaseUI-Package` scheme, `-only-testing:<Module>Tests` |
| `spm` | Repo-root `xcodebuild -scheme <Module> -sdk iphonesimulator` with CI destination |

## Environment

| Pin | Value |
|-----|-------|
| Runner | `macos-15` |
| Xcode | `/Applications/Xcode_26.2.app` via `xcode-select` |
| Destination (spm / test.sh) | `iPhone 17 Pro` (see scripts/workflows for exact string) |

## Path filters

Each workflow watches its `Firebase<Module>UI/**`, `test.sh`, `Package.swift` / `Package.resolved`, and its workflow file.

## Test vs product build

The `xcodebuild` job builds the module through its test target; the `spm` job builds the product scheme on its own. Agents must satisfy the [distribution path gate](../testing/running-tests.md#distribution-path-gate-blocking) when module sources change.
