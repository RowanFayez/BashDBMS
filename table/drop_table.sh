
#!/usr/bin/env bash

drop_table()
{
    # Check if a database is connected
    if [[ -z "$CURRENT_DB" ]]; then
        echo "Error: No database is connected!"
        return 1
    fi

    # Ask for table name
    ui_input table_name "Enter table name to drop:" || return 0

    # Validate table name
    if ! validate_name "$table_name"; then
        echo "Invalid table name!"
        return 1
    fi

    # Check if table exists
    if ! check_table_exists "$table_name"; then
        echo "Error: Table does not exist!"
        return 1
    fi

    # Ask for confirmation
    if ! ui_confirm "Are you sure you want to delete this table?"; then
        echo "Drop table cancelled."
        return 0
    fi

    # Delete table directory and its contents
    table_path="${DB_DIR}/${CURRENT_DB}/${table_name}"

    if rm -r -- "$table_path"; then
        echo "Table dropped successfully!"
    else
        echo "Error: Could not delete table!"
        return 1
    fi
}
