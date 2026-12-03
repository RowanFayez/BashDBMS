#!/usr/bin/env bash

list_databases() {
    local database_path
    local database_name
    local found=0

    if [[ ! -d "${DB_DIR:-}" ]]; then
        print_error "Database directory is missing: ${DB_DIR:-<unset>}"
        return 1
    fi

    print_header "Databases"
    # Only inspect immediate real directories; do not follow symlinked entries.
    for database_path in "${DB_DIR}"/*; do
        [[ -d "$database_path" && ! -L "$database_path" ]] || continue
        database_name="${database_path##*/}"
        printf '%s\n' "$database_name"
        found=1
    done

    if [[ "$found" -eq 0 ]]; then
        printf 'No databases found.\n'
    fi
}

