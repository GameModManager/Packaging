#!/usr/bin/env bash
#
# assemble_portable.sh — build the portable (no-installer) distribution.
#
# Referenced by the CI release workflow (projects/Core/.github/workflows/release.yml):
#   packaging/assemble_portable.sh <linux-artifact-dir> <windows-artifact-dir> <output-name>
#
# Collects the built binaries from the artifact directories into <output-name>/
# and creates a tarball of the portable distribution.

set -euo pipefail

LINUX_ARTIFACT_DIR="${1:-}"
WINDOWS_ARTIFACT_DIR="${2:-}"
OUTPUT_NAME="${3:-GameModManager-Portable}"

if [ -z "${LINUX_ARTIFACT_DIR}" ]; then
    echo "Usage: $0 <linux-artifact-dir> <windows-artifact-dir> <output-name>" >&2
    exit 1
fi

rm -rf "${OUTPUT_NAME}" "${OUTPUT_NAME}.tar.gz"
mkdir -p "${OUTPUT_NAME}"

# Linux artifact: binary + bundled lib/ + gamemodmanager.sh launcher.
if [ -d "${LINUX_ARTIFACT_DIR}" ]; then
    cp -R "${LINUX_ARTIFACT_DIR}/." "${OUTPUT_NAME}/"
else
    echo "warning: linux artifact dir not found: ${LINUX_ARTIFACT_DIR}" >&2
fi

# Windows binary (optional).
if [ -n "${WINDOWS_ARTIFACT_DIR}" ] && [ -f "${WINDOWS_ARTIFACT_DIR}/gamemodmanager.exe" ]; then
    cp "${WINDOWS_ARTIFACT_DIR}/gamemodmanager.exe" "${OUTPUT_NAME}/"
fi

# Tarball the portable distribution.
tar -czf "${OUTPUT_NAME}.tar.gz" "${OUTPUT_NAME}"

echo "Portable distribution ready:"
echo "  ${OUTPUT_NAME}/"
echo "  ${OUTPUT_NAME}.tar.gz"
