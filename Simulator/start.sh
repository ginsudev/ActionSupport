#!/bin/bash
# start.sh <simulator> [driver|no-provider|passcode]
# Restarts SpringBoard and PosterBoard with ActionSupport and the test driver loaded.
#   driver       only the driver, as if ActionSupport had been uninstalled
#   no-provider  ActionSupport without the examples, as if the providers had been uninstalled
#   passcode     pretends the passcode 123456 is set
cd "$(dirname "$0")"; out=$PWD/.build; device=$1; log=$out/$device.log
sim() { xcrun simctl spawn "$device" "$@"; }
pid() { sim launchctl list | awk -v name="$1" '$3 ~ name && $1 != "-" { print $1; exit }'; }
libraries=$out/ActionSupport.dylib:$out/driver.dylib; root=$out/root
[ "$2" = driver ] && libraries=$out/driver.dylib
[ "$2" = no-provider ] && root=$out/empty
for file in ${libraries//:/ }; do [ -f "$file" ] || { echo "missing $file, run build.sh"; exit 1; }; done
rm -f "$log"
sim launchctl setenv AS_LOG "$log"; sim launchctl setenv AS_CMD "$out/$device.command"; sim launchctl setenv AS_ROOT "$root"
passcode=; [ "$2" = passcode ] && passcode=123456; sim launchctl setenv AS_PASSCODE "$passcode"
old=$(pid '^com.apple.SpringBoard$'); poster=$(pid '^com.apple.PosterBoard$')
sim launchctl setenv DYLD_INSERT_LIBRARIES "$libraries"
[ -n "$poster" ] && kill "$poster"; kill "$old"
for _ in $(seq 40); do grep -q '^\[SpringBoard\] LOADED' "$log" 2>/dev/null && break; sleep 0.5; done
for _ in $(seq 20); do grep -q '^\[PosterBoard\] LOADED' "$log" 2>/dev/null && break; sleep 0.5; done
sim launchctl unsetenv DYLD_INSERT_LIBRARIES
sleep 2; new=$(pid '^com.apple.SpringBoard$'); echo "$new" > "$out/$device.pid"
echo "SpringBoard $old -> $new, PosterBoard $poster -> $(pid '^com.apple.PosterBoard$')"; grep LOADED "$log"
