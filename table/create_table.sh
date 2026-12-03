
#!/usr/bin/env bash

create_table()
{
    # Check if a database is connected
    if [[ -z "$CURRENT_DB" ]]; then
        echo "Error: No database is connected!"
        return 1
    fi

    # Ask for table name
    read -r -p "Enter table name: " table_name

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
    read -r -p "Enter number of columns: " columns_count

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
        read -r -p "Enter column name: " column_name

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
        read -r -p "Enter data type (INT, STRING, FLOAT): " data_type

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


    

}
