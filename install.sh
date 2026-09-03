#!/usr/bin/env bash
set -e

INSTALL_DIR="${HOME}/.local/bin"
mkdir -p "${INSTALL_DIR}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp "${SCRIPT_DIR}/thermals" "${INSTALL_DIR}/thermals"
chmod +x "${INSTALL_DIR}/thermals"

echo "Installed thermals to ${INSTALL_DIR}/thermals"
if [[ ":$PATH:" != *":${INSTALL_DIR}:"* ]]; then
    echo "Notice: ${INSTALL_DIR} is not in your PATH."
fi
