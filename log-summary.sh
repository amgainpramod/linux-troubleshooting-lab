#!/usr/bin/env bash

if [[ $# -ne 1 ]]; then
    printf 'Usage: %s LOG_FILE\n' "$0" >&2
    exit 2
fi

log_file=$1

if [[ ! -f "$log_file" || ! -r "$log_file" ]]; then
    printf 'Cannot read log file: %s\n' "$log_file" >&2
    exit 1
fi

printf 'File: %s\n' "$log_file"
awk '
    $3 == "ERROR" { errors++ }
    END { printf "Lines: %d\nErrors: %d\n", NR, errors }
' < "$log_file"
