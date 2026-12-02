---
type: Reference
title: Running tests
description: Canonical SwiftUI Auth and UIKit module test commands, emulator, narrowing, and distribution-path gate.
tags: [testing, xcodebuild, emulator, swiftui, spm]
timestamp: 2026-07-31T00:00:00Z
---

# Running tests

Canonical **how to invoke** tests in this repo. Allowlist ownership: [agent command policy](agent-command-policy.md). Do not restate the allowlist here.

<a id="agent-rule-read-first"></a>

## Agent rule (read first)

1. Prefer wrapper scripts (`./swiftui-tests.sh`, `./test.sh`, `./local_test.sh`, `./lint-swift.sh`) over hand-built `xcodebuild` lines.
2. When you must call `xcodebuild` directly, match **scheme / project / destination** to CI or to the wrappers above.
3. On failure: fix product code (or documented setup), re-run the **same** command.

## Validation tiers

<a id="validation-tiers"></a>

| Tier | SwiftUI Auth (`FirebaseSwiftUI/**`, `Package.swift` SwiftUI products) | UIKit modules (`FirebaseDatabaseUI`, `FirebaseFirestoreUI`, `FirebaseStorageUI`) |
|------|------------------------------------------------------------------------|----------------------------------------------------------------------------------|
| `unit-focused` | `./swiftui-tests.sh --unit` (optional `--lint`) | `./test.sh <Module>` |
| `area-focused` | `./swiftui-tests.sh --lint --all` | `./test.sh <Module>` **and** SPM scheme build for that product |
| `full` | area-focused + sample SwiftUI build + any touched CI path | all three modules as needed + sample UIKit builds |

Work-type mapping: [change authoring](change-authoring-workflow.md).

<a id="distribution-path-gate-blocking"></a>

## Distribution path gate (blocking)

Sources under `FirebaseDatabaseUI/Sources`, `FirebaseFirestoreUI/Sources`, and `FirebaseStorageUI/Sources` ship as SPM products. Closing `implementation` / `review` for those trees requires `./test.sh <Module>` **and**, when `Package.swift` or public headers changed, the CI-equivalent SPM scheme build.

SwiftUI Auth sources under `FirebaseSwiftUI/**` are validated with `./swiftui-tests.sh`.

Details: [SPM workflow](../packaging/spm-workflow.md). Emulator project: [firebase testing project](firebase-testing-project.md).

## SwiftUI Auth tests

<a id="swiftui-auth-tests"></a>

Local equivalent of [`.github/workflows/swiftui-auth.yml`](../../.github/workflows/swiftui-auth.yml):

```bash
./swiftui-tests.sh                  # unit + integration + UI (default)
./swiftui-tests.sh --unit
./swiftui-tests.sh --integration --ui
./swiftui-tests.sh --lint --all
./swiftui-tests.sh --device "iPhone 18 Pro" --ui
FIREBASE_PROJECT="my-firebase-project" ./swiftui-tests.sh --integration
```

| Flag | What runs |
|------|-----------|
| `--unit` | `xcodebuild test -scheme FirebaseUI-Package`, skipping the UIKit `Firebase*UITests` targets that [UIKit module tests](#uikit-module-tests) cover |
| `--integration` | `FirebaseSwiftUIExampleTests` with Auth emulator |
| `--ui` | `FirebaseSwiftUIExampleUITests` build-for-testing + test-without-building |
| `--lint` | `./lint-swift.sh` before selected tests |
| `--device NAME` | Simulator device name (default `iPhone 18 Pro`) |

**Requirements for `--integration` / `--ui`:** Firebase CLI, Node.js, npm. Emulator listens on `http://localhost:9099`. Default project: `flutterfire-e2e-tests`.

**Logs / result bundles** (written by the script / CI):

| Suite | Log (typical) | `.xcresult` |
|-------|---------------|-------------|
| Package unit | `FirebaseSwiftUIPackageTests.log` | `FirebaseSwiftUIPackageTests.xcresult` |
| Integration | `e2eTest/FirebaseSwiftUIExample/FirebaseSwiftUIExampleTests.log` | `…/FirebaseSwiftUIExampleTests.xcresult` |
| UI | `e2eTest/FirebaseSwiftUIExample/FirebaseSwiftUIExampleUITests.log` | `…/FirebaseSwiftUIExampleUITests.xcresult` |

Project id / port defaults: [firebase testing project](firebase-testing-project.md).

### Narrowing (local only)

- Prefer `--unit` during `unit-focused` implementation when only package logic changed.
- Prefer `--integration` or `--ui` alone when diagnosing that layer.
- **Never commit** permanent skips that disable CI-equivalent coverage without an [acceptable exception](change-authoring-workflow.md#acceptable-exceptions).
- Xcode test focusing (`testFoo` only via IDE) is fine locally; agent gates should still re-run the scripted suite for the tier.

## UIKit module tests

<a id="uikit-module-tests"></a>

```bash
./test.sh FirebaseDatabaseUI   # or FirebaseFirestoreUI / FirebaseStorageUI
```

`./test.sh` runs `xcodebuild test` on the package scheme `FirebaseUI-Package` with `-only-testing:<Module>Tests`, iPhone simulator destination pinned in the script (same pin as CI). Test targets are declared in `Package.swift`, so there is no dependency-install step; the script pipes into `xcpretty` under `pipefail`, so install it first (`gem install xcpretty`, as CI does).

All three locally:

```bash
./local_test.sh
```

`local_test.sh` calls `./test.sh` for each module, so the destination matches CI.

## SPM scheme builds (UIKit products)

CI `spm` jobs compile each SPM product scheme on its own:

```bash
xcodebuild -scheme FirebaseDatabaseUI -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,OS=latest,name=iPhone 18 Pro'
```

Same pattern for `FirebaseFirestoreUI` and `FirebaseStorageUI`.

## Sample builds

<a id="sample-builds"></a>

Match [`.github/workflows/sample.yml`](../../.github/workflows/sample.yml) when samples or shared packaging change:

```bash
# SwiftUI sample
cd samples/swiftui/FirebaseSwiftUISample
xcodebuild -project FirebaseSwiftUISample.xcodeproj -scheme FirebaseSwiftUISample \
  -sdk iphonesimulator -destination 'platform=iOS Simulator,OS=latest,name=iPhone 17' \
  clean build ONLY_ACTIVE_ARCH=YES
```

UIKit samples under `samples/swift` / `samples/objc` follow the same workflow file (`xcodebuild -project` against SPM package references, no install step; the Swift demo runs **`clean build test`**, ObjC runs **`clean build`**) — copy flags from CI rather than inventing them. See [samples CI](../ci-workflows/samples.md).

## Lint / format

```bash
./lint-swift.sh      # CI format-check job
./format-swift.sh    # rewrite SwiftFormat paths
```

Paths covered: `FirebaseSwiftUI/`, `samples/swiftui/FirebaseSwiftUISample/`, `e2eTest/`, `Package.swift`.

## Related docs

| Topic | Document |
|-------|----------|
| Allowlist / bans | [agent-command-policy.md](agent-command-policy.md) |
| Handoff sequence | [validation-checklist.md](validation-checklist.md) |
| CI job map | [../ci-workflows/index.md](../ci-workflows/index.md) |
| Coverage | [coverage-design.md](coverage-design.md) |
