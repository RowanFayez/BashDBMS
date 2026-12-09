#!/usr/bin/env bash

create_database() {
    local database_name
    local database_path

    ui_input database_name "Enter database name:" || return 0

    if ! validate_name "$database_name"; then
        print_error "Invalid database name. Use only letters, numbers, underscores, and hyphens."
        return 1
    fi

    database_path="${DB_DIR}/${database_name}"
    if [[ -e "$database_path" || -L "$database_path" ]]; then
        print_error "Database '${database_name}' already exists."
        return 1
    fi

    if ! create_directory "$database_path"; then
        print_error "Could not create database '${database_name}'."
        return 1
    fi

    print_success "Database '${database_name}' created."
}

