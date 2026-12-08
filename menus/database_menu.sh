
#!/usr/bin/env bash

run_database_menu_action() {
    local function_name="$1"
    local output
    local status=0
    local output_file

    if [[ "${DBMS_UI:-terminal}" != "zenity" ]]; then
        "$function_name"
        return $?
    fi

    output_file="$(mktemp)" || {
        print_error "Could not create a temporary output file."
        return 1
    }

    if "$function_name" >"$output_file"; then
        status=0
    else
        status=$?
    fi
    output="$(<"$output_file")"
    if ! rm -f -- "$output_file"; then
        print_error "Could not remove temporary output file: ${output_file}"
        return 1
    fi

    if [[ -n "$output" ]]; then
        if (( status == 0 )); then
            ui_info "BashDBMS" "$output"
        else
            print_error "$output"
        fi
    fi

    return "$status"
}

database_menu() {
    local choice

    while true; do
        ui_menu choice "Database Menu" \
            "Connected to: ${CURRENT_DB:-No database}" \
            1 "Create Table" \
            2 "List Tables" \
            3 "Drop Table" \
            4 "Insert Into Table" \
            5 "Select From Table" \
            6 "Delete From Table" \
            7 "Update Table" \
            8 "Back To Main Menu" || return 0

        case "$choice" in
            1) run_database_menu_action create_table ;;
            2) run_database_menu_action list_tables ;;
            3) run_database_menu_action drop_table ;;
            4) run_database_menu_action insert_record ;;
            5) run_database_menu_action select_records ;;
            6) run_database_menu_action delete_record ;;
            7) run_database_menu_action update_record ;;
            8) return 0 ;;
            "")
                print_error "Please enter a menu option."
                ;;
            *)
                print_error "Invalid choice. Please enter a number from 1 to 8."
                ;;
        esac
    done
}

