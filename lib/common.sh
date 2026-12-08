#!/usr/bin/env bash

print_header() {
    local title="${1:-BashDBMS}"
    printf '\n=== %s ===\n' "$title"
}

ui_menu() {
    local variable_name="$1"
    local title="$2"
    local message="$3"
    local selected
    shift 3

    printf '\n=== %s ===\n%s\n' "$title" "$message"
    while (( $# > 0 )); do
        printf '%s) %s\n' "$1" "$2"
        shift 2
    done
    printf 'Choose an option: ' >&2
    IFS= read -r selected || return 1
    printf -v "$variable_name" '%s' "$selected"
}

ui_input() {
    local variable_name="$1"
    local prompt="$2"
    local input_value

    printf '%s ' "$prompt" >&2
    IFS= read -r input_value || return 1
    printf -v "$variable_name" '%s' "$input_value"
}

ui_info() {
    printf '%s\n%s\n' "$1" "$2"
}

ui_confirm() {
    local prompt="$1"
    local confirmation

    ui_input confirmation "$prompt [y/N]:" || return 1
    case "$confirmation" in
        y|Y|yes|YES|Yes) return 0 ;;
        *) return 1 ;;
    esac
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
