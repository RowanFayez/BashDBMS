#!/usr/bin/env bash

if ! command -v zenity >/dev/null 2>&1; then
    printf 'Zenity is missing. Install it with: sudo apt install zenity\n' >&2
    return 1
fi

if ! command -v xdotool >/dev/null 2>&1; then
    printf 'xdotool is missing. Install it with: sudo apt install xdotool\n' >&2
    return 1
fi

if [[ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    printf 'No graphical display is available. Enable WSLg or run dbms.sh for the terminal version.\n' >&2
    return 1
fi

zenity_dialog() {
    local output_file
    local dialog_pid
    local window_id=""
    local attempt
    local status=0

    output_file="$(mktemp)" || {
        printf 'Could not create temporary file for Zenity output.\n' >&2
        return 1
    }

    GDK_BACKEND=x11 GSK_RENDERER=cairo zenity "$@" >"$output_file" &
    dialog_pid=$!

    for ((attempt = 0; attempt < 50; attempt++)); do
        window_id="$(xdotool search --onlyvisible --pid "$dialog_pid" 2>/dev/null | head -n 1)"
        [[ -n "$window_id" ]] && break
        kill -0 "$dialog_pid" 2>/dev/null || break
        sleep 0.1
    done

    if [[ -z "$window_id" ]]; then
        if kill -0 "$dialog_pid" 2>/dev/null; then
            kill "$dialog_pid" 2>/dev/null || true
            wait "$dialog_pid" 2>/dev/null || true
            rm -f -- "$output_file"
            printf 'Could not find the Zenity window to position it. Check WSLg X11 support.\n' >&2
            return 1
        fi

        wait "$dialog_pid" || status=$?
        cat "$output_file"
        rm -f -- "$output_file"
        return "$status"
    fi

    if ! xdotool windowmove "$window_id" 80 80; then
        kill "$dialog_pid" 2>/dev/null || true
        wait "$dialog_pid" 2>/dev/null || true
        rm -f -- "$output_file"
        printf 'Could not move the Zenity window to the fixed position.\n' >&2
        return 1
    fi

    wait "$dialog_pid" || status=$?
    cat "$output_file"
    rm -f -- "$output_file"
    return "$status"
}

ui_menu() {
    local variable_name="$1"
    local title="$2"
    local message="$3"
    local selected
    shift 3

    # Calculate dialog height based on number of options
    local row_count=$(( $# / 2 ))
    local dialog_height=$(( 180 + row_count * 28 ))

    selected="$(zenity_dialog --list \
        --modal \
        --title="$title" \
        --text="$message" \
        --column="Option" \
        --column="Action" \
        --width=480 \
        --height="$dialog_height" \
        "$@")" || return 1

    printf -v "$variable_name" '%s' "$selected"
}

ui_input() {
    local variable_name="$1"
    local prompt="$2"
    local input_value

    input_value="$(zenity_dialog --entry \
        --modal \
        --title="BashDBMS - Input" \
        --text="$prompt" \
        --width=520 \
        --height=180 \
        --ok-label="Submit" \
        --cancel-label="Cancel")" || return 1

    printf -v "$variable_name" '%s' "$input_value"
}

ui_info() {
    zenity_dialog --info \
        --modal \
        --no-markup \
        --title="$1" \
        --text="$2" \
        --width=520 \
        --height=200 \
        --ok-label="OK"
}

ui_confirm() {
    zenity_dialog --question \
        --modal \
        --title="BashDBMS - Confirmation" \
        --text="$1" \
        --width=520 \
        --height=200 \
        --ok-label="Yes" \
        --cancel-label="No"
}

print_success() {
    ui_info "BashDBMS - Success" "✓ $*"
}

print_error() {
    zenity_dialog --error \
        --modal \
        --no-markup \
        --title="BashDBMS - Error" \
        --text="✗ $*" \
        --width=520 \
        --height=200 \
        --ok-label="OK"
}
