#!/bin/bash
# system-helper: full-fledged shell scripting project

set -euo pipefail
IFS=$'\n\t'

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

# Directories
LOG_DIR="$(pwd)/logs"
BACKUP_DIR="$(pwd)/backups"
mkdir -p "$LOG_DIR" "$BACKUP_DIR"

# Functions
show_menu() {
    echo -e "${GREEN}System Helper Menu:${NC}"
    echo "1) Show system info"
    echo "2) List files in a directory"
    echo "3) Disk usage summary"
    echo "4) Recent logs"
    echo "5) Backup directory"
    echo "6) Exit"
}

system_info() {
    echo -e "${GREEN}System Information:${NC}"
    uname -a
    echo "Uptime: $(uptime -p)"
    free -h
}

list_files() {
    read -p "Enter directory path: " dir
    if [ -d "$dir" ]; then
        echo "Files in $dir:"
        ls -l "$dir"
    else
        echo -e "${RED}Directory does not exist!${NC}"
    fi
}

disk_usage() {
    echo -e "${GREEN}Disk Usage:${NC}"
    df -h
}

recent_logs() {
    LOG_FILE="/var/log/syslog"
    if [ -r "$LOG_FILE" ]; then
        echo -e "${GREEN}Last 10 log lines:${NC}"
        tail -n 10 "$LOG_FILE"
    else
        echo -e "${RED}No readable syslog found.${NC}"
    fi
}

backup_directory() {
    read -p "Enter directory to backup: " src
    if [ -d "$src" ]; then
        dest="$BACKUP_DIR/backup_$(basename $src)_$(date +%Y-%m-%d_%H-%M-%S).tar.gz"
        tar -czf "$dest" "$src"
        echo "Backup created: $dest"
    else
        echo -e "${RED}Directory not found!${NC}"
    fi
}

# Arguments parsing
if [ $# -gt 0 ]; then
    case "$1" in
        --info) system_info ;;
        --list) list_files ;;
        --disk) disk_usage ;;
        --logs) recent_logs ;;
        --backup) backup_directory ;;
        *) echo -e "${RED}Unknown argument: $1${NC}" ;;
    esac
    exit 0
fi

# Main interactive loop
while true; do
    show_menu
    read -p "Enter choice [1-6]: " choice
    case "$choice" in
        1) system_info ;;
        2) list_files ;;
        3) disk_usage ;;
        4) recent_logs ;;
        5) backup_directory ;;
        6) echo "Exiting..."; exit 0 ;;
        *) echo -e "${RED}Invalid choice!${NC}" ;;
    esac
    echo ""
done
