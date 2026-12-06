
#!/usr/bin/env bash

delete_record()
{
    # Check if a database is connected
    if [[ -z "$CURRENT_DB" ]]; then
        echo "Error: No database is connected!"
        return 1
    fi

    # Ask for table name
    ui_input table_name "Enter table name:" || return 0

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

    # Define file paths
    table_path="${DB_DIR}/${CURRENT_DB}/${table_name}"
    metadata_file="${table_path}/metadata"
    records_file="${table_path}/records"

    # Check if table files exist
    if [[ ! -f "$metadata_file" || ! -f "$records_file" ]]; then
        echo "Error: Table files are missing!"
        return 1
    fi

    # Find Primary Key position
    pk_index=-1

    index=0

    while IFS='|' read -r column_name data_type constraint
    do
        if [[ "$constraint" == "PK" ]]; then
            pk_index=$index
            break
        fi

        index=$((index + 1))
    done < "$metadata_file"

    # Check if Primary Key exists
    if [[ $pk_index -eq -1 ]]; then
        echo "Error: Primary Key not found!"
        return 1
    fi

    # Ask for Primary Key value
    ui_input pk_value "Enter Primary Key value to delete:" || return 0

    if [[ -z "$pk_value" ]]; then
        echo "Error: Primary Key cannot be empty!"
        return 1
    fi

    # Create temporary file
    temp_file=$(mktemp "${table_path}/records.XXXXXX") || {
        echo "Error: Could not create temporary file!"
        return 1
    }

    # Search for the record
    found=false

    while IFS= read -r record
    do
        IFS='|' read -r -a row <<< "$record"

        if [[ "${row[$pk_index]}" == "$pk_value" ]]; then
            found=true
        else
            printf '%s\n' "$record" >> "$temp_file"
        fi

    done < "$records_file"

    # Check whether the record was found
    if [[ "$found" == false ]]; then
        rm -f -- "$temp_file"
        echo "Error: Record not found!"
        return 1
    fi

    # Replace original records file
    if mv -- "$temp_file" "$records_file"; then
        echo "Record deleted successfully!"
    else
        rm -f -- "$temp_file"
        echo "Error: Could not delete record!"
        return 1
    fi
}
