#!/bin/sh
set -eu
cd "$(dirname "$0")/../../../.."
swift build --build-system native --target PassingByCore
settings_bin_path=$(swift build --build-system native --show-bin-path)
if [ -d "$settings_bin_path/Modules" ]; then
  module_path="$settings_bin_path/Modules"
  set -- "$settings_bin_path"/PassingByCore.build/*.o
else
  module_path="$settings_bin_path"
  set -- "$settings_bin_path/PassingByCore.o"
fi
# The swiftc step takes about a minute, so the test binary is reused while its inputs are unchanged.
cache_dir=.build/ui-tests
inputs_hash=$(cat Sources/PassingByApp/*.swift Sources/PassingByCore/*.swift .please/rules/checks/ui-tests/*.swift "$0" | shasum | cut -d' ' -f1)
settings_test_bin="$cache_dir/settings-navigation-tests-$inputs_hash"
if [ ! -x "$settings_test_bin" ]; then
  rm -rf "$cache_dir"
  mkdir -p "$cache_dir"
  swiftc -swift-version 6 -D SETTINGS_NAVIGATION_TESTS -I "$module_path" \
    Sources/PassingByApp/*.swift .please/rules/checks/ui-tests/test-settings-navigation.swift .please/rules/checks/ui-tests/test-smart-substitutions.swift \
    .please/rules/checks/ui-tests/test-workspace-restoration.swift \
    "$@" -o "$settings_test_bin"
fi
"$settings_test_bin"
