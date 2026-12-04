#!/usr/bin/env bash

# Runs the unit tests for one UIKit module through the Swift package.
# Usage: ./test.sh FirebaseDatabaseUI|FirebaseFirestoreUI|FirebaseStorageUI

set -euxo pipefail

module_name="$1"

xcodebuild \
  -scheme FirebaseUI-Package \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,OS=latest,name=iPhone 17 Pro' \
  -only-testing:"${module_name}Tests" \
  test \
  ONLY_ACTIVE_ARCH=YES \
  | xcpretty
