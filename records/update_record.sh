
#!/usr/bin/env bash

update_record()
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
    column_types=()
    constraints=()

    # Read metadata
    while IFS='|' read -r column_name data_type constraint
    do
        column_names+=("$column_name")
        column_types+=("$data_type")
        constraints+=("$constraint")
    done < "$metadata_file"

    # Find Primary Key position
    pk_index=-1

    for (( i=0; i<${#constraints[@]}; i++ ))
    do
        if [[ "${constraints[$i]}" == "PK" ]]; then
            pk_index=$i
            break
        fi
    done

    if [[ $pk_index -eq -1 ]]; then
        echo "Error: Primary Key not found!"
        return 1
    fi

    # Ask for Primary Key value
    ui_input pk_value "Enter Primary Key value to update:" || return 0

    if [[ -z "$pk_value" ]]; then
        echo "Error: Primary Key cannot be empty!"
        return 1
    fi

    # Initialize record position
    record_found=false

    # Display available columns
    echo ""
    echo "Choose column to update:"

    for (( i=0; i<${#column_names[@]}; i++ ))
    do
        echo "$((i + 1)). ${column_names[$i]}"
    done

    # Ask which column to update
    ui_input column_choice "Enter column number:" || return 0

    if [[ ! "$column_choice" =~ ^[1-9][0-9]*$ ]] ||
       (( column_choice > ${#column_names[@]} )); then
        echo "Invalid column choice!"
        return 1
    fi

    # Convert column number to array index
    column_index=$((column_choice - 1))

    # Ask for new value
    ui_input new_value "Enter new value:" || return 0

    # Validate new value according to data type
    case "${column_types[$column_index]}" in
        INT)
            if [[ ! "$new_value" =~ ^-?[0-9]+$ ]]; then
                echo "Error: Value must be an integer!"
                return 1
            fi
            ;;

        FLOAT)
            if [[ ! "$new_value" =~ ^-?[0-9]+([.][0-9]+)?$ ]]; then
                echo "Error: Value must be a number!"
                return 1
            fi
            ;;

        STRING)
            if [[ -z "$new_value" || "$new_value" == *"|"* ]]; then
                echo "Error: Invalid string value!"
                return 1
            fi
            ;;

        *)
            echo "Error: Unknown data type!"
            return 1
            ;;
    esac

    # Create temporary file
    temp_file=$(mktemp "${table_path}/records.XXXXXX") || {
        echo "Error: Could not create temporary file!"
        return 1
    }

    # Read and update records
    while IFS= read -r record
    do
        IFS='|' read -r -a row <<< "$record"

        if [[ "${row[$pk_index]}" == "$pk_value" ]]; then
            record_found=true

            # Check Primary Key uniqueness if PK is being updated
            if [[ $column_index -eq $pk_index ]]; then
                if [[ "$new_value" != "$pk_value" ]]; then
                    while IFS= read -r other_record
                    do
                        IFS='|' read -r -a other_row <<< "$other_record"

                        if [[ "${other_row[$pk_index]}" == "$new_value" ]]; then
                            rm -f -- "$temp_file"
                            echo "Error: Primary Key already exists!"
                            return 1
                        fi
                    done < "$records_file"
                fi
            fi

            row[$column_index]="$new_value"

            (
                IFS='|'
                printf '%s\n' "${row[*]}"
            ) >> "$temp_file"

        else
            printf '%s\n' "$record" >> "$temp_file"
        fi

    done < "$records_file"

    # Check if record was found
    if [[ "$record_found" == false ]]; then
        rm -f -- "$temp_file"
        echo "Error: Record not found!"
        return 1
    fi

    # Replace original records file
    if mv -- "$temp_file" "$records_file"; then
        echo "Record updated successfully!"
    else
        rm -f -- "$temp_file"
        echo "Error: Could not update record!"
        return 1
    fi
}
