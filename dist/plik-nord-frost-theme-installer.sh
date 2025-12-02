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
y/fyvXwvD1/+D0CPIZUAaAEA
