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
H4sIAAAAAAAAA+w96VocR5L6radIl2YMjKm+oBsJAR4kkMwYCRmQPLv77ecvuyq7u0QdPXVwGGuf
ZZ9ln2wj8qj7AjUga1SfLerIjIyMO/LquW2d6eGMOaz76K6uHlwbwyH+7W8Me+m/6nrUH/b7a6NB
b2Oj/6jXX+utDR6R4Z1hlLqiIKQ+IY/8aGx5H/3Kck3f/6TXPOG/5ZrssjMLHXvBbSCDR+vrFfzv
9/rDjRz/h721tUekt2A8Sq9/c/5vfWd6Rng1ZwQZv/N4C/8Qd6rT+XxbQ+nQdh4TuLZmjJrilj9+
p+vkzf7pLtH11FuHhZQYM+oHLNzWonCiP9VIN1/ApQ7b1s4tdjH3/FAjhueGzIUKF5YZzrZNdm4Z
TOcPq8RyrdCith4Y1Gbb/UpwJgsM35qHluemIIbMgTaof0Umls1INLc9apKA+dhEEVb8hJeAS6Nw
5vla5ksM/g0NZxaLyAvP/GidWdRdJS+h9zYL9F039CyXEVkkAQBtJo2GVghoAb3HoH6ALj5qO1td
fpMuiPR+eXKSJbdtuWdk5rPJtmYEQfecuabnd+BWIz6zt7UgvAJUZowBkZHJSI/LsMsLdKvhAO8/
H4gBmuU57eFku/pq98PBy6O3Jd0VsIAloRGFxDKQ3aLVCT3Hxw78E2O21RVyKx7GnnmVgmda58Qy
hSRqOxkOcyR+2t/d2z/O4BCrAvORaygIvmfbzAdZYG70MvTtHKS4JcOmQQC0gSoUBMPXJ3ZkmSWl
8zV8L49dAdN3hwc/k8Oj10cFZKvRAJVy9DWCTNANkGbm17Qi+t3f2aKS2E+6v2k778A+bHUpyCt8
qm62C+02dOD06B2Yk7fvb4r/M4G/b01nIZlZpslc/TJo6git/YwX8NaaCOX/bRyFoeeS778nVvCK
0TDy2b5LxzYzl5ewANDOMiganqUVLPVdBPZFa2xC0dH2ppbbXHxny1J9n1AyobrtGWdoKqwdspvB
AjhSC21RxGlHjbshxvU1wu3w4p8+fV6Pv3fHwfz5vRNF/e1Q02nTZ0WilsUL8nLhM9eYKYlBIKLj
Dycuhm0BYYKllfadl1Vu0f0zdjX2qG/qniTBS89xqGsS8CqsEZxo9+FINbXCWTRuT6lZGM6DzW5X
1OsYntP1PS/Up9MuBnXd0Ges69AgbKOcBVoKqJKOJ17kGwxiIpPdnj438hHLxPHGGM6tNLqLWnRK
XYlwhcqXBI66c0x1Z0+rSbYoCYAoYWJNO1nb8e/kXCoJ8GX7kxo5rvhU8loErcxPBcX8NSrB7tvX
7w93j/9xQj4c7P9ajE1VTEvdaWRTX+exLRIVbypj0BwS8jEXkh8dneai4a0J2BRQFiU6/ElrGRhz
VHPcHgMXXiJyBqaFOWQbQtWt+c4rzyccBs/QAAi5vi4BjQye50meI4DoS54GAljkC2nMkEJknyTw
jW3tY5z+fAwyyc5Hek5FQaS5uMu3MfEh77zw/LNVMHNmBDkTEW5qDHmsBU91zcoU8BbNQtJnKzWr
awGTw1bgBR1FygUSzYcXHnq449uVu1Ljf5i030kbtxj/HQ2+jf/ey5Xjvxz5WWwb9eO/g/5gtJ4f
/+0P+t/Gf+/j6v6NvAKnGJC/dR8//vsEbvUJhWj+mptv+exY9tUm0Q644xWJMniDTRL59rLW6XSx
WNDln/VjxuOOzoU3mQy0FQDhOzRc1uTz8wTuBcNBm02y3uul3vJRwk3iYjX7+eNPi8HqDTOtyLkB
UsPPQ+pozlxyQt2gGjEPigRQQvcFxaDpMX7pMC9UKGG12BG3r/7jE4tNrEttJRPiqE4zZ8wgj4FE
GECgF9dWVm/aSAUhbwUnB+YWUMIwDST0I3bLbgXn0yf48Tf8Kj9WUBGKlgqOkpEa2QGde217Y2pz
peMTLkKGZhJGv9f7q4DgnTN/YnsXOggVpEIer48hlazhUB8Slk0ihXVOTdNyp/FzEaBjuXr2ba30
rpKfmH3OMP9aJbu+Re1VnDyxJukOWr9D//rD+WWdcuMoS9JyZyTeQurt+ZvkyWQyWWfy3ZgaZ1Pf
i1xTV5/XjMFkMHlOgHIGuKjIMCzXg4IQ6AMJsRKy8MyCPnCMHAjeZ5wQ1MXJIwtKmor2HzARQso/
4SlRlvSCyOWUyiK3SUIfSDSnPmiRgg3RsE9JAJy2iZjG4pb17w7YH0rwLYbyyw69FNNbm2Rj9HR+
uSKxAAgcJ8FW1bc0ngnTdZtN0FApsqe++NKGqU+fJHbNeEHlLF55dJ9t9D4L3X4Nvv0Cwg432y0x
lqjlMe737xVlsBhT1hLjLGq1SKzVILFWQOInMUHFzYu4FWBVu7E4S4Ohh958kwzWFRz1euyFkMRC
hVFGuaWhiNGRPjgxtzh7bDM9uApC5iSvX+AE3htqnPD3GHck37QTNvUYeX+QAiPq65GVeoVmO2WB
qo2F+Oz50PukH/NLEni2ZZIn6+O1p2sDrreSRLN+xqgKmvQKhm5tUGroRhWGblBt6GwWYmwCJsQQ
RrvTGzFHfONDHdzAoMOB2GE+Z74BZiz1OZhR07tA1+KydEfo5gz9xmryfG4FVsjM1BvkROqRGqF1
rkKZMlx5gyYzPDH0kWq0I4DIKbgMBaV8DnpIsVRRy3VjkZx7gBqH6DObIhbPs54t8Xs8VuXjTSjY
cuipHkpB4GexX1JcVL0ds2fjjXFRyon20otAp4FX4A5vJ39clMqFr4Ojz2JMi5kqlrQ9GioSVxCD
j4zq49CVdUwrmNsU0LVcLoFjHMHNRQVDyQcg5Esxys3HO4nvXRDIAaFzDiMX9IrQgLxg0IA1iWzQ
2khYMmGgdkgHyv+XHLgTw9H/rfie8pkGtY1lIPz5jOikjzKwwh24lLkfiGQgmArfu1SWOO7GxGaS
QeC+p64O8usEAJXjLT58hNzNmlzpcjVG8lF08RRnCFBSOiHeXVfwK+PFU8JbtH2SmT4FpwSoxO9V
kLZJUM/GNitX+U8KE6DgnLrM1pEUwJj2qCmQRs8YGkx1FMdXRUcdvLvOMr3fy9grGa3FRixnrtYr
cUeh8RyHqWQR55TEU6MAXgDh9AufghKMfUbPdHxRlM30/6rJPZ9Oud/c8725iNpMuNN/B93I9lQq
2dNKHxZ/4baMS1VWntL0SQojD6Rt6XUGw4AwsMK6F4X1QnEDbmaCXw4uYyyeDtfX16Wx4H1H/HN9
jzsZm1qwDPokkXtpCAeJLTaBsjqKrizhoRsKgX99hcll0cOgCUagthWEQgrAFugSixxO+ehJvc+E
TohJCs2bqH/a2Kz1cq1sEuBgSvZzbOoVmBtHGHnGAdf7Ka4noUjsnXMlkk4JP1yp3hk3gOV17PUN
KRHXhZzNsOwKXiia99I013GBW0vt5Xqr1Bdi2RwUcOnnFKU1E0H4MukS5YKQhlFQiDGGYMrq9K80
0gE5PMTFYEHkOLi4j4sixjS6epO3grEYVnSnpc5WqXu5wfzl+KVnSif0Lx9nyPVMPF5liapJjlZY
LIGQRpg/6HG+Ewdgcf4zHPYSc3rqnTGXV+2EeAvBJ6OGqlXqIDKxUD78Ud1+ZtA1OomNNvXPCB9U
Bm9vQ+AqkKU53quIS3oxz6Q296W+ZULAAZqVTvYFOOHlsKSOzEJzWK1e6UAstm69ztOhEEoBRgYP
jUqKoUsQjXG1JnfeuJ7UBhNNOJiAgHSDlwL1V5FMjSXPm9cel3cekxJ/OqbLvVUi/+sMhyvV4YTo
ghCpVfWYCYxbi3Q63CwJMyRssVy1PE1ISqUGqEoKxekJ3Zx4RsEijNcMk/UEOE7pVfkX0o8Jjexq
VlUpa9nnGHouCCvrlChX3ynub+e+lbY9FTlJ3tR+TqSLH6cYV+XDHuH/BlX+79mzZ9kvafbfMnQp
Hz8vSXIHVUluklOmqKmkJfMuLTglOptWtBJmWe4cHTk2D32iq48DZjPj5oKlqLleTcvyGK8ksuI4
bW6CZBhs5tlcoRWCmdc5GRyNNwZPe8qI7qIEiaXumNJ7LhGLVwMQNkJx+UIAkRvau5nnW7/jcgib
YGd5bC38tKhYCOsTMS1II37SmWu2CVMUdM5O0XJ5BNJCLbjk95JoUAW5o1jsa1CNvQ7zFZW6uHyc
hBfgcKV7RSTtfDAlEo18xJmLweuVrjBwroSex12NFCkMazSkwi9wpFwuY+bzEZzb0J5UK2lZ5VMA
LpcFgfpG3WksdXdiu0YF2zXC2H29re1SfE+P1d3IDhWH7OJ8d46LiObc1XO6YVQihtFz+iUJigsG
c6HneotEpBB5CQRO2BRTbGaKWSTZJlTb8y5cvpPlD0ByfgV/fjmGf/bAjoWsqMopZeskQ0ZFVFSG
50N2J8cylNiA/cAhIgFkWbW/Stg5g48Tgun9nJlY7ns7fE6/n4bPVxox2ZxgW7o30fkepAxeoGY8
h6xhvFC50lIySaCNPeEka4GpTesQ5QlWM6alxSSvRXAZMHA0NPQgZh4zMEVAXccyTf5FCkNG5mr5
/EMJu2VaHkel+YBzgAGnQokbArJsKnHrggsBceuCuK0kIi+LLSDizEdUEnQmBlDvGmKA9HhuPiNQ
aQq3bMtmSgQKFq9ywq8ObQEhg7V8VY50K3QP0DmBjcBgFXMNacpAngNImNJCwVskVmdCReNY1O1M
7av5jHu4YrYX21pAGCd7bZWVCtmLe8aBglghwHLYmW+p0p14c05dvaRUdiZBCO1IaMtDr5n5mq7U
+i8QbJwrX/wiwJuv/1sfDfvf1v/dx1XGf74SfoH7wBv2fw+Ga/n1f6Mhrv/8tv7v7q/H6T2V6eGk
eNt3f+f6mg/74Kp53OYpl8oXK+IIiapWuX21ZA9nv0/knTeZBCzU+/mdAnyUPd5k4Dt6kr3y3QZB
NHasEADaXsCW+aTm6hxK4zjqStlWAVzw7jJmQjCFEX0MgoQeDr6ele4r2uI5ulz4LsprfK+FuudB
+ramkiQMb7RubhNHTAM5gXpBfRe8eNU24LkCKmICHFGv2dx6fS3BffpUDi6/7UG8zG72yBDp3fHR
h4OyTdBxP9Js4aFnVVdsOsZhU8/f1ua+d26hkOUkYUDkvhGdF9Z23smCW13+ogTLPB4S0tO6HdNy
uAdZV8CE90NiEXNUJJh87l0xNzNP0rzBCLjt8bMJgqRNnGaP71EM4wdIUdR9i62OABsUELfFc8sd
d6lNRegO32G4rTHTEts3OHFus4WpXIIOj14fvF2s+IhNXU2yc4ilFis4wgCg3EgUkk0wWp4NWSSz
YpUaztvWDkVBnKUDy+u59pVixsJ48Hb3zf5iWYCTfo0ceAuF7ooBAoEa+mcwrCE/IrlAUu+/2T04
XCytmUMtu5HY+1jqrqgtUaghdxbJGnpzPBdI8He7Jye/Hh3vLYDmuT2wPpv4LJiJ/Yy2ZZxta1Pm
Mp+G7J0MLpZXNOXIM7aXbG+TJXAN1F4Su2ibXaKE2OwSZcG7YnWCSA23k0IZs5WlwXcJDVrIherX
AkXjze4/yauDw31ycvCfi7B/852eGABmPq7rUKPmRO/z1xGEBA6usywNsziEFMMdeolLaU6s35sN
6Rt6KdbdYOm7YnwGoXLel+Fcw9IM2jlR+Y4frZI6/2KxbH9/AjHrF8r29wCoNdux8F2zPUGoku0F
nBvYHqN9v2w/PV2E7y1neFv2Ag6tOAvlFstTtfVf4ZBLR7MZS8M5DUI+mnMiPtVa3oIUJjdyxm2S
EZJOZMLQ/kDtSEhPMPMu+Kv3LmTo6FVilVtqCzfJc1pKYEwJmSzebXoosYxTxAh7Cukh/yuMDNzg
zJWgQoussEBQrNe6Wh296nNETrTbnoJRrtm7e28WnUKKrjSpKT8l6W6UVCLw+ToqtMyYMeNs7F1W
2Odc+CYbv61eLOiQE0SxcOZI6rZyoFGeMyILy2ndJEj/C3TKsYJgecmgrsHspZWYKjjxlMzGaTsv
eYGtroBRBVAMKyJpipDkiiRtxztLwAjMH3pst81VNv7PV4YucAKgafx/rb+WH/8fDTe+jf/fx/W4
fKQ+b9UuA70/UKP0T/mNY8obeypv1C6mitF+vvdFrJ1Nrah0aMHUNJ99mSshlxQJs9niQE3Vox6R
dxXzDpn6FcGfuvAoTBKK5dXUtgGpKy/C6QR55Cyu0wjIhRXOcI1wIM5MO3hHfBaEvsXXb3SqG4/s
Bl9gVwwxpC+5+BuMIsFgnIwZUeMZgJ/vOYQSsYo/Rq8aJd5qt6nZVnj9BxAKkQroOQMUOBGRcrhK
h48fgJf0fDplxJsgVX1ywcZkDIwHi9wIfXxFuBnHpRII0QdbhxGpXDBxLz084HgT6jMSBQoRI3X+
oDxfsBHQlSQVHnGlKAUdlHs+qGAx2SbaJVyaAA2U5ET7n24Hrb1vcFm8V87y7UK4aE4oQ0C8CxfX
MV3FnUDF4FQRbF0Ac7a6dUpTncy1DmD460qrkraTo7ydyc13DlRB+bz2+YcCp0ryMLE2MI5rtZzf
4CxrMxLAxbGpUYzwXxwf/XqyT168Pz09Ko/0W/QOd8M2NMZry/iOT2pvay+4wKmuim/FeFEMAaSH
goWgLpdNL5fTVsFM1jzFd3rAqK/OZm0HDldLKYjJoqmSUyu1HSK6CGkb1GlBn0w0XF2q/sDOG6cI
/NN8hyvm50o/itTr/bf7x7unrYSqRI3Xb3IwdlaiXkun2iBTch1j2fRCK6nKiECZUKn5i53WnL+J
UKletgHeLFJtzn892f3wANw8gaikgZMqB0xxEmOZxXARId0RC49lKHR/LDze/3D08wMw8Zidgytq
MvJiUCDFRZ9XW5Q2Ot4dchIRvXM+3mR0p+xA2dSt+oNS8f7d4dHuHjk8ODnlMvFF5KRi3mLOKP6Q
icjhLFcFsJ+VsRaQX5dbSuLt1FXxX4pYB3ukCxR7+3OlFsU/1XB9PWXhe474e99eFl1Y+fRJ27m+
lh3qQNLHjz2uADX2u80o7aG3rcJGtANB/yZJWhV/9ijuWcHdTD3yBzHhaXNJnPy0RKoWstUjtP/P
dwfH+/UIscu5BflYGp0wtHHiHuLzH8mSy3DuR5RagmLLRZx/SFVckT0obeuP//vfxm7dIMOIBWfU
VnDkgkMlz3yDYCzNfA9J3W9mZCUJZ3QTOVrFykqYeGKJ/+CimjqB4lDTBm4e2bbYHdNga6GVWQR5
8zGjJo5c4xzjctwuPq1UCY2gcrWJ/PzUL2bMoIWrkg7xzdGHaiFVbqzUU4ko0sk6LHQySsVr10De
zF3dNK6AuvWkrvJCt/clDz2U+qe8ysb/xUkVi5sAqB//7/XWR/nff9voDb79/tu9XJXr/0nmvJJ4
N8BoJ+UMqD8NOpFvC+vPn+KdAvxHoUYtdwtYzjQ2pemhfD77j+fOS+gCJ2iOUBvc2C/HBM9XwTX2
t54rFHN7NfN6L7HAn3Fqr9VVpv9z/FmYe5v/6/XXBsPi/N/6N/2/j+tr3P+DodfD7/opwFGnefDK
hSF1/pxZT4SnO/CfgpT1brp8Iqa2XNUbMt0E/famuhXws78rUf/CFl4Ifn5lCy++kKvC/vOV2Ity
AQ32f7A+zO//3Vjvfdv/eS/X12j//xz7P7/GjW833PO26GGYm+1B/VI33GT21kjCFpDN0LZpLmFx
+2yyr/5kCziFXSCJYfgWUpT6f5z+uL/zH4Zro7W8/x+tb3zz//dypTaNWC7ca0WvXfqr4RUrLtPT
QYWf8y5MvOFx5fH+SbR0fNukGLxeKvtB9qO3++Tkp6PT8p+9VCYGoPKD6FKbR4o/qAu++Tf4Fi6V
xgfCT0iAwYUVGjOdW+zKraP4sdIO49RMskZfN3HNZ2TU7MbILeqvBpys6xdTOdCtE+hVbY1kzX9M
lleeb+SoUgqhatLNwmk7qgf4A078fPJt7ejVKy1+66qXb+WPyu5JEpSCoxM8wBZXA/Lj4Yg6fqxi
mrOaip5nh9Zc5/4Pz04DseZTTJU1Imusy1rb2ilHQCzbtW1cLismReRiWf6LCWKHmPjtiyq0OzU/
F/xj1U/NlrlgGX9kXxb9Ml8rc3q8v/vm4O3rBagKcIpR5ytTFNGp2+pJTJK71ZIT3ozlTh9W8l0v
ROnHVdgg/J6bEv0OEQsLlIrgz4lczJirllpDnCd+7B7dbBjEOgF9egi14NOtuy8OizOuN1cLbgzw
/iE0I278DlSjBex67UhT5m4V5Fi1dM8Ksst3eDjUjagtvAKeXT/hUh+vdBEalPcVFByFe0UcD1t9
CB2oPDDj5iqgUqmH0IA4JV6gAvxFHO7ZaYaNueUMc9BYa1QdAiFszbbkes1JEfRuFUeNAtyz3rzz
wSEYodiQEinPEc6IAZ6F/X97V9vVRq6kv8+v6HDuDuRsTMjbzG5yyR4GnAxnAbPgZO/Ml5wGN+CL
cfu0m0xYJ/vbV1WSuqVuvZTabeNk0bl3YuyWWipJpVK9PIW5GqebGDYiRa4J2z6TXOjp4KLKvmQf
E2WrIRqq8u19yl3df/S7R3tGHILw7cWmLBkPPuX56Ec7YsqRNd0pGm0Wu1e6+CpjY+geiBnx0G8R
ZKMYvfqXvK94F+V+qPbq7A4XJMplvHvJvWyO3d7hYfeof9rC1pDJx+5jY8h3t7kvEhzYrrdl96ZQ
qLLYLSE7amxuw7HOuevQVZ5Ppq+fPh3EGbsIsNtychaPRpvjJH/K+P0/2QkBWsjsGjj50+ndOI8d
RMwh4yrr3KezUTy+dizrQ9GidXU/XvKu3RlAqO0NDwXFnE4i6lVwyUj2OBpOo+ntZJJmcBLCcRdH
I0jYOckSTMrIfi9CeZe9s41719CeiO2qfS/9G4z9Ips7akeMe5cWrEXfeNvb688swpsw7tV/dLho
+ImlWUK0Jw3ksgsdx/snO/393lHU3zcgPYZOUf0HpYHCzFlPXmbjrjXzLYc5Icaveq16srzTdHUA
x3MTI5j96K7Q3A3HzibwvRUzrpYSjxIJ5D5M1NLEmIdFcxSKEITJnMKP1lwwUpPhzlRANlHrzw3r
VMGvMSguk9wlIKrFcjKqRSBBLXNiEVJqnoldKKaUMvNNsaXmmjMCEBWUeSKVdQu3o4pV5D3pQhBS
9/C4/4c0jK0ae/ZJa/aZkBI2BCG5dSXcDj9O/uLq4o08u00eO4DRDJIVT6ETpKATuBhcEcdkq3hc
qAzQVsMWPWge8KpkEZvsC2cXKiZRcjPJ70SzllVkCIIKCnPBP2E17fX++2gu26pUjRitq+BO39sz
iw+1Ach3lWFOkSEsqE7TcjEItsZzpIplUdn1xj1gucLcXCrRAuxC8F9Z2S6Eqz3f2npcixww8f0m
Ypcx0tB3q1WiDtnpt2Xc8QY6W7Zx/4pdAm4VY8xsxu4EebfQBewhsIA59JAwYtNgtCg3udjEvCJ2
HiM85Ok1RlBb+I6L5/j5jRKBn+SyC9VlJUsgk7EzGLiRoYQ5D7cxTyuOIbrNRoZZc983nAxk5zT6
c//YFIhf2+01rqL9auUw0c8/4+U2v2JE6acyYxxbgeyHRxYrbMODUYtP/XM42cnOr9j1GKcegpPM
LIN7eHmUOAIrwHcEShey0aXqSRYVKR1DDxc3XMz5KL0ddCSphU6GjdvaXMwJYjmf7LGY4Stst3f8
B49L/0HWll06vP/1AwV1dIznTc7S2GLPqT8m9HmW/dLuWk0nd4XWcHLHGKODFq5RtBQzjH9yVNk9
RIc/bW+lPqppZIHO67gs0+t+ujMYoJJCPZCaL0sjlcCXD9Kid/4nZVfFgkVYDsuLDr9Bba+lY0R2
x782/oZnmOXUhFrwBllnj30WNZ78DdKB5o6KN7dwfOL9JLPpCvgLYnZ1/QzZuzkxii+oB6c2xz7E
mRXYy5T9xfNSAKnFjgINMlJ+aTum3/1Hv70NU7//L2zDOGbYP7tzzWwpk0LUXZ8NcA/j8DbWTVoO
q4lGWwOsoXNIo1KsAqCbYZpNC4Aw00JTYZln+0VTOZSLG93qzJdMVEuer1Jf0WCi7IIbF1DE5H0w
aw4aT51AFFmw9LVR9RWLvn6VZiuED1/JDavgppDmn1sN2l0CJbAKukFD6uG5J19Fzxe5MBTAfIMD
/79XffaNpvlqFF9NdVHY2OxTLGP8nntAsXAREkBztKbF29mEMslC2EoNnWsDtqygVCFS7J30jqM/
ISSBRjOXcOgLfmhIUAcRrdKGJkC6lLpNZEdZs5H8KCtTZMjyRXQ5EgrNJIn0gdkrdZ4ewyAMkgNr
OB/jMEse4WjtLfzL4ZWcrXHUJucjUAiymG3tuo00fptamkXkcfguWWtvcQ35QBApMJXUawNWUNYF
HCyIrUYApC/qq8haXgGTYn5ueFsoCdSYgK0yWpyAAhOy+MkixEAaAPb/zoSrZGuiTBX6jmtpv7IV
OEiy3+5eT9MsfzdMRgP81Mu0BKoUblxuo941AtJZA8/7PZsl0DhA90AjPDhxkm3CDPQKEfKmOds2
UzxnciGfGyztjus0TAnmEt3tHXw4dFynKxT6Mu38SvX2ACjDi1HyxbdtXGeYLIYrE8dK5J/Ni8VU
SpHwIj2/nW6sdwfDHLjkOwF22FmP/pXDH2bJRZKx5hMfc/QwIvogU8Zr2P9EjyhjqRjw5b8afKOf
KOqMjUk1MLtEnEP4vXzNR/mVv/ZwjPU71fd2xA+kaYzzPOuAjDObRZRZjGz6UFl889gQCR2D+CB/
YfhWE+CTPjRN7eBBdgjp+txjnc0s4JtQ9zEghDgP82Zk2NlFG2s4IWx5FPBxj8YPigt1M1IQS52N
VG+TsNbE+RBIp6LrYdidFNGKBuzp3V8q8GdDydCNTx2IDVKqsiAS9qn43PXnCoZDtjxYTYfoI+0Q
vZ8zk7J4idxZOeBwkOzGOkjyeDhi4kL0qPpd45U7pB4qs1n1nV8ZUUbxZJrswhPfvilXLx9/9uTU
EO+SJ5ITPdjN6pUp5MDMZR9LPUCNmL7dnmfp+PLtzeBV9JptLf6X2unDwSvGec8ynxOjbAm0Z5am
+uynZuP/gc6yAkh65c4zIjEwyvOk9/6ke3oa/bZz4r2/+liDunDLOwTXVTH52eOuKyG+s/Qyg4Qn
TZlHgMQv39U5i7NI/aMD2dYmEERxng8/E0TWLAVFk2yCteCvEmfDuPMZfKHHQDaxvWQTPnlSb+Fm
ON5e2wqqEX/ZXnu2Raij+xrXuvkvbyL29g7/+fmryRdPHluCagJ3qXht2XYEjdO8h9/We0mQNvy9
ay7D48+aaxXXGdWD3LQac246r4u8evrHmF1wrn2nKrgooRhYjyBhy4LeKbyf7Oi8YtdRYuACT++y
53RzqFUiGfPVUrkIqHZEk4+rqSjoZqjj3oTQLfbvHs8stvH4TSR+mObp5DhLJ/ElegrCL38Nx4P0
r00wH28oGRhgdp88e/wkWv80TUYXJJ95UmdpemNZ6I5qtD1OzZBT9NRxfSFmZ4MiFxGRoWBX/ZuA
lEwNnyy853zp7/DpgM0lNgl4X93LBqFK6rIQPdrsVVTvtspeoZy+y94j5Hmh544KW3U2x39jhfCF
t8cdwiPu6f9dLEFLlAJFdyPLklcRT42wCA7LVkiIkkiEVohXkJZU2GoVDi5oHlrUikW3DAwoXdJy
1TP6hK5R7G7I4hT1NWcOqyvPyq11od+8/7WuJTpqb6m3blFoZoBFL36jAdbs4GL2FENtzOYoGV/m
V235CY2G42vG4W941s3ggEfX5ctmKnaGN0qUEilCwi5ybUXH3BpTrRU51iLT1+4sawTuJwh4Fp9f
w+VuPGAyySjNXkd5Fo+n3Dj4JjpDU/nraOz0C4ISIMDRBDen2DansUTGJ/icHtoxS1DzYi4L/9eE
/4w42UvL//Ps2S8vXzzk/7mnwhl9771wFzUxd/S5AgxPSh7WlzIP60uZh/XlvHlYJXdS2Y/9HKGl
X8WTJtDd1JNz3PAGX16LWhvUPBe4Q2lpiRtluqi1Qoc00bJjkGooGTRIz1fhWfznERRTHo5qUTbD
/tHxhzrMuLFSE6iaojJiLJFlYiUJSKgcbcluQW5GyyrSknIMiilvRuC20Zqjr1RZyqwmQdWUDChB
9eruV8Bbaf5TamkMMSOLISFLUH272E1uhoC6A4XgKRfymAaCu8Ib3Y9CWy1t7fVKypsfbruHUxZK
JT3PnLu+WTvt7vrjRn34Hje+DcqJ0ITrp7nEQ4oAWtQvRRNCTEL1jSpKT3ybX3XOclv2La2JcM1p
wDkyt85UpmsK1JZK4blNrabuac6liSDNI9Lt+1Uf4leLu4XB4n/f670nBPK7dHuu3eBX7zF2ezG8
3LxM08tRssPqAV75Odrog7V8hI0lNtR7fJ17sdJ3UpMdVO4cPnTX1gnQxfGtwpuk7RXcIxwunlOl
XW0d/oRZpj7+fv/LLP18tbQ1xga8GguMDbrV1XU+zM5HSScNXl+MIv8/VMEm/e9VetNm+neP/vf5
i19fvKzqf19tbT3of5dRfvqJB0mcdk+i33sCO9qmBXYogf1JAeENRNjKyj4pqu8fvevRUBY9QsXf
J29nMxjNJopqYEIzIZMXT40xLMDykEodYTDXo2p4NgL8r3RLWXuLDwquRMJfnLz9eXw2nbypP1zQ
57S/Q02uYERuxBGAr6kpJoF1gEe7TCNwFi6f3eS+AlNBIFNFjsxdqYZmVUelfprHowgc8bFm3Vlf
aSuHZwuffTc1HXg3tphv0jINwzXRz1Ry/LdyWIJ1ZBJfJlY7QDUS3AA7YwkHbww+093b70c7u7u9
D0dWlCg7etCji/g6+aRwmXujLQTT7pyfp7fjnExeDZIJIksh1wq00B55D3rvex8CCHvPVGTMNb2l
E3A6vBx3UkjSgiQ8wNrtEa/f+8/ukRXsz74qhaFpe1v43k9d6CxLoavoUT+9TsZTMnnZReI6kcTl
ddsjLmegc1E3xy6tCnHFWTcPc22RvHvdg26/G+0cHIRTevH0rMFq1XwTQ6mZZ/H0SmJk8bGLcbdP
09DTahXoGXo26aBj2sDnJqj6sRH2mGDMPifDUG5RahgtDijWaTY7opBMANodiKjft2Hay8J5dXTO
bhRnmE13gOjipXaIpz0EvDMAIoccIaxHQ/bj388yj6Wlf5XcRVfx5wSahBy/k+R8eDHETDnY6v8+
3QQdQXaOomK0wXuzvfYFylpkTpmFozLK9SaySSeirUizCN4MOr9E4jdpGqyYCp/LB8XfL0IsKkoP
0IpID2zDx1UHAMW8J1Dniq2tWep065tIOkX14hGpRHC3UI1AjoESbUDYguRdXF34G1vn02TNzcoG
PK4t2Eoq2Bzi5Ce41jYESSnuTkWPnRCMk9HtdM2PC6A1GOAVLjODIIsKcj+nB0JQLJ6LtwLh1yTu
WdM3SCdrJBIyG+Ryi/DDe+XjBNV7SAJw+YQFUjhrO+RHHNYm/peygGczpYIDiQFf7/T7pkNVFO4i
xRqur2svwKHsON+4g508+orJR1+v37DL9O3NejuwGoWuscQ1IfaLM5FWe2GKVdCq8HClj4xjh7Ft
yXCdQUIastBnNkjOLclLLRBGiOs0IeU6vIvC1vzsbGGmaK4sgURJvZOuScDEp6hCJoSxnN9m09So
SyYGsVSfdbk8KybXJBfXfMyYRWR8bhZp6jV34qZLT1AOQIF4g1m3zdoE7YWrEdPEt+G7/YN+9yTw
xiG1P7AacMBtRTPNcd0IOAhDZ9hyhXRqSrwnJjdhCJ787Rv/k8JDMeTTofowVg3korqqoj0+Wigz
dDYK5Izi0Wh1WalL0dds7yx2y6hypci8NZQ5uNqXLCtxLxzwiyqWqFan/b3oKQ+29K5oLTqwzG3H
h4gRgrOZjN0dDiJPbCA26VURqF015rmrFglRg2Y72RurXGhKSNegg5iMr0vrYAI58RKte/yrBr0r
DxU/O8oKQ6vI/IeniBe1TcG+1ir6WRO/XL32szDCRUZ9NfUqPpuptTykxI54l+uc6N6uPfxL6B6G
xgzxwmLMEmGa/ZtD4NqMozi9VjCcbKnptLcYI4J5E0+KwGC2kjUQQ8rWx9bFGRkeAvxmrRK8S4jl
rfaasIhait8tmvMfpOoLFZBX3zUz8qEJulgJTQZoKkHjz66VH+yJLgSyRUpg8lBb1E2WxMCICj8N
B+I7EeTK6/F8Ip31crwA4a68FBdSuuNWvLy7UnkTvrVYfi0zQfipuecoxf/P5P/JbUfT1lxA3f6f
W89fvHhV8f/89fnWiwf/z2WUnzwSkbCvvZLR/K80Y6owM3Zu4i8cy9PgHVrb0tIyZGY2bjVI1dpa
wHNLGYx3CKQwsYoJGjs25H8jsJBSLFTtVPgWhHPeK/Gy69+6mE+haJnN6hUdsNdudUvR2NiOaU0M
bbNjWYcN1IZkLVq5ETjWlgtRc7OUmOSX1FCjCpSrPQqkFM3FECZxfuUUbCum1AK41G1MrQCOUi6M
ehxELV80QVIJsXjq2Jku4cYdO2G4saxq5MSPUUznP7qmLw3/58XLZ8+3avg/z399OP+XUUT8x87e
4f6RPwAkZVfh4TgeoY825uhVv5DBDzURgBQgcto9+WiK8WjshOePATlmiz/6mGTTIePIoA38zD9v
in9dcSHy0cv0o/aw6Wkzs5N6PdHvdTVMBPIQbchXDKcn7F4cT5PoP6J1cRSss/6u83s0ZL7L+AMu
9uuwtYR05XDIxCtrP9j857ZONInL4BEtK+SaSXEdPoWQFLJrJrjrdc6vGPMV7plY3UC9ZXlmrwYR
Qz2GUdvKIz0X4YAN8VXfHw0ZUw7wYIenJf3gc3vUE66LGKT2vdCQG6yAEEEUFAQULoBQfW4yzu1g
XY8LlKYLXaWHsXSo0DMFATbFd/B4X1crBrtEGPrWxAsbm/F4YkM5jL8gMLQrMlHE8N/EX96VuYQ8
emHPq6ldgxVH6xo8ubSuiTQXUb9/gB27TPLf1b6x70/zbDi+lB0UWiL2/dJIR+4bI968/Vo1EJYf
bJPi+YWTKUKU4e9lrCM1RLoSHb34l++M0/HdTXo7NXQjlr99WF5/yrBvLeJ78S+uhI4bTLPVsHGv
n0e780PtYDFr/XZ6ujQvMRSXAw2KsEe/o4CuIiuoJWg9vEctM8Hfk9EoZatLV9Jwc8Bm9Ed6G8VZ
ArZbcO4Y3UXDmwmbgXQc55BXfDYrBibqRBvqd8PBt2+PN/1L0f2Ewfq03DCwai/CQsGwNt5wdo52
uwfR/uExW/i9I7jtBIRoOToREKaFrTQJ1UL1TVikFpTyrlSuHDsahbXHzlAtNXA1rNmggK14fJ6Q
HHG1V5DDtfjTTv+cgMcWk3B8fuFszkgw1CmD+xzXQ5D5hj/YoVpD6qPpXowqVJDXH1WWDVFxkqWf
h4MkY/ySXnkhuELGFxHXpUmfP0/AmCw6xBKZPqJawpbUiORY2nyUVH9QWdj1kAdLT6V8Bw5LrLeH
pT4AwYsehwwYWsUtYmhVXuWbtarce0V77BvZ1CIp2yz8eL88bGhm86YxyOqphtRAdsUEVhDSB2Jj
DgfR9vZ2xRA2tN2hjcNzHoDp9SIjlRVaLiZQGZ/W5w+gkTwTNxxfpE1nDaCbUGvLp6yteVDRnRYz
F0CXVZqEJmJhzZW3/YloJBGGObNg13+cwH38ye/yqz1OvK07I2NNjfkiZE11aE7Bms3LFyxrG2f4
Va1p8Kwsiuuw0eZmfP/qXiVWNahwNVRGK6YgojwDhW3vPDq7Y0KiBn2TxYNhqmLfwHOfxKxsThkX
Pc8ZsaPP8egWEjahwAZyNH+Sb94rOGVqVv+LeDRNnuCWeBLJkDNuVAVfHWgqUF0xT89B4p6v5yCc
E/Zri3OGkVqhk/YJaxmmLpmeSwLgI+EU2GNNJOPBcHwZqmeav/vx3L3fIXeeOIkGSGVfwcsfj1mF
T9++hYfo4+AocfoNRkKNSYUi4lJhLPxj48HwmWptSC0bT/An2wGnPdQ4VKllYSo0fL7ZIFwDmius
Xmu4UYi91kL74fZa82QtTXU4pCh3tbQbkj/nIEJC9dXSYth+rU+0EH6tWi2cH3l5CDEMkf0B54Es
4lygxPBzlqm86rG6gsWxEraGQ20mzUAQtCbmAERQizyEGhHuifpijYryQFsYGYm3P3zUHdw3B28d
LAP6QHvjQmEQtDetOiRCpbvtAiRoTQdpGI0dUgEUaBgJ4VZY+nZoaec01fWEQCdo9ZYDo6C9cmGQ
CmppHV5BG8IPZZ5vXX/rg2+wNbd4DS4B2sE11nvV4XrgH7QerO6KWyzmxEN5KA/loTyUh/JQHspD
ub/yf0K9oGsAaAEA
