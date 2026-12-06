#!/usr/bin/env bash

if ! command -v zenity >/dev/null 2>&1 ||
    [[ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    printf 'Zenity and a graphical display are required. Run dbms.sh for the terminal version.\n' >&2
    return 1
fi

ui_menu() {
    local variable_name="$1"
    local title="$2"
    local message="$3"
    local selected
    shift 3

    selected="$(zenity --list \
        --title="$title" \
        --text="$message" \
        --column="Option" \
        --column="Action" \
        --width=420 \
        --height=360 \
        "$@")" || return 1
    printf -v "$variable_name" '%s' "$selected"
}

ui_input() {
    local variable_name="$1"
    local prompt="$2"
    local value

    value="$(zenity --entry --title="BashDBMS" --text="$prompt")" || return 1
    printf -v "$variable_name" '%s' "$value"
}

ui_info() {
    zenity --info --no-markup --title="$1" --text="$2"
}

ui_confirm() {
    zenity --question --title="BashDBMS" --text="$1"
}

print_success() {
    zenity --info --no-markup --title="BashDBMS" --text="Success: $*"
}

print_error() {
    zenity --error --no-markup --title="BashDBMS" --text="Error: $*"
}
