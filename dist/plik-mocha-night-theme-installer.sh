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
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
5sRDeSgP5aE8lIfyUB7KQ7m/8n9y2BwhAGgBAA==
