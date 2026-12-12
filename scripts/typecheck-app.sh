#!/bin/zsh
# Type-checks the whole app against the iOS simulator SDK without xcodebuild.
# Stand-in until Xcode's first-launch setup is done. Usage: scripts/typecheck-app.sh [out-dir]
set -u
cd "$(dirname "$0")/.."
SDK=$(xcrun --sdk iphonesimulator --show-sdk-path)
OUT=${1:-build/ios-mods}
TGT=arm64-apple-ios27.0-simulator
SRC=Packages/FaithCore/Sources
mkdir -p "$OUT"
printf 'import Foundation\nextension Bundle { static var module: Bundle { .main } }\n' > "$OUT/BundleShim.swift"
fail=0
emit() {
  local m=$1; local extra=()
  [[ $m == Scripture ]] && extra=("$OUT/BundleShim.swift")
  xcrun swiftc -emit-module -parse-as-library -swift-version 6 -sdk "$SDK" -target $TGT \
    -module-name $m -I "$OUT" -emit-module-path "$OUT/$m.swiftmodule" \
    $(find $SRC/$m -name '*.swift') $extra 2>&1 | grep -E "error|warning" && fail=1
}
emit FaithModels
for dir in $SRC/*(/); do m=${dir:t}; [[ $m == FaithModels ]] || emit $m; done
xcrun swiftc -typecheck -parse-as-library -swift-version 6 -sdk "$SDK" -target $TGT -I "$OUT" \
  $(find App -name '*.swift') 2>&1 | grep -E "error|warning" && fail=1
[[ $fail == 0 ]] && echo "TYPECHECK OK" || echo "TYPECHECK FAILED"
exit $fail
