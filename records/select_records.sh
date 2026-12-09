
#!/usr/bin/env bash

select_records()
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

    # Initialize arrays
    column_names=()

    # Read column names from metadata
    while IFS='|' read -r column_name data_type constraint
    do
        column_names+=("$column_name")
    done < "$metadata_file"

    # Check if metadata is empty
    if [[ ${#column_names[@]} -eq 0 ]]; then
        echo "Error: Table has no columns!"
        return 1
    fi

    # Display table title
    echo ""
    echo "========== ${table_name^^} =========="
    echo ""

    # Display column names
    for column_name in "${column_names[@]}"
    do
        printf "%-15s" "$column_name"
    done

    echo ""
    echo "------------------------------------------------"

    # Check if records file is empty
    if [[ ! -s "$records_file" ]]; then
        echo "No records found!"
        return 0
    fi

    # Read and display records
    while IFS='|' read -r -a row
    do
        for (( i=0; i<${#column_names[@]}; i++ ))
        do
            printf "%-15s" "${row[$i]:-}"
        done

        echo ""
    done < "$records_file"

    echo "------------------------------------------------"
}
