#!/usr/bin/env bash

drop_database() {
    local database_name
    local database_path

    ui_input database_name "Enter database name to drop:" || return 0

    if ! validate_name "$database_name"; then
        print_error "Invalid database name. Use only letters, numbers, underscores, and hyphens."
        return 1
    fi

    if ! check_database_exists "$database_name"; then
        print_error "Database '${database_name}' does not exist."
        return 1
    fi

    database_path="${DB_DIR}/${database_name}"
    if ! ui_confirm "Drop database '${database_name}' and its contents?"; then
        ui_info "BashDBMS" "Drop cancelled."
        return 0
    fi

    # The validated name limits deletion to one direct child of DB_DIR.
    if ! rm -r -- "$database_path"; then
        print_error "Could not drop database '${database_name}'."
        return 1
    fi

    if [[ "${CURRENT_DB:-}" == "$database_name" ]]; then
        CURRENT_DB=""
    fi

    print_success "Database '${database_name}' dropped."
}

