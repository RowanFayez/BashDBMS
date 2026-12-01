#!/usr/bin/env bash

# Resolve the project root from this file, not from the caller's working directory
BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
DATA_DIR="${BASE_DIR}/data"
DB_DIR="${DATA_DIR}/databases"
CURRENT_DB=""
