#!/usr/bin/env bash

create_directory() {
    [[ -n "${1:-}" ]] || return 1
    mkdir -p -- "$1"
}

delete_directory() {
    [[ -n "${1:-}" && -d "$1" ]] || return 1
    rmdir -- "$1"
}

file_exists() {
    [[ -n "${1:-}" && -e "$1" ]]
}
