#!/bin/bash

TOP=5
OUT=""
ERRORS_ONLY=0
SINCE=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        -n)
            TOP="$2"
            shift 2
            ;;
        -o|--output)
            OUT="$2"
            shift 2
            ;;
        --errors-only)
            ERRORS_ONLY=1
            shift
            ;;
        --since)
            SINCE="$2"
            shift 2
            ;;
        --)
            shift
            break
            ;;
        -*)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
        *)
            break
            ;;
    esac
done

if [[ -z "$1" || ( "${1##*.}" != "log" && "${1##*.}" != "LOG") ]]; then
  echo "Usage: $0 [-o|--output report.txt] [-n 5] [--errors-only] [--since "YYYY-MM-DD HH:MM:SS"] file.log" >&2
  exit 1
fi
LOGFILE="$1"

if [[ -n "$OUT" ]]; then
    exec > "$OUT"
fi

line_count=$(awk -v SINCE="$SINCE" \
'NF >= 3 {
    if (SINCE != "" && ($1 " " $2) < SINCE) next
    c++
} END {
    print c+0
}' "$LOGFILE")
printf "File: %s\nLines analyzed: %s\n\n" "$LOGFILE" "$line_count" 

echo "Level counts:"
awk -v SINCE="$SINCE" \
'NF>=3 {
    if (SINCE != "" && ($1 " " $2) < SINCE) next
    print $3
}' "$LOGFILE" \
  | sort \
  | uniq -c \
  | sort -nr \
  | awk '{printf "  %s: %s\n", $2, $1}'
echo

echo "Top $TOP messages:"
awk -v SINCE="$SINCE" -v ERRORS_ONLY="$ERRORS_ONLY" \
  '($3 == "ERROR" || ($3 == "WARN" && !ERRORS_ONLY)) && NF>=3 {
    if (SINCE != "" && ($1 " " $2) < SINCE) next
    print substr($0, index($0, $3))
  }' "$LOGFILE" \
  | sed -E \
  -e 's/[0-9]+ms/...ms/g' \
  -e 's/[0-9]+%/...%/g' \
  -e 's/([[:alnum:]_.-]+)=([^[:space:]]+)/\1=.../g' \
  -e 's/[0-9]+/.../g' \
  -e 's#[[^[:space:]]+/+.*# ...#g' \
  | sort \
  | uniq -c \
  | sort -nr \
  | head -n "$TOP"