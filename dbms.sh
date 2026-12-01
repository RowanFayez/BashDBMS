#!/usr/bin/env bash

# Bootstrap the config path from this entry point; config.sh then provides all
# project paths used by the rest of the application.
_DBMS_ENTRY_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)" || exit 1
source "${_DBMS_ENTRY_DIR}/config/config.sh"
unset _DBMS_ENTRY_DIR

source "${BASE_DIR}/lib/common.sh"
source "${BASE_DIR}/lib/validation.sh"
source "${BASE_DIR}/lib/storage.sh"

source "${BASE_DIR}/menus/main_menu.sh"
source "${BASE_DIR}/menus/database_menu.sh"

source "${BASE_DIR}/database/create_database.sh"
source "${BASE_DIR}/database/list_databases.sh"
source "${BASE_DIR}/database/connect_database.sh"
source "${BASE_DIR}/database/drop_database.sh"

source "${BASE_DIR}/table/create_table.sh"
source "${BASE_DIR}/table/list_tables.sh"
source "${BASE_DIR}/table/drop_table.sh"

source "${BASE_DIR}/records/insert_record.sh"
source "${BASE_DIR}/records/select_records.sh"
source "${BASE_DIR}/records/delete_record.sh"
source "${BASE_DIR}/records/update_record.sh"

main() {
    main_menu
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
