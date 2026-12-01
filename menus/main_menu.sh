#!/usr/bin/env bash

main_menu() {
    local choice

    while true; do
        print_header
        printf '1) Database menu\n'
        printf '0) Exit\n'
        if ! read -r -p "Choose an option: " choice; then
            printf '\n'
            return 0
        fi

        case "$choice" in
            1)
                database_menu
                ;;
            0)
                return 0
                ;;
            *)
                print_error "Please choose 1 or 0."
                ;;
        esac
    done
}
