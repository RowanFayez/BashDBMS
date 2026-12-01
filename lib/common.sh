#!/usr/bin/env bash

print_header() {
    local title="${1:-BashDBMS}"
    printf '\n=== %s ===\n' "$title"
}

print_success() {
    printf 'Success: %s\n' "$*"
}

print_error() {
    printf 'Error: %s\n' "$*" >&2
}

press_enter() {
    local reply
    read -r -p "Press Enter to continue..." reply
}
