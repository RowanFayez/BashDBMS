
#!/usr/bin/env bash

insert_record()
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

    # Check if metadata exists
    if [[ ! -f "$metadata_file" || ! -f "$records_file" ]]; then
        echo "Error: Table files are missing!"
        return 1
    fi

    # Initialize arrays
    column_names=()
    column_types=()
    constraints=()
    values=()

    # Read metadata
    while IFS='|' read -r column_name data_type constraint
    do
        column_names+=("$column_name")
        column_types+=("$data_type")
        constraints+=("$constraint")
    done < "$metadata_file"

    # Check if metadata is empty
    if [[ ${#column_names[@]} -eq 0 ]]; then
        echo "Error: Table has no columns!"
        return 1
    fi

    # Get Primary Key position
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

    # Ask for column values
    echo "Enter record information:"

    for (( i=0; i<${#column_names[@]}; i++ ))
    do
        ui_input value "Enter value for ${column_names[$i]}:" || return 0

        # Validate value according to data type
        case "${column_types[$i]}" in
            INT)
                if [[ ! "$value" =~ ^-?[0-9]+$ ]]; then
                    echo "Error: ${column_names[$i]} must be an integer!"
                    return 1
                fi
                ;;

            FLOAT)
                if [[ ! "$value" =~ ^-?[0-9]+([.][0-9]+)?$ ]]; then
                    echo "Error: ${column_names[$i]} must be a number!"
                    return 1
                fi
                ;;

            STRING)
                if [[ -z "$value" || "$value" == *"|"* ]]; then
                    echo "Error: Invalid string value!"
                    return 1
                fi
                ;;

            *)
                echo "Error: Unknown data type!"
                return 1
                ;;
        esac

        values+=("$value")
    done

    # Check Primary Key uniqueness
    primary_key_value="${values[$pk_index]}"

    while IFS= read -r record
    do
        IFS='|' read -r -a existing_values <<< "$record"

        if [[ "${existing_values[$pk_index]}" == "$primary_key_value" ]]; then
            echo "Error: Primary Key already exists!"
            return 1
        fi
    done < "$records_file"

    # Save record
    (
        IFS='|'
        printf '%s\n' "${values[*]}"
    ) >> "$records_file"

    echo "Record inserted successfully!"
}
