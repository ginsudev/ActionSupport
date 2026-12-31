#!/bin/bash
# settings.sh <simulator>   Opens Settings with ActionSupport loaded, for the Action Button page. Run start.sh first.
out=$(cd "$(dirname "$0")" && pwd)/.build
SIMCTL_CHILD_DYLD_INSERT_LIBRARIES=$out/ActionSupport.dylib SIMCTL_CHILD_AS_ROOT=$out/root xcrun simctl launch --terminate-running-process "$1" com.apple.Preferences
