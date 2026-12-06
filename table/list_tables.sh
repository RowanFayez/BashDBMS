
#!/usr/bin/env bash

list_tables()
{
    # Check if a database is connected
    if [[ -z "$CURRENT_DB" ]]; then
        echo "Error: No database is connected!"
        return 1
    fi

    # Get the database path
    database_path="${DB_DIR}/${CURRENT_DB}"

    # Check if database exists
    if [[ ! -d "$database_path" ]]; then
        echo "Error: Database does not exist!"
        return 1
    fi

    echo "========== TABLES =========="

    # Initialize counter
    count=0

    # Loop through table directories
    for table_path in "$database_path"/*
    do
        if [[ -d "$table_path" ]]; then
            count=$((count + 1))
            table_name="${table_path##*/}"

            echo "$count. $table_name"
        fi
    done

    # Check if no tables were found
    if [[ $count -eq 0 ]]; then
        echo "No tables found!"
    fi

    echo "============================"
}
