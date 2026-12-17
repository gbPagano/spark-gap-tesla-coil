#!/usr/bin/env bash
set -e

FILE="${1:-main.typ}"
PDF="${FILE%.typ}.pdf"

typst compile --pdf-standard a-2b "$FILE"
zathura "$PDF" &

typst watch --pdf-standard a-2b "$FILE"
