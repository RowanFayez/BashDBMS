#!/usr/bin/env bash

# Keep missing operations from ending the menu; their case returns to the loop.
run_main_menu_action() {
    local function_name="$1"
    local expected_file="$2"

    if ! declare -F "$function_name" >/dev/null; then
        print_error "${function_name} is not implemented. Expected in ${expected_file}."
        return 1
    fi

    "$function_name"
}

main_menu() {
    local choice

    while true; do
        print_header "BashDBMS Main Menu"
        printf '1) Create Database\n'
        printf '2) List Databases\n'
        printf '3) Connect To Database\n'
        printf '4) Drop Database\n'
        printf '5) Exit\n'

        if ! read -r -p "Choose an option: " choice; then
            printf '\n'
            return 0
        fi

        case "$choice" in
            1)
                run_main_menu_action create_database "database/create_database.sh" || continue
                ;;
            2)
                run_main_menu_action list_databases "database/list_databases.sh" || continue
                ;;
            3)
                run_main_menu_action connect_database "database/connect_database.sh" || continue
                ;;
            4)
                run_main_menu_action drop_database "database/drop_database.sh" || continue
                ;;
            5)
                print_success "Goodbye."
                return 0
                ;;
            "")
                print_error "Please enter a menu option."
                ;;
            *)
                print_error "Invalid choice. Please enter a number from 1 to 5."
                ;;
        esac
    done
}
