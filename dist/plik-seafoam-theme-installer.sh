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
