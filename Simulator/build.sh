#!/bin/bash
# Builds ActionSupport, the example providers and the test driver for the simulator, into Simulator/.build.
set -e
finish() { for job in $(jobs -p); do wait "$job" || { echo "BUILD FAILED"; exit 1; }; done; }
cd "$(dirname "$0")"; root=$PWD/..; out=$PWD/.build; theos=${THEOS:-$HOME/theos}
sources=$root/ActionSupport/Sources; mkdir -p "$out/mods"
sdk=$(xcrun -sdk iphonesimulator --show-sdk-path); target=arm64-apple-ios18.0-simulator
macros=$theos/mod/shook/.theos_build/release/ShookMacros
swift="xcrun -sdk iphonesimulator swiftc -target $target -sdk $sdk -wmo -parse-as-library -Onone -suppress-warnings"
clang="xcrun -sdk iphonesimulator clang -target $target -fobjc-arc -framework UIKit -framework Foundation -framework CoreGraphics"

$clang -dynamiclib -o "$out/driver.dylib" driver.m &
$clang -c stubs.m -o "$out/stubs.o" &
$clang -I"$sources/ActionSupportLoader/include" -c "$sources/ActionSupportLoader/ActionSupportLoader.m" -o "$out/loader.o" &
[ -f "$out/mods/Shook.swiftmodule" ] || $swift -emit-module -module-name Shook -load-plugin-executable "$macros#ShookMacros" "$theos/mod/shook/Sources/Shook/Shook.swift" -emit-module-path "$out/mods/Shook.swiftmodule" &
$swift -module-name libroot -emit-module -emit-module-path "$out/mods/libroot.swiftmodule" -c libroot.swift -o "$out/libroot.o" &
finish

$swift -emit-library -module-name ActionSupport -I"$out/mods" -Iinclude/CydiaSubstrate -I"$sources/ActionSupportC/include" -I"$root/Headers/ActionSupport" \
  -load-plugin-executable "$macros#ShookMacros" $(find "$sources/ActionSupport" -name '*.swift') "$out"/{stubs,loader,libroot}.o \
  -o "$out/ActionSupport.dylib" -Xlinker -undefined -Xlinker dynamic_lookup &
actions=$out/root/Library/ActionSupport/Actions; rm -rf "$actions"
for name in ExampleSwift ExampleObjC; do mkdir -p "$actions/ActionSupport$name.bundle"; cp "$root/$name/Resources/Info.plist" "$actions/ActionSupport$name.bundle/"; done
$swift -emit-library -module-name ActionSupportExampleSwift -I"$root/Headers/ActionSupport" "$root"/ExampleSwift/Sources/*.swift -o "$actions/ActionSupportExampleSwift.bundle/ActionSupportExampleSwift" &
$clang -dynamiclib -I"$root/Headers" "$root"/ExampleObjC/Sources/*.m -o "$actions/ActionSupportExampleObjC.bundle/ActionSupportExampleObjC" &
finish
mkdir -p "$out/empty"
for file in "$out"/*.dylib "$actions"/*/ActionSupportExample*; do codesign -f -s - "$file" 2>/dev/null; done
ls -la "$out"/*.dylib "$actions"/*
