
#!/usr/bin/env bash

drop_table()
{
    # Check if a database is connected
    if [[ -z "$CURRENT_DB" ]]; then
        echo "Error: No database is connected!"
        return 1
    fi

    # Ask for table name
    read -r -p "Enter table name to drop: " table_name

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
    read -r -p "Are you sure you want to delete this table? (yes/no): " confirmation

    if [[ "$confirmation" != "yes" ]]; then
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
