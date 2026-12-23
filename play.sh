#!/usr/bin/env bash
# Explicit Bash entry point for runners that choose a shell by file type.
exec bash "$(dirname "$0")/undertow" "$@"
