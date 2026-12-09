
#!/usr/bin/env bash

create_table()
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

    # Check if table already exists
    if check_table_exists "$table_name"; then
        echo "Table already exists!"
        return 1
    fi

    echo "Table name is valid."

    # Initialize arrays
    column_names=()
    column_types=()

    # Ask for number of columns
    ui_input columns_count "Enter number of columns:" || return 0

    # Validate number of columns
    if [[ ! "$columns_count" =~ ^[1-9][0-9]*$ ]]; then
        echo "Invalid number of columns!"
        return 1
    fi

    # Loop through columns
    for (( i=0; i<columns_count; i++ ))
    do
        echo "Column $((i + 1))"

        # Get column name
        ui_input column_name "Enter column name:" || return 0

        if ! validate_name "$column_name"; then
            echo "Invalid column name!"
            return 1
        fi

        # Check for duplicate column names
        for existing_name in "${column_names[@]}"
        do
            if [[ "$existing_name" == "$column_name" ]]; then
                echo "Column name already exists!"
                return 1
            fi
        done

        # Get data type
        ui_input data_type "Enter data type (INT, STRING, FLOAT):" || return 0

        case "$data_type" in
            INT|STRING|FLOAT)
                ;;
            *)
                echo "Invalid data type!"
                return 1
                ;;
        esac

        # Store column information
        column_names+=("$column_name")
        column_types+=("$data_type")

    done


    



    # Display available columns
    echo ""
    echo "Choose Primary Key:"

    for (( i=0; i<columns_count; i++ ))
    do
        echo "$((i + 1)). ${column_names[$i]} (${column_types[$i]})"
    done

    # Ask for Primary Key
    ui_input pk_choice "Enter Primary Key column number:" || return 0

    # Validate Primary Key choice
    if [[ ! "$pk_choice" =~ ^[1-9][0-9]*$ ]] ||
       (( pk_choice > columns_count )); then

        echo "Invalid Primary Key choice!"
        return 1
    fi

    # Get Primary Key column name
    primary_key="${column_names[$((pk_choice - 1))]}"

    echo "Primary Key: $primary_key"


    # Create table directory
    table_path="${DB_DIR}/${CURRENT_DB}/${table_name}"

    if ! create_directory "$table_path"; then
        echo "Error: Could not create table directory!"
        return 1
    fi

    # Create metadata and records files
    metadata_file="${table_path}/metadata"
    records_file="${table_path}/records"

    touch "$metadata_file"
    touch "$records_file"

    # Save column information in metadata
    for (( i=0; i<columns_count; i++ ))
    do
        if [[ "${column_names[$i]}" == "$primary_key" ]]; then
            constraint="PK"
        else
            constraint="NO"
        fi

        printf '%s|%s|%s\n' \
            "${column_names[$i]}" \
            "${column_types[$i]}" \
            "$constraint" >> "$metadata_file"
    done

    echo "Table created successfully!"







}
