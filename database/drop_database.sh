#!/usr/bin/env bash

drop_database() {
    local database_name
    local confirmation
    local database_path

    if ! read -r -p "Enter database name to drop: " database_name; then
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

    database_path="${DB_DIR}/${database_name}"
    if ! read -r -p "Drop database '${database_name}' and its contents? [y/N]: " confirmation; then
        print_error "Could not read the confirmation."
        return 1
    fi

    case "$confirmation" in
        y|Y|yes|YES|Yes)
            ;;
        *)
            printf 'Drop cancelled.\n'
            return 0
            ;;
    esac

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

