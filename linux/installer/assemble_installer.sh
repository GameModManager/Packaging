#!/usr/bin/env bash
#
# assemble_installer.sh — build the GameModManager Qt Installer Framework
# (QtIFW) Linux installers from the built gamemodmanager binary.
#
# Produces (in <output-dir>):
#   - offline installer:              GameModManager-<version>-linux.run
#   - online installer (--online):    GameModManager-<version>-linux-online.run
#   - update repository (--online):   repository/  (consumed by repogen consumers)
#
# Usage:
#   assemble_installer.sh (--layout <dir> | --binary <path>) --version <ver> [options]
#
# Options:
#   --layout <dir>         Portable layout produced by linux/standalone/assemble.sh
#                          (bin/, lib/, qt/, plugins/, gamemodmanager.sh, ...).
#                          This is what a working install needs.
#   --binary <path>        Bare gamemodmanager binary (development only: it has
#                          no bundled libraries and will not run on its own)
#   --version <ver>        Version string, e.g. 0.3.16 (required)
#   --online               Also build the online installer + update repository
#   --repository-url <url> Repository URL embedded in the online installer.
#                          Default: file://<output-dir>/repository (local testing)
#   --source-dir <dir>     Directory holding config.xml + packages/.
#                          Default: the directory this script lives in
#   --output-dir <dir>     Directory for the installers and repository.
#                          Default: <source-dir>
#   --binarycreator <exe>  binarycreator executable.
#                          Default: binarycreator from PATH
#   --repogen <exe>        repogen executable.
#                          Default: repogen from PATH
#
# CMake drives this script from linux/installer/CMakeLists.txt, passing the
# GMM_VERSION / GMM_BINARY_DIR values as --version / --binary.

set -euo pipefail

# ---------------------------------------------------------------------------
# Defaults
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="${SCRIPT_DIR}"
OUTPUT_DIR="${SOURCE_DIR}"
BINARY_CREATOR="binarycreator"
REPOGEN="repogen"
ONLINE=0
REPO_URL=""
BINARY=""
LAYOUT=""
VERSION=""

usage() {
    sed -n '2,35p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

# ---------------------------------------------------------------------------
# Argument parsing
# ---------------------------------------------------------------------------
while [ $# -gt 0 ]; do
    case "$1" in
        --binary)        BINARY="$2";        shift 2 ;;
        --layout)        LAYOUT="$2";        shift 2 ;;
        --version)       VERSION="$2";       shift 2 ;;
        --online)        ONLINE=1;           shift ;;
        --repository-url) REPO_URL="$2";     shift 2 ;;
        --source-dir)    SOURCE_DIR="$2";    shift 2 ;;
        --output-dir)    OUTPUT_DIR="$2";    shift 2 ;;
        --binarycreator) BINARY_CREATOR="$2"; shift 2 ;;
        --repogen)       REPOGEN="$2";       shift 2 ;;
        -h|--help)       usage; exit 0 ;;
        *)
            echo "error: unknown option: $1" >&2
            usage
            exit 1
            ;;
    esac
done

if [ -z "${BINARY}" ] && [ -z "${LAYOUT}" ]; then
    echo "error: --layout or --binary is required" >&2
    usage
    exit 1
fi
if [ -z "${VERSION}" ]; then
    echo "error: --version is required" >&2
    usage
    exit 1
fi

# ---------------------------------------------------------------------------
# Input validation
# ---------------------------------------------------------------------------
if [ -n "${LAYOUT}" ]; then
    [ -x "${LAYOUT}/gamemodmanager.sh" ] || { echo "error: not a portable layout: ${LAYOUT}" >&2; exit 1; }
else
    [ -f "${BINARY}" ] || { echo "error: built binary not found: ${BINARY}" >&2; exit 1; }
fi
[ -f "${SOURCE_DIR}/config.xml" ] || { echo "error: config.xml not found in ${SOURCE_DIR}" >&2; exit 1; }
[ -f "${SOURCE_DIR}/packages/com.gamemodmanager.core/meta/package.xml" ] \
    || { echo "error: com.gamemodmanager.core package.xml not found in ${SOURCE_DIR}" >&2; exit 1; }

SOURCE_DIR="$(cd "${SOURCE_DIR}" && pwd)"
mkdir -p "${OUTPUT_DIR}"
OUTPUT_DIR="$(cd "${OUTPUT_DIR}" && pwd)"

# Resolve QtIFW tools (CMake may pass an explicit path; fall back to PATH).
if [ -n "${BINARY_CREATOR}" ] && ! [ -x "${BINARY_CREATOR}" ]; then
    BINARY_CREATOR="$(command -v "${BINARY_CREATOR}" || true)"
fi
BINARY_CREATOR="$(command -v "${BINARY_CREATOR}" || true)"
if [ -z "${BINARY_CREATOR}" ]; then
    echo "error: binarycreator not found — install Qt Installer Framework or pass --binarycreator" >&2
    exit 1
fi

if [ "${ONLINE}" -eq 1 ]; then
    if [ -n "${REPOGEN}" ] && ! [ -x "${REPOGEN}" ]; then
        REPOGEN="$(command -v "${REPOGEN}" || true)"
    fi
    REPOGEN="$(command -v "${REPOGEN}" || true)"
    if [ -z "${REPOGEN}" ]; then
        echo "error: repogen not found — required for the online repository (--online)" >&2
        exit 1
    fi
fi

# ---------------------------------------------------------------------------
# Stage the payload + metadata with the version baked in
# ---------------------------------------------------------------------------
STAGE_DIR="${OUTPUT_DIR}/.installer-stage"
rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}/config" "${STAGE_DIR}/packages"
trap 'rm -rf "${STAGE_DIR}"' EXIT

# 1. Copy the built binary into the package payload (source-tree data dir;
#    it is git-ignored so it never gets committed).
cp -R "${SOURCE_DIR}/packages/com.gamemodmanager.core" "${STAGE_DIR}/packages/"
DATA_DIR="${STAGE_DIR}/packages/com.gamemodmanager.core/data"
mkdir -p "${DATA_DIR}"
if [ -n "${LAYOUT}" ]; then
    cp -a "${LAYOUT}/." "${DATA_DIR}/"
else
    cp "${BINARY}" "${DATA_DIR}/gamemodmanager"
    chmod +x "${DATA_DIR}/gamemodmanager"
fi
sed -i "s|<ReleaseDate>.*</ReleaseDate>|<ReleaseDate>$(date +%F)</ReleaseDate>|" \
    "${STAGE_DIR}/packages/com.gamemodmanager.core/meta/package.xml"
sed -i "s/@GMM_VERSION@/${VERSION}/g" \
    "${STAGE_DIR}/packages/com.gamemodmanager.core/meta/package.xml"

# 3. Generate the effective config.xml (version + repository URL handling).
if [ "${ONLINE}" -eq 1 ]; then
    if [ -z "${REPO_URL}" ]; then
        REPO_URL="file://${OUTPUT_DIR}/repository"
    fi
    # Escape & and \ so sed treats them literally in the replacement.
    REPO_URL_ESC="$(printf '%s' "${REPO_URL}" | sed 's/[&\\]/\\&/g')"
    sed -e "s/@GMM_VERSION@/${VERSION}/g" \
        -e "s|@GMM_REPOSITORY_URL@|${REPO_URL_ESC}|g" \
        "${SOURCE_DIR}/config.xml" > "${STAGE_DIR}/config/config.xml"
else
    sed -e "s/@GMM_VERSION@/${VERSION}/g" \
        -e "/<RemoteRepositories>/,/<\/RemoteRepositories>/d" \
        "${SOURCE_DIR}/config.xml" > "${STAGE_DIR}/config/config.xml"
fi

# ---------------------------------------------------------------------------
# Offline installer
# ---------------------------------------------------------------------------
OFFLINE_INSTALLER="${OUTPUT_DIR}/GameModManager-${VERSION}-linux.run"
echo "==> Building offline installer: ${OFFLINE_INSTALLER}"
"${BINARY_CREATOR}" --offline-only \
    -c "${STAGE_DIR}/config/config.xml" \
    -p "${STAGE_DIR}/packages" \
    "${OFFLINE_INSTALLER}"
chmod +x "${OFFLINE_INSTALLER}"

# ---------------------------------------------------------------------------
# Online installer + update repository (--online)
# ---------------------------------------------------------------------------
if [ "${ONLINE}" -eq 1 ]; then
    REPO_DIR="${OUTPUT_DIR}/repository"
    echo "==> Building update repository: ${REPO_DIR}"
    "${REPOGEN}" -p "${STAGE_DIR}/packages" "${REPO_DIR}"

    ONLINE_INSTALLER="${OUTPUT_DIR}/GameModManager-${VERSION}-linux-online.run"
    echo "==> Building online installer: ${ONLINE_INSTALLER}"
    "${BINARY_CREATOR}" -n \
        -c "${STAGE_DIR}/config/config.xml" \
        -p "${STAGE_DIR}/packages" \
        "${ONLINE_INSTALLER}"
    chmod +x "${ONLINE_INSTALLER}"
fi

echo "==> Done: GameModManager ${VERSION} Linux installer"
