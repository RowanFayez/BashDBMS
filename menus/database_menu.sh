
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
            1) create_table ;;
            2) list_tables ;;
            3) drop_table ;;
            4) insert_record ;;
            5) select_records ;;
            6) delete_record ;;
            7) update_record ;;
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

