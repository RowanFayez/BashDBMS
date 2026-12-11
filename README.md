# BashDBMS

BashDBMS is a modular database-management project written in Bash. Its scripts
are sourced by one entry point so menu actions can share functions and the
`CURRENT_DB` variable in the same Bash process.

## Run the project

### 1. Install the requirements

- Bash and Git.
- Optional GUI: Zenity. On Windows, use WSL with WSLg enabled to display
  Zenity windows.

For the GUI, install Zenity and xdotool in Ubuntu on WSL with:

```bash
sudo apt update
sudo apt install zenity xdotool
```

### 2. Download the project

In a terminal, clone the repository and enter its folder:

```bash
git clone https://github.com/RowanFayez/BashDBMS.git
cd BashDBMS
```

### 3. Start BashDBMS

Run the terminal version with:

```bash
bash dbms.sh
```

For the separate Zenity GUI, run this in WSL with WSLg enabled:

```bash
bash dbms_zenity.sh
```

The GUI checks for Zenity and a graphical display before starting. On Windows,
the project must be accessible from WSL (for example, under `/mnt/c/...`); Git
Bash does not provide the WSLg display needed by Zenity.

Zenity dialogs use a consistent size and are moved to the same screen position
with xdotool. The GUI forces Zenity to use WSLg's X11 display for positioning.

### 4. Use the menu

Choose an action in the selected interface. Create, list, connect to, or drop
databases from the main menu. New databases are stored under `data/databases/`.
Dropping a database asks for confirmation before removing its directory and
contents. Choose **Exit** to close the application.

After a successful connection, the database menu displays table and record
options. Their prompts and results use Zenity dialogs. Choose **8** to return
to the main menu.

You can also launch the application from another working directory by passing
the full path to `dbms.sh`:

```bash
bash "/path/to/BashDBMS/dbms.sh"
```

The script locates its own directory, so the caller's current directory does
not determine where project files or data are found.

## Main menu

1. **Create Database** — creates a directory under `data/databases`.
2. **List Databases** — lists database directories in that location.
3. **Connect To Database** — sets `CURRENT_DB` and calls the database menu.
4. **Drop Database** — asks for confirmation before deleting that database and
   its contents.
5. **Exit** — returns from the application.

Database names may contain letters, numbers, underscores, and hyphens. The drop
prompt accepts `y`, `Y`, `yes`, `Yes`, or `YES`; any other answer cancels.

The database menu provides these table and record operations:

1. Create Table
2. List Tables
3. Drop Table
4. Insert Into Table
5. Select From Table
6. Delete From Table
7. Update Table
8. Back To Main Menu

## Project structure

```text
BashDBMS/
├── dbms.sh
├── dbms_zenity.sh
├── config/
│   └── config.sh
├── lib/
│   ├── common.sh
│   ├── zenity.sh
│   ├── validation.sh
│   └── storage.sh
├── menus/
│   ├── main_menu.sh
│   └── database_menu.sh
├── database/
│   ├── create_database.sh
│   ├── list_databases.sh
│   ├── connect_database.sh
│   └── drop_database.sh
├── table/
│   ├── create_table.sh
│   ├── list_tables.sh
│   └── drop_table.sh
├── records/
│   ├── insert_record.sh
│   ├── select_records.sh
│   ├── delete_record.sh
│   └── update_record.sh
└── data/
    └── databases/
```

- `dbms.sh` loads configuration, shared libraries, menus, and operation scripts,
  then starts the main menu when run directly.
- `config/config.sh` resolves `BASE_DIR` from its own location and defines
  `DATA_DIR`, `DB_DIR`, and the initially empty `CURRENT_DB`.
- `lib/` contains common terminal output, validation, and filesystem helpers.
- `menus/` contains the main menu and the database-menu placeholder.
- `database/` contains the implemented database directory operations.
- `table/` and `records/` reserve separate modules for future operations.
- `data/databases/` stores database directories created by the application.

## Check Bash syntax

Run this from the project root in Bash:

```bash
while IFS= read -r -d '' script; do
    bash -n "$script" || exit 1
done < <(find . -type f -name '*.sh' -not -path './.git/*' -print0)
```

## Link of demo video
https://drive.google.com/file/d/11Q9ou4Tw5mR8-XwF9uai-M60S-ubqX-T/view?usp=sharing

