#!/usr/bin/env bash

# Runs the unit tests for every UIKit module through the Swift package.

set -euxo pipefail

EXIT_STATUS=0

for module in FirebaseDatabaseUI FirebaseFirestoreUI FirebaseStorageUI; do
  ./test.sh "$module" || EXIT_STATUS=$?
done

exit $EXIT_STATUS
