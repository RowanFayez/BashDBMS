#!/usr/bin/env bash

validate_name() {
    # Names must stay a single safe path component when joined to DB_DIR.
    [[ "${1:-}" =~ ^[a-zA-Z0-9_-]+$ ]]
}

check_database_exists() {
    local database_name="${1:-}"
    validate_name "$database_name" || return 1
    [[ -d "${DB_DIR}/${database_name}" && ! -L "${DB_DIR}/${database_name}" ]]
}

check_table_exists() {
    local table_name="${1:-}"
    [[ -n "${CURRENT_DB}" ]] || return 1
    validate_name "$CURRENT_DB" || return 1
    validate_name "$table_name" || return 1
    [[ -d "${DB_DIR}/${CURRENT_DB}/${table_name}" ]]
}
