#!/bin/bash
# tell.sh <simulator> state | "fire leading" | "fire trailing" | press (the Action Button) | "changed <action id>" (as a provider would post) | recognise (as Face ID would, passcode only)
cd "$(dirname "$0")/.build"; lines=$(wc -l < "$1.log"); echo "$2" > "$1.command"; sleep 1.5; tail -n +$((lines + 1)) "$1.log" | cut -c1-260
kill -0 "$(cat "$1.pid")" 2>/dev/null && echo "SpringBoard alive" || echo "SPRINGBOARD CRASHED"
