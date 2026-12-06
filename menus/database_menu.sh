#!/usr/bin/env bash

database_menu() {
    local choice

    while true; do
        print_header "Database Menu: ${CURRENT_DB:-No database connected}"
        printf '1) Create Table\n'
        printf '2) List Tables\n'
        printf '3) Drop Table\n'
        printf '4) Insert Into Table\n'
        printf '5) Select From Table\n'
        printf '6) Delete From Table\n'
        printf '7) Update Table\n'
        printf '8) Back To Main Menu\n'

        if ! read -r -p "Choose an option: " choice; then
            printf '\n'
            return 0
        fi

        case "$choice" in
            1) print_error "Create Table is not implemented yet." ;;
            2) print_error "List Tables is not implemented yet." ;;
            3) print_error "Drop Table is not implemented yet." ;;
            4) print_error "Insert Into Table is not implemented yet." ;;
            5) print_error "Select From Table is not implemented yet." ;;
            6) print_error "Delete From Table is not implemented yet." ;;
            7) print_error "Update Table is not implemented yet." ;;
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
