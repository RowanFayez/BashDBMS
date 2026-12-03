#!/usr/bin/env bash

connect_database() {
    local database_name

    if ! read -r -p "Enter database name to connect: " database_name; then
        print_error "Could not read the database name."
        return 1
    fi

    if ! validate_name "$database_name"; then
        print_error "Invalid database name. Use only letters, numbers, underscores, and hyphens."
        return 1
    fi

    if ! check_database_exists "$database_name"; then
        print_error "Database '${database_name}' does not exist."
        return 1
    fi

    if ! declare -F database_menu >/dev/null; then
        print_error "Database menu is unavailable. Expected in menus/database_menu.sh."
        return 1
    fi

    # The submenu and later table operations share this state in the sourced shell.
    CURRENT_DB="$database_name"
    print_success "Connected to database '${CURRENT_DB}'."
    database_menu
}

