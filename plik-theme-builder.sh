#!/usr/bin/env bash
set -euo pipefail

# theme-builder.sh
#
# This script packages the modified HTML and CSS files of the Plik webapp
# into a self-extracting installer script.
#
# Source files (relative to this script directory, which is plik/):
#   webapp/partials/*.html  -> /home/plik/webapp/dist/partials/*.html
#   webapp/index.html       -> /home/plik/webapp/dist/index.html
#   webapp/css/style.css    -> /home/plik/webapp/dist/css/app.css
#
# Output (in this directory):
#   plik-dark-theme-installer.sh
#
# Usage (from repo root or from plik/):
#   cd plik
#   ./theme-builder.sh <theme-name>   # e.g. dark, mono

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log()  { printf '[INFO] %s\n' "$*" >&2; }
err()  { printf '[ERROR] %s\n' "$*" >&2; }
die()  { err "$@"; exit 1; }

SRC_ROOT="${1:-}"

if [[ -z "${SRC_ROOT}" ]]; then
  die "Usage: $(basename "$0") <theme-source-dir>"
fi

# Allow either absolute or relative theme directory paths
if [[ "${SRC_ROOT}" != /* ]]; then
  SRC_ROOT="${SCRIPT_DIR}/${SRC_ROOT}"
fi

if [[ ! -d "${SRC_ROOT}" ]]; then
  die "Theme source directory does not exist: ${SRC_ROOT}"
fi

# Normalize and derive theme name from the last path component
THEME_BASENAME="$(basename "${SRC_ROOT}")"

INSTALLER_OUT="${SCRIPT_DIR}/plik-${THEME_BASENAME}-theme-installer.sh"

SRC_PARTIALS_DIR="${SRC_ROOT}/partials"
SRC_INDEX_HTML="${SRC_ROOT}/index.html"
SRC_STYLE_CSS="${SRC_ROOT}/css/style.css"

require_file() {
  local path="$1"
  [[ -f "$path" ]] || die "Required file not found: $path"
}

main() {
  require_file "$SRC_INDEX_HTML"
  require_file "$SRC_STYLE_CSS"

  # Create a parent temp dir and a 'payload' subdir where the tree will live.
  # The tarball itself is kept OUTSIDE of the payload dir to avoid:
  #   tar: .: file changed as we read it
  local stage_parent stage_dir
  stage_parent="$(mktemp -d)"
  stage_dir="${stage_parent}/plik-theme"

  cleanup() {
    if [[ -n "${stage_parent:-}" && -d "${stage_parent:-}" ]]; then
      rm -rf "${stage_parent}"
    fi
  }
  trap cleanup EXIT

  mkdir -p \
    "${stage_dir}/partials" \
    "${stage_dir}/css"

  # Copy sources into staging tree (names as per target dist layout).
  # Copy all partials, preserving their filenames.
  if compgen -G "${SRC_PARTIALS_DIR}/*.html" > /dev/null; then
    cp "${SRC_PARTIALS_DIR}"/*.html "${stage_dir}/partials/"
  fi
  cp "$SRC_INDEX_HTML"   "${stage_dir}/index.html"
  cp "$SRC_STYLE_CSS"    "${stage_dir}/css/app.css"

  # Create tar.gz payload from the staging directory.
  # Note: we 'cd' into stage_parent and archive only the 'plik-theme' subdir,
  # producing a tar that, when extracted, creates WORKDIR/plik-theme/...
  local payload_tar="${stage_parent}/payload.tar.gz"
  (
    cd "${stage_parent}"
    tar -czf "${payload_tar}" plik-theme
  )

  log "Building self-extracting installer: ${INSTALLER_OUT}"

  cat > "${INSTALLER_OUT}" << 'EOF_INSTALLER'
#!/usr/bin/env bash
set -euo pipefail

TARGET_ROOT="/home/plik/webapp/dist"

info()  { printf '[INFO] %s\n' "$*" >&2; }
error() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") [--extract [DIR]]

  --extract [DIR]   Only extract the embedded payload into DIR (default: ./payload/)
                    and do not install anything into ${TARGET_ROOT}.
EOF
}

# Decide which script source to read from:
# - When executed from a file, use $0
# - When piped via wget|sh or curl|sh, $0 is not a readable file, so
#   we first dump stdin into a temporary file and use that instead.
get_script_source() {
  local script_src
  if [ -f "$0" ] && [ -r "$0" ]; then
    script_src="$0"
  else
    script_src="$(mktemp)"
    # Read all of stdin into the temp file so later consumers (awk/tail)
    # operate on a stable on-disk copy of the script.
    cat > "$script_src"
    # Ensure the temporary script copy is removed on exit.
    trap "rm -f \"$script_src\"" EXIT
  fi
  printf '%s\n' "$script_src"
}

# Extract embedded payload into the given directory (or ./plik-theme)
extract_only() {
  local out_dir="${1:-./plik-theme}"
  info "Extracting payload into: ${out_dir}"
  mkdir -p "${out_dir}"

  # Use a dedicated local WORKDIR and avoid relying on global traps
  local WORKDIR
  WORKDIR="$(mktemp -d)"

  # shellcheck disable=SC2064
  trap "rm -rf \"${WORKDIR}\"" RETURN

  # Resolve script source so this works both when executed from a file
  # and when the installer is piped into the shell.
  local script_src
  script_src="$(get_script_source)"

  local payload_line
  payload_line=$(awk '/^__PAYLOAD_BELOW__/ {print NR + 1; exit 0; }' "$script_src")
  tail -n +"${payload_line}" "$script_src" | base64 -d | tar -C "${WORKDIR}" -xzf -

  # Move extracted payload to requested directory
  if [ -d "${WORKDIR}/plik-theme" ]; then
    # plik-theme/ is the root in the archive
    cp -R "${WORKDIR}/plik-theme/"* "${out_dir}/"
  else
    cp -R "${WORKDIR}/"* "${out_dir}/"
  fi

  info "Extraction complete."
}

main() {
  if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
    usage
    exit 0
  fi

  if [ "${1:-}" = "--extract" ]; then
    shift
    extract_only "${1:-}"
    exit 0
  fi

  info "Installing updated files into ${TARGET_ROOT} ..."

  # Ensure target directories exist
  mkdir -p \
    "${TARGET_ROOT}/partials" \
    "${TARGET_ROOT}/css"

  # Extract embedded payload to a temp directory
  WORKDIR="$(mktemp -d)"
  cleanup() {
    rm -rf "${WORKDIR}"
  }
  trap cleanup EXIT

  # Resolve script source so this works when executed from a file
  # as well as when streamed via wget|sh or curl|sh.
  local script_src
  script_src="$(get_script_source)"

  PAYLOAD_LINE=$(awk '/^__PAYLOAD_BELOW__/ {print NR + 1; exit 0; }' "$script_src")
  tail -n +"${PAYLOAD_LINE}" "$script_src" | base64 -d | tar -C "${WORKDIR}" -xzf -

  # Note: payload tar contains a top-level 'plik-theme/' directory.
  install -m 0644 "${WORKDIR}/plik-theme/index.html"    "${TARGET_ROOT}/index.html"
  install -m 0644 "${WORKDIR}/plik-theme/css/app.css"   "${TARGET_ROOT}/css/app.css"

  # Install all partials
  if [ -d "${WORKDIR}/plik-theme/partials" ]; then
    mkdir -p "${TARGET_ROOT}/partials"
    for f in "${WORKDIR}/plik-theme/partials/"*.html; do
      [ -e "$f" ] || continue
      install -m 0644 "$f" "${TARGET_ROOT}/partials/$(basename "$f")"
    done
  fi

  info "Installation complete."
}

main "$@"
exit 0

__PAYLOAD_BELOW__
EOF_INSTALLER

  # Append base64-encoded payload to the installer
  base64 "${payload_tar}" >> "${INSTALLER_OUT}"

  chmod +x "${INSTALLER_OUT}"

  log "Installer created: ${INSTALLER_OUT}"
  log "To install on a target host, copy it there and run:"
  log "  ./$(basename "${INSTALLER_OUT}")"
}

main "$@"
