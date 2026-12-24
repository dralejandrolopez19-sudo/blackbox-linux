#!/bin/sh
polybar-msg cmd quit >/dev/null 2>&1
for m in $(polybar --list-monitors | cut -d: -f1); do MONITOR=$m polybar top >/dev/null 2>&1 & done
