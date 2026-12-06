#!/usr/bin/env bash

_DBMS_ENTRY_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)" || exit 1
export DBMS_UI=zenity
exec bash "${_DBMS_ENTRY_DIR}/dbms.sh" "$@"
