#!/bin/bash

set -euo pipefail

CONTRACT_NAME="${CONTRACT_NAME:-atomicmarket}"
PROJECT_DIR="${PROJECT_DIR:-atomicmarket}"
SOURCE_FILE="${SOURCE_FILE:-src/atomicmarket.cpp}"
INCLUDE_DIR="${INCLUDE_DIR:-include}"
RICARDIAN_DIR="${RICARDIAN_DIR:-resource}"
OUTPUT_FILE="${OUTPUT_FILE:-${PROJECT_DIR}/${CONTRACT_NAME}.wasm}"
OUTPUT_ABI="${OUTPUT_ABI:-${OUTPUT_FILE%.wasm}.abi}"

if [ ! -f "$SOURCE_FILE" ]; then
    echo "Error: Source file $SOURCE_FILE does not exist." >&2
    exit 1
fi

if [ -z "$PROJECT_DIR" ] || [ "$PROJECT_DIR" = "/" ]; then
    echo "Error: Refusing to use unsafe PROJECT_DIR '$PROJECT_DIR'." >&2
    exit 1
fi

mkdir -p "$PROJECT_DIR"
rm -rf "${PROJECT_DIR:?}"/*

cdt-cpp -abigen \
    -contract "$CONTRACT_NAME" \
    -o "$OUTPUT_FILE" \
    "$SOURCE_FILE" \
    -I "$INCLUDE_DIR" \
    -R "$RICARDIAN_DIR"

if [ ! -f "$OUTPUT_FILE" ]; then
    echo "Compilation failed, no WASM file produced at $OUTPUT_FILE." >&2
    exit 1
fi

if [ ! -f "$OUTPUT_ABI" ]; then
    echo "Compilation failed, no ABI file produced at $OUTPUT_ABI." >&2
    exit 1
fi

echo "Compilation successful."
echo "WASM: $OUTPUT_FILE"
echo "ABI:  $OUTPUT_ABI"
