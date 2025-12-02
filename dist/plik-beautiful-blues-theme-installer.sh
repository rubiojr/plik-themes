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
H4sIAAAAAAAAA+w96VocR5L6radIt2cMjKk+6UZCgAcBkhmDkAHJs7vffv6yq7K7S9TRUweHsfZZ
9ln2yTYij7ovUAOyh/psUUdmZGTckVfPLfNcC2bMZp1n93V14VofDvFvb33YTf5V17PesNcbjPrd
9fXes25v0B30n5HhvWGUuEI/oB4hz7xwbLqfvNJydd//oNc85r/pGOyqPQtsa8FtIINHa2sl/O91
e8P1DP+H3cHgGekuGI/C69+c/5vfGK4eXM8ZQcZvP9/EP8SZanQ+32qhdLS2nxO4NmeMGuKWP36j
aeRo/2yHaFrirc0CSvQZ9XwWbLXCYKK9aJFOtoBDbbbVujDZ5dz1ghbRXSdgDlS4NI1gtmWwC1Nn
Gn9YJaZjBia1NF+nFtvqlYIzmK975jwwXScBMWA2tEG9azIxLUbCueVSg/jMwybysKInvARcGgYz
12ulvkTgj2gwM1lIXrvGJ/PcpM4q2YXeW8zXdpzANR1GZJEYALQZNxqYAaAF9B6D+gG6+Nja3uzw
m2RBpPfu6Wma3JbpnJOZxyZbLd33OxfMMVyvDbct4jFrq+UH14DKjDEgMjIZ6XEVdHiBTjkc4P2X
A9FBs1y7OZx0V9/sfDzYPX5X0F0BC1gS6GFATB3ZLVqd0At8bMM/EWabHSG34mHsGtcJeIZ5QUxD
SGJrO8VhjsSP+zt7+ycpHCJVYB5yDQXBcy2LeSALzAl3A8/KQIpa0i3q+0AbqEJBMDxtYoWmUVA6
W8Nzs9jlMH1/ePATOTx+e5xDthwNUClbGxBkgqaDNDOvohXR7972JpXE/rbza2v7PdiHzQ4FeYVP
5c12oN2aDpwdvwdz8u7DbfF/KfD3zOksIDPTMJijXfl1HaGVn/EC3poTofy/jsMgcB3y3XfE9N8w
GoQe23fo2GLG8hIWANqZOkXDs7SCpb4Jwb60aptQdLTcqenUF9/eNFXfJ5RMqGa5+jmaCnOb7KSw
AI5UQlsUcZpR436IcXODcNu8+OfPX9bj75yxP3/14ERRf9vUsJv0WZGoYfGcvFx6zNFnSmIQiOj4
44mLbplAGH9ppXnnZZU7dP+cXY9d6hmaK0mw69o2dQwCXoXVghPtPh6ppmYwC8fNKTULgrm/0emI
em3dtTue6wbadNrBoK4TeIx1bOoHTZQzR0sBVdLx1A09nUFMZLC70+dWPmKZ2O4Yw7mVWndRiU6h
KxGuUPkS31Z3tqHurGk5yRYlARAlTMxpO207/p2cSykBvm5/UiHHJZ8KXouglXmJoJi/RiXYeff2
w+HOyT9OyceD/V/ysamKaakzDS3qaTy2RaLiTWkMmkFCPmZC8uPjs0w0vDkBmwLKokSHP7UaBsYc
1Qy3x8CFXUROx7Qwg2xNqLo5337jeoTD4BkaACE3NwWgkcHzLMkzBBB9ydJAAAs9IY0pUojsk/ie
vtX6FKU/n/xUsvOJXlBREGku7rJtTDzIOy9d73wVzJwRQs5EhJsaQx5rwlNVszIFvEOzkPRZSs2q
WsDksBF4QUeRcoFE8+GFxx7ueLoyV2L8D5P2e2njDuO/o/7T+O+DXBn+y5GfxbZRPf7b7/f6o+z4
b6+3/jT++xBX52/kDThFn/yt8/z53ydwq00oRPM33HzLZ9u0rjdI64A7XpEogzfYIKFnLbfa7Q4W
8zv8s3bCeNzRvnQnk35rBUB4Ng2WW/L5VQz3kuGgzQZZ63YTb/ko4QZxsJr16vnnxWB1xAwztG+B
1PDLkDqeM4ecUscvR8yFIj6U0DxBMWh6jF/azA0USlgtcsTNq//wrckm5lVrJRXiqE4ze8wgj4FE
GECgF2+trN62kRJC3glOBswdoARBEkjgheyO3fIvpt/ix1/xq/xYQkUoWig4SkYqZAd07q3ljqnF
lY5PuAgZmkkYvW73rwKCe8G8ieVeaiBUkAq5vD6GVLKGTT1IWDaIFNY5NQzTmUbPeYC26Wjpt5XS
u0p+ZNYFw/xrlex4JrVWcfLEnCQ7aP4G/esN51dVyo2jLHHL7ZF4C6m3622Qb8cD3WCy5Jjq51PP
DR1DU5+7vd5kbfyKAOXGDOhgTkKLjK0QguExhWgf6Ig1kY/nJnSEo2VDBD/j1KAOziCZUNJQDPiI
2RCS/1ueF6XpLyhdTK40hhsk8IBOc+qBKinYEBJ7lPjAbouIuSxuXv9ugxGiBN9iPL9s0ysxx7VB
1kcv5lcrEguAwHESvFV9S+IZc16z2AStlaJ94osnDZn69FliV48XVE7jlUX35Xr3i9DtVeDbyyFs
c9vdEGOJWhZjiCceEmUwG1PWEOM0apVIDCqQGOSQ+FHMUnEbI24FWNVuJM7SamiBO98g/TUFR70e
uwFkslBhlNJwaS0idKQjjm0uTiFbTPOv/YDZ8evXOIt3RPVT/h6Dj/hb65RNXUY+HCTAiPpaaCZe
oe1OmKFyiyE+ux70Pu7H/Ir4rmUaUGoweDnSud5KEs16KcsqaNLNWbtBv9DajUqsXb/c2lkswAAF
TIguLHe7O2K2+MbHO7iBQa8DAcR8zjwdzFjisz+jhnuJ/sVhyY7QjRk6j9X4+cL0zYAZiTfIicQj
1QPzQsUzRbjyBg2mu2L8I9FoWwCR83ApCkr57HeRYomipuNEIjl3ATUO0WMWRSxepd1b7Px4wMoH
nVCw5fhTNZScwM8i56S4WNTbtE/cdUPQaeAV+MS7yR8XpWLha+MQtBjYYoYKKC2XBorEJcTgw6Pa
OHBkHcP05xYFdE2HS+AYh3EzocFQ8gEIuSuGuvmgJ/HcSxze8k0flzZY10C2YEbAheLAGyaI3JAJ
+7RN2lD8v+TgnRiS/m/F9oTL1KmlLwPdL2ZEIz0UgRXuxKXIfU8k/8BSeO6VMsRRLyYWk/wB7z11
NBBf2weoHG3x4RPkb+bkWpMrMuKPoodnOEuAgtIO8O6mhF0pJ56Q3bzpk7z0KPgkQCV6rwK1DYJq
NrZYRXzDQSSUB/A85CyATrthQIJLRs85tds2ReOPH7V4GPRro3Mxlpzi7Tl1mMULNCf+2L3KmLVC
sgmWgijyNjTsKwh482ayvBGcwMFqITE23t2klafXTdl9GfpGziBj9teqGsLpR6Yyb5ygE0+1inwJ
dNAuPQrGZOyBoGj4Iq/jyf9Vk3senfL4Y89z5yL6NeBO+w1Imu6pNFYvSmOB6Av3CVxs0gKTpE9c
GHkgbXS33R/6hIE300Doq7XrDtxMikzS6HaH45cjIT+874h/pu9RJyOXBRZWm8QGRDqUfuzTDKCs
hjZAlnDRnQfAv16ZSEtXhkAtMLlCCsCoahKLDE7ZKFS9T4WgiEkCzdvod9KaDLqZVjYIcDAh+xk2
dXPMjSK1LOOA670E1+OQLopyMiXiTol4ppl6qzoa9vyW1IjqQhKsm1YJPxTdu0m6a7hisKEGc91V
Kgx5QQYKhEcXFCU2FY15MoEV5fyABqGfidcmk6E+1Kt0sDBqRB+Eq+v80LZxtSQXR4wPNfUmawkj
USzpTmNjX6zyTT3nzye7riF9/L88XISgpbKdMvtUzgS0zWKViTTN/EGLsskovI2yy+GwGxvZM/ec
OcJ7B3gLoT2juqpV6DZSkWY2uFSEeKnTAZ1Eppx65yIsAydvQVogkKUZaRitvVwf9yLf5hrU4qGK
ZxoQz4G+kdfReMprPp4iYAoHiMU15CFaylLNS8W6keHrtl8MZXTAwcjAoQJKv7c+GPCwxQ/HuCoW
hNyCcJi7d7DfhAPyCYg9uDAMlGQcU2TmZWydtb1drgg88CfedEyXu6tE/tceDldK/bXshJCsVfWY
yj4ay3oyqClvSiwMLs7F4lKJocCCQlEOSDcmrp4zFUlwnMir8i/keBMaWuXMKtPiMltcFKGVYlHT
Ke6M556ZNEoliV/WBn9JnIsfpxh0ZWMi4Rz7Zc7x5cuX6S+F4UhDMpemqblpi4JhhX7ZsEIcUSdI
q0Qn9S4pRXeLsE1njm4fUYCCdPW5zyym317SFHnXGhK32J0UBGUcwY0NkBudzVyLq7vCNvU6a2nH
6/0XUXC/g/IlthzgqIrrELGI2AdRJDSRZ5OZ65m/YdJkEew5D8uFexcVcxlBLMQ5WcVPGnOMJtGN
gs75K1ouDlwaKA3Xi24cSKr4eBQpRQWqkWtinqJSB5fxJ9JgIYRWNgYTOUo2WM2E79UqmZvAUFrA
w7VaiuRGlmqGI17jZIVcTs7nhTi3oT2pZ9Luyic/1HXm++obdaaR1N2LZRvlLNsIw/61ppZN8f3O
hik/ahqlynNczDWHgEDSDUMXMZOR0S9JUFy4mYlY1xrkMLnwTCBwyqaYnTNDzObJNqHannvp8B1F
vwOS82v48/MJ/LMHRi1geVVOKFs7HrXLo6KSQw8SQzmepMQG7AeEaNJWLKv2Vwm7YPBxQnBkYA5R
E5T7zgpe0e+mwauVWkw2JtiW5k40vhcshReoGU8/KxgvVK6wlMwtaG1POMkaYGrRKkR5XlaPaWEx
yWsRfPoMvA4NXAisxwxMEVDXNg2Df5HCkJK5Sj5/X8BumdFH7iobjvYxHFUocUNAlg0lbh1wISBu
HRC3lVjkZbEFx6MJ0KmgQL378qCA5zPcui0bCTHIWb3Sedfqzkz4FXdGwEz1Rb4q7kpFJxKgoRMH
6LbAemCQizmKNHIg6T7kW0lx4a0Ssz2hAgEs6rSn1vV8xn1fPlmMrDAgjdPxlkpqhVRGveNAQeAQ
YDHs1LdE6Xa0faqqXlwqPc0jxHkk9OixVzU9XU2vxPo/kG9cJrH4RaC3X/+5Nhr2ntZ/PsRVxH++
E2KB5wDU7P/vDwdrGf6Phrj+92n95/1fz5N7apODXNG2/972zQ0fjMJdE7jNV26VyFfEcRtVrXT7
csEe3l6PyDt3MvFZoPWyO0X4xEC0ycSztThr5rtN/HBsmwEAtFyfLfOZyNU5lMZB3pWirSK44cFh
zIAgDjOJCAQJXBwZPi/cV7bJxwbkxgdRvsX32qh7nhxstVRyhpFIq5PZxBPRQE6eX1LPgRihbBv4
XAEVEQdOAFRsbr65keA+fy4Gl932Il6mN/ukiPT+5PjjQdEm+KgfSbbwkLesKxYdMwvJvdWae+6F
iUKWkYQ+kfuGNF64tf1eFtzs8BcFWGbxkJBeVO2Yl2NOyLocJrwfEouIoyKx5csuFHNT0zr1G8yA
2y4/m8KP2yTUJ9E9imH0AKmRum+w1RVggwLisQjcckddalIRusN3mG61mGGK7TucOHfZwlYsQYfH
bw/eLVZ8xKa+OtnhayoWKzjCAKDcSBTiTVCtLBvSSKbFKjGMuNU6FAVxUhEsr+tY14oZC+PBu52j
/cWyAOcoaznwDgrdFwMEAhX0T2FYQX5EcoGk3j/aOThcLK2ZTU2rltj7WOq+qC1RqCB3GskKenM8
F0jw9zunp78cn+wtgOaZPdAem3jMn4n9rJapn2+1psxhHg3YexlcLK+0lCNP2V6ytUWWwDVQa0ns
oq53iRJivUuUBe+L1TEiFdyOC6XMVpoG38Q0aCAXql8LFI2jnX+SNweH++T04D8XYf/m210x8Mw8
XIqiRuuJ1uOvQwgJbFxiWxhmcQgJhtv0Clf/nJq/1RvSI3ollgph6ftifAqhYt4X4VzB0hTaGVH5
hh+tkzj/ZLFs/3AKMetXyvYPAKgx27HwfbM9RqiU7Tmca9geof2wbD87W4TvLWZ4U/YCDo04C+UW
y1N19IPCIZOOpjOWmnM6hHzU50R8ire4BSlMTmiPmyQjJJnIBIH1kVqhkB5/5l7yVx8cyNDRq0Qq
t9QUbpznNJTAiBIyWbzf9FBiGaWIIfYU0kP+VxgZuMEZM0GFBllhjqBYr3G1KnpV54icaHc9BaVY
s3f2jhadQoqu1KkpPyXrfpRUIvDlOiq0TJ8x/XzsXpXY50z4Jhu/q14s6JAbRDF35kzitnSgUZ4z
IwvL6eQ4SP8LdMo2fX95SaeOzqyllYgqOK0Vz/e1tnd5gc2OgFEGUAwrImnykOTSqNa2ex6DEZg/
9thuk6to/J8vW13gBEDd+P+gN8iO/4+GT+c/PMj1vHikPmvVrnyt11ej9C/4jW3IG2sqb9QGtpLR
fr5dRyzmTazzxK1BRQdDVZ59mikhlzIJs9ngQFXVoy6RdyXzDqn6JcGfuvAoVBKItd/UsgCpazfE
6QR55DCuD/H5njpcueyLM/MO3hOP+YFn8nUj7fLGQ6vGF1glQwzJS65MB6NIMBgnY0bUeAbg57k2
oURsOojQK0eJt9qpa7YRXv8BhEKkfHrBAAVORKQcrg7i4wfgJV2PThlxJ0hVj1yyMRkD48Ei10If
XxNuxnEhBkL0wNZhRCqXYzxIDw843oR6jIS+QkRPnD8pz5esBXQtSYVHnClKQQflFhUqWEy2SOsK
rpYADZTkRPufThutvadzWXxQzvIdTrhYTyiDT9xLB9dPXUed4JtNkSqCrQtgzmanSmnKk7nGAQx/
XWpVknZylLUzmfnOvioonwdffih0oiQPEysD46hWw/kNzrImIwFcHOsaxQj/9cnxL6f75PWHs7Pj
4ki/Qe9wI3RNY7y2jO/4pPZW6zUXONVV8S0fL4ohgORQsBDU5aLp5WLaKpjxiqroTvMZ9dTZvM3A
4VosBTFeklVwamlrm4guQtoGdRrQJxUNl5eqPrD11ikC/zTf5or5pdKPIvV2/93+yc5ZI6EqUOO1
2xyMnpaot9Kp1siUXD9ZNL3QSKpSIlAkVGr+Yrsx528jVKqXTYDXi1ST839Pdz4+AjdPISqp4aTK
AROcxFhmMVxESPfEwhMZCj0cC0/2Px7/9AhMPGEX4IrqjLwYFEhw0ePVFqWNtnuPnERE752Ptxnd
KTpQOHGr/qBUfHh/eLyzRw4PTs+4THwVOamYt5gzij9kI3I401EB7BdlrDnk1+RWlmj3d1n8lyDW
wR7pAMXe/VSqRdFPddzcTFnwgSP+wbOWRRdWPn9ubd/cyA61Ienjx16XgBp7nXqU9tDblmEj2oGg
f4PErYo/exT3yuAuqi75nRjwtLEkDv1aImUL2aoR2v/n+4OT/WqE2NXchHwsiU4QWDhxD/H5D2TJ
YTj3I0otQbHlPM7fJyquyB4UtvX7//1vbbdukWFEgjNqKjhywaGSZ74xMZJmvnel6jdT0pKEM7qx
HK1iZSVMPLHEf3BRTZVAcahJAzcPLUvsyqmxtdDKLIS8+YRRA0eucY5xOWoXn1bKhEZQudxEfnnq
FzGm38BVSYd4dPyxXEiVGyv0VCKKtNMOC52MUvHKNZC3c1e3jSugbjWpy7zQ3X3JYw+l/iGvovF/
cYzG4iYAqsf/u921Ufb3/9a7/aff/3uQq3T9P0kdphLtBhhtJ5wB9aZ+O/QsYf35U7RTgP8o2Kjh
bgHTnkamNDmUz2f/8XcHJHSBEzRHqAVu7OcTgoe/4Br7O88Virm9inm9XSzwR5zaa3QV6f8cfxbo
web/ur1Bf5if/1t70v+HuP6M+38w9Hr8XT85OOoUEV45N6TOn1PrifBUCf5ToLLebZdPRNSWq3oD
phmg3+5UM31+9nsp6l/ZwgvBzz/Zwouv5Cqx/3wl9qJcQI39768Ns/t/19e6T/s/H+T6M9r/P8b+
zz/jxrdb7nlb9DDM7fagfq0bblJ7ayRhc8imaFs3l7C4fTbpV3+wBZzCLpDYMDyFFIX+H6c/Hu78
h+FgNMj6/9Ha+pP/f5ArsWnEdOC+lffahb8aX7LiMjkdlPs599zEG56wHu2fREvHt02KweulbAyA
kI/f7ZPTH4/Pin/2VJkYgMoPwEtsHsn/oDL45l/hW7BUGB8IPyEB+pdmoM80brFLt47ix1I7jFMz
8Rp9zcA1n6FesRsjs6i/HHC8rl9M5UC3TqFXlTXiNf8RWd64np6hSiGEskk3E6ftqObjD3jxI9W3
Wsdv3rSit456+U7+qPCeJEEhODoJxI9OEH4sHVHHnpVMc5ZT0XWtwJxr3P/hmW0g1nyKqbRGaI41
WWurdcYREMt2LQuXy4pJEblYFvGTO8TEz56Uod2u+LnoH8p+arjIBcv4I/0y75f5Wpmzk/2do4N3
bxegKsApRu0/maKITt1VTyKS3K+WnPJmTGf6uJLvuAFKP67CBuF3nYTot4lYWKBUBH/G5HLGHLXU
GuI8/ovdeGq3F/iRTkCfHkMt+HTrzuvD/Izr7dWCGwO8fwzNiBq/B9VoALtaO5KUuV8FOVEtPbCC
7PAdHjZ1QmoJr4AH60+41EcrXYQGZX0FBUfhXBPbxVYfQwdKD8y4vQqoVOoxNCBKiReoAH8RZ3y2
62FjbjnDHDTSGlWHQAhbsS25WnMSBL1fxVGjAA+sN+89cAh6IDakhMpzBDPy/+1dbVcbuZL+Pr+i
w7k7kLOBkLeZ3eSSPQw4Gc4CZsHJ3pkvOY3dgC/G7dNuMmGd7G9fVUnqlrr1Umq3jZNF596JsVtq
qSSVSvXyVJ+dLAmm6ZxuYdiIFLkmbPtMcqGng4sq+5J9TJSthliryrf3KXd1/tHrHO8bcQjCtxeb
smQ8+JTnox/tiClH1nSnaLRZ7F7p4KuMjaF7ICZDRL9FkI1i9Opf8r7iXZT7odqr8ztckCiX8e4l
97I59rpHR53j3lkLW0PmS7uPjSHf3ea+SHBge96W3ZtCocpit4TsqLG5Dcc6565DV3k+mb5++nQQ
Z+wiwG7LyXk8Gm2Nk/wp4/f/ZCcEaCGza+DkT6d34zx2EDGHZLusc5/OR/H42rGsj0SL1tX9eMm7
dncAobY3PBQUE06JqFfBJSPZ42g4jaa3k0mawUkIx10cjSBX6yRLMCEn+70I5V32zjbuXUN7Irar
9r30bzD2i2zuqB0x7l1asBZ94+3srD+zCG/CuFf/0eGi4SeWZgnRnjSQyy50nByc7vYOusdR78CA
9Bg6RfUflAYKM2c9s5qNu9bMtxzmhBi/6rXqyfJO09UBHM9NjFD5o7tCczccO5vA91bMuFoGP0ok
kPswUUsTYx4WzVEoQhAmc8ZBWnPBSE2GO1MB2UStPzesUwW/xqC4THKXgKgWy8moFoEEtcyJRUip
eSZ2oZhSysw3xZaaa84IQFRQ5olU1i3cjipWkfe0A0FInaOT3h/SMLZq7NknrdlnQkrYEITk1pVw
O/w4+Yurizfy7DZ57ABGM0hWPHVPkIJO4GJwRRyTreJxoTJAWw1b9KB5wKuSRWyyL5w9qJhEyc0k
vxPNWlaRIQgqKMwF/4TVtN/97+O5bKtSNWK0roI7fXffLD7UBiDfVYY5RYawoDpNy8Ug2BpP4CqW
RWXXG/eA5Qpzc6lEC7ALwX9lZbsQrvZ8e/txLXLAxPebiF3GSEPfrVaJOmSn37ZxxxvobNnGvSt2
CbhVjDGzGbsT5J1CF7CPwALm0EPCiE2D0aLc5GIT84rYeYzwkFbYGEFt4TsunuPnN0oEfpLLLlSX
lSyBTMbOYOBGhhLmPNzGPK04hug2GxlmzX3fcDKQ3bPoz4MTUyB+bbfXuIr2q5XDRD//jJfb/IoR
pZfKTHVsBbIfHlmssA0PRi0+9c/hZDfrX7HrMU49BCeZWQb38PIocQRWgO8IlC5ko0vVkywqUkmG
Hi5uuJj+KL0dbEpSC50MG7e1uZgTxHI+2WMxw1fYXvfkDx6X/oOsLbt0eP/rBwrq6BjPm5ynscWe
U39M6PMs+6XdtZpO7gqt4eSOMUYHLVyjaClmGP/kqLL7iA5/1t5KfVTTyAKd13FZpte9dHcwQCWF
eiA1X5ZGKoEvH6Rr3/yflF0VCxZhOSwvNvkNamctHSOyO/618Tc8wyynJtSCN8g6++yzqPHkb5CG
NHdUvLmF4xPvJ5lNV8BfELOr62fIKc6JUXxBPTi1OfYhzqzAXqbsL56XAkgtdhRokJHyS9sxvc4/
eu1tmPr9f2EbxjHD/tmda2ZLmRSi7npsgPsYh7exbtJyWE002hpgDfUhjUqxCoBuhmk2LQDCTAtN
hWWe7RdN5VAubnSrM18yQS55vkp9RYOJsgtuXEARk/fBrDloPHUCUWTB0tdG1Vcs+vpVmq0QPnwl
N6yCm0Kaf241aHcJlMAq6AYN6Y7nnnwVPV/kwlAA8w0O/P9e9dk3muarUXw11UVhY7NPsYzxe+4B
xcJFSADN0ZoWb2cTyiQLYSs1dK4N2LKCUoVIsX/aPYn+hJAEGs1cwqEv+KEhQR1EtEobmgDpUuo2
kR1lzUbyo6xMkSHLF9HlSCg0kyTSB2av1Hl6DIMwSA6s4XyMwyx5hKO1t/Avh1dytsZRm5yPQCHI
Yra16zbS+G1qaRaRx+G7ZK29xTXkA0GkwFRSrw1YQVkXcLAgthoBkL6oryJreQVMivm54W2hJFBj
ArbKaHECCkzI4ieLEANpANj/NydcJVsTZarQd1xL+5WtwEGS/Xb3eppm+bthMhrgp26mJVClcONy
G3WvEZDOGnje69osgcYBugca4cGJk2wTZqBXiJA3zdm2meI5kwv53GBpd1ynYUowl+he9/DDkeM6
XaHQl+nmr1RvD4AyvBglX3zbxnWGyWK4MnGsRP7ZvFhMpRQJL9L+7XRjvTMY5sAl3wmww8316F85
/GGWXCQZaz7xMUcPI6IPMmW8hv1P9IgylooBX/6rwTf6iaLO2JhUA7NLxDmE38vXfJRf+WsPx1h/
s/reTfEDaRrjPM82QcaZzSLKLEY2fagsvnlsiISOQXyQvzB8qwnwSR+apnbwIDuEdH3usc5mFvBN
qPsYEEKch3kzMuzuoY01nBC2PAr4uEfjB8WFuhkpiKXORqq3SVhr4nwIpFPR9TDsTopoRQP29O4v
FfizoWToxqcOxAYpVVkQCftUfO74cwXDIVserKZD9JF2iN7PmUlZvETurBxwOEh2Yx0keTwcMXEh
elT9rvHKHVIPldms+s6vjCijeDJN9uCJb9+Uq5ePP3tyaoh3yRPJiR7sZvXKFHJg5rKPpR6gRkzf
bs+zdHz59mbwKnrNthb/S+300eAV47znmc+JUbYE2jNLUz32U7Px/0BnWQEkvXLnGZEYGOV52n1/
2jk7i37bPfXeX32sQV245R2C66qY/Oxx15UQ31l6mUHCk6bMI0Dil+/aPI+zSP1jE7KtTSCIop8P
PxNE1iwFRZNsgrXgrxJnw3jzM/hCj4FsYnvJJnzypN7CzXC8s7YdVCP+srP2bJtQR/c1rnXzX95E
7O2b/OfnryZfPHlsCaoJ3KXitWXbETRO8x5+W+8lQdrw9665DI8/a65VXGdUD3LTasy56bwu8urp
H2N2wbn2nargooRiYD2ChC0LeqfwfrKj84pdR4mBCzy9y77TzaFWiWTMV0vlIqDaEU0+rqaioJuh
jnsLQrfYv/s8s9jG4zeR+GGap5OTLJ3El+gpCL/8NRwP0r+2wHy8oWRggNl98uzxk2j90zQZXZB8
5kmdpemNZaE7qtH2ODVDTtFTx/WFmJ0NilxERIaCXfVvAlIyNXyy8J7zpb/DpwM2l9gk4H11LxuE
KqnLQvRos1dRvdsqe4Vy+i57j5DnhZ47KmzV2Rz/jRXCF94+dwiPuKf/d7EELVEKFN2NLEteRTw1
wiI4LFshIUoiEVohXkFaUmGrVTi4oHloUSsW3TIwoHRJy1XP6BO6RrG7IYtT1NecOayuPCu31oV+
8/7XupboqL2l3rpFoZkBFr34jQZYs4OL2VMMtTFbo2R8mV+15Sc0Go6vGYe/4Vk3gwMeXZcvm6nY
Gd4oUUqkCAm7yLUVHXNrTLVW5FiLTF+7s6wRuJ8g4Hncv4bL3XjAZJJRmr2O8iweT7lx8E10jqby
19HY6RcEJUCAowluTrFtTmOJjE/wOT20Y5ag5sVcFv6vCf8ZcbKXlv/n2bNfXr54yP9zT4Uz+u57
4S5qYu7ocwUYnpQ8rC9lHtaXMg/ry3nzsErupLIf+zlCS7+KJ02gu6kn57jhDb68FrU2qHkucIfS
0hI3ynRRa4UOaaJlxyDVUDJokJ6vwrP4zyMopjwc1aJshoPjkw91mHFjpSZQNUVlxFgiy8RKEpBQ
OdqS3YLcjJZVpCXlGBRT3ozAbaM1R1+pspRZTYKqKRlQgurV3a+At9L8p9TSGGJGFkNClqD6drGb
3AwBdQcKwVMu5DENBHeFN7ofhbZa2trrlZQ3P9x2D6cslEp6njl3fbN22t31J4368D1ufBuUE6EJ
109ziYcUAbSoX4omhJiE6htVlJ74Nr/aPM9t2be0JsI1pwHnyNw6U5muKVBbKoXnNrWauqc5lyaC
NI9It+9XfYhfLe4WBov/fbf7nhDI79LtuXaDX73H2O3F8HLrMk0vR8kuqwd45X200Qdr+QgbS2yo
9/g692Kl76QmO6jcOXzorq0ToIvjW4U3SdsruEc4XDynSrvaOvwJs0x9/P3+l1n6+Wppa4wNeDUW
GBt0q6urP8z6o2QzDV5fjCL/P1TBJv3vVXrTZvp3j/73+YtfX7ys6n9fbW8/6H+XUX76iQdJnHVO
o9+7AjvapgV2KIH9SQHhDUTYyso+KaofHL/r0lAWPULF3ydvZzMYzRaKamBCMyGTF0+NMSzA8pBK
HWEw16NqeDYC/K90S1l7iw8KrkTCX5y8/Xl8Pp28qT9c0Oest0tNrmBEbsQRgK+pKSaBdYBHu0wj
cBYun93ivgJTQSBTRY7MXamGZlVHpV6ax6MIHPGxZt1ZX2krh2cLn303NR14N7aYb9IyDcM10c9U
cvy3cliCdWQSXyZWO0A1EtwAO2MJB28MPtPZP+hFu3t73Q/HVpQoO3rQo4v4OvmkcJl7oy0E0+72
++ntOCeTV4NkgshSyLUCLbRH3sPu++6HAMLeMxUZc01v6QScDi/HmykkaUESHmLt9ojX6/5n59gK
9mdflcLQtLMjfO+nLnSWpdBV9KiXXifjKZm87CJxnUji8rrtEZcz0Lmom2OXVoW44qybh7m2SN79
zmGn14l2Dw/DKb14etZgtWq+iaHUzLN4eiUxsvjYxbjbp2noabUK9Aw9m3TQMW3gcxNU/dgIe0ww
Zp+TYSi3KDWMFgcU6zSbHVFIJgDtDkTU79sw7WXhvDrqsxvFOWbTHSC6eKkd4mkPAe8MgMghRwjr
0ZD9+PfzzGNp6V0ld9FV/DmBJiHH7yTpDy+GmCkHW/3fp1ugI8j6KCpGG7w3O2tfoKxF5pRZOCqj
XG8im3Qi2o40i+DNYPOXSPwmTYMVU+Fz+aD4+0WIRUXpAVoR6YFt+LjqAKCY9wTqXLG1NUudbn0T
SaeoXjwilQjuFqoRyDFQog0IW5C8i6sLf2PrfJqsuVnZgMe1BVtJBZtDnPwE19qGICnF3anosROC
cTK6na75cQG0BgO8wmVmEGRRQe7n9EAIisVz8VYg/JrEPWv6BulkjURCZoNcbhF+eK98nKB6D0kA
Lp+wQApnbYf8iMPawv9SFvBsplRwIDHg651+33SoisJdpFjD9XXtBTiUHecbd7CbR18x+ejr9Rt2
mb69WW8HVqPQNZa4JsR+cSbSai9MsQpaFR6u9JFx7DC2LRmuM0hIQxb6zAbJuSV5qQXCCHGdJqRc
h3dR2JqfnS3MFM2VJZAoqXvaMQmY+BRVyIQwlv5tNk2NumRiEEv1WZfLs2JyTXJxzceMWUTG52aR
pl5zJ2669ATlEBSIN5h126xN0F64GjFNfBu+OzjsdU4DbxxS+wOrAQfcVjTTHNeNgIMwdIYtV0in
psR7YnIThuDJ377xPyk8FEM+HaoPY9VALqqrKtrjo4UyQ2ejQM4oHo1Wl5W6FH3N9s5it4wqV4rM
W0OZg6t9ybIS98IBv6hiiWp1OtiPnvJgS++K1qIDy9x2fIgYITibydjd4SDyxAZik14VgdpVY567
apEQNWi2k72xyoWmhHQNOojJ+Dq0DiaQEy/Ruse/atC78lDxs6OsMLSKzH94inhR2xTsa62inzXx
y9VrPwsjXGTUV1Ov4rOZWstDSuyId7nOie7t2sO/hO5haMwQLyzGLBGm2b85BK7NOIrTawXDyZaa
TnuLMSKYN/GkCAxmK1kDMaRsfWxdnJHhIcBv1irBu4RY3mqvCYuopfjdojn/Qaq+UAF59V0zIx+a
oIuV0GSAphI0/uxa+cGe6EIgW6QEJg+1Rd1kSQyMqPDTcCC+E0GuvB7PJ9JZL8cLEO7KS3EhpTtu
xcu7K5U34VuL5dcyE4SfmnuOUvz/TP6f3HY0bc0F1O3/uf38xYtXFf/PX59vv3jw/1xG+ckjEQn7
2isZzf9KM6YKM+PmTfyFY3kavENrW1pahszMxq0GqVpbC3huKYPxDoEUJlYxQWPHhvxvBBZSioWq
nQrfgnDO+yVedv1bF/MpFC2zWb2iA/barW4pGhvbMa2JoW12LOuwgdqQrEUrNwLH2nIham6WEpP8
khpqVIFytUeBlKK5GMIkzq+cgm3FlFoAl7qNqRXAUcqFUY+DqOWLJkgqIRZPHTvTJdy4YycMN5ZV
jZz4MYrp/EfX9KXh/7x4+ez5dg3/5/mvD+f/MoqI/9jdPzo49geApOwqPBzHI/TRxhy96hcy+KEm
ApACRM46px9NMR6NnfD8MSAnbPFHH5NsOmQcGbSBn/nnLfGvKy5EPnqZftQeNj1tZnZSryf6va6G
iUAeog35iuH0lN2L42kS/Ue0Lo6CddbfdX6Phsx3GX/AxX4dtpaQrhwNmXhl7Qeb/9zWiSZxGTyi
ZYVcMymuw2cQkkJ2zQR3vc3+FWO+wj0TqxuotyzP7NUgYqjHMGpbeaTnIhywIb7q+6MhY8oBHuzw
tKQffG6PesJ1EYPUvhcacoMVECKIgoKAwgUQqs9NxrkdrOtxgdJ0oav0MJYOFXqmIMCm+A4e7+tq
xWCXCEPfmnhhYzMeT2woR/EXBIZ2RSaKGP6b+Mu7MpeQRy/seTW1a7DiaF2DJ5fWNZHmIur1DrFj
l0n+u9o39v1Zng3Hl7KDQkvEvl8a6ch9Y8Sbt1+rBsLyg21SPL9wMkWIMvy9jHWkhkhXoqMX//Ld
cTq+u0lvp4ZuxPK3D8vrTxn2rUV8L/7FldBxg2m2Gjbu9fNod36oHSxmrddOT5fmJYbicqBBEfbo
dxTQVWQFtQSth/eoZSb4ezIapWx16Uoabg7Yiv5Ib6M4S8B2C84do7toeDNhM5CO4xzyis9mxcBE
nWhD/W44+Pbt8ZZ/KbqfMFiflhsGVu1FWCgY1sYbzu7xXucwOjg6YQu/ewy3nYAQLUcnAsK0sJUm
oVqovgmL1IJS3pXKlWNHo7D22BmqpQauhjUbFLAVj/sJyRFXewU5XIs/7fTPCXhsMQnH5xfO5owE
Q50yuM9xPQSZb/iDHao1pD6a7sWoQgV5/VFl2RAVJ1n6eThIMsYv6ZUXgitkfBFxXZr0+fMEjMmi
QyyR6SOqJWxJjUiOpc1HSfUHlYVdD3mw9FTKd+CwxHp7VOoDELzocciAoVXcIoZW5VW+WavKvVe0
x76RTS2Sss3Cjw/Kw4ZmNm8ag6yeakgNZFdMYAUhfSA25nAQ7ezsVAxhQ9sd2jg85wGYXi8yUlmh
5WIClfFpff4AGskzccPxRdp01gC6CbW2fMramgcV3WkxcwF0WaVJaCIW1lx525+IRhJhmDMLdv3H
CdzHn/wuv9rjxNu6MzLW1JgvQtZUh+YUrNm8fMGytnGGX9WaBs/KorgOG21uxvev7lViVYMKV0Nl
tGIKIsozUNj2zqPzOyYkatA3WTwYpir2DTz3SczK1pRx0X7OiB19jke3kLAJBTaQo/mTfPNewSlT
s/pfxKNp8gS3xJNIhpxxoyr46kBTgeqKeXoOEvd8PQfhnLBfW5wzjNQKnbRPWMswdcm0LwmAj4RT
YJ81kYwHw/FlqJ5p/u7Hc/d+l9x54iQaIJV9BS9/PGYVPn37Fh6ij4OjxOk3GAk1JhWKiEuFsfCP
jQfDZ6q1IbVsPMGfbAec9lDjUKWWhanQ8Plmg3ANaK6weq3hRiH2Wgvth9trzZO1NNXhkKLc1dJu
SP6cgwgJ1VdLi2H7tT7RQvi1arVwfuTlIcQwRPYHnAeyiHOBEsPPWabyqsfqChbHStgaDrWZNANB
0JqYAxBBLfIQakS4J+qLNSrKA21hZCTe/vBRd3DfHLx1sAzoA+2NC4VB0N606pAIle62C5CgNR2k
YTR2SAVQoGEkhFth6duhpZ3TVNcTAp2g1VsOjIL2yoVBKqildXgFbQg/lHm+df2tD77B1tziNbgE
aAfXWO9Vh+uBf9B6sLorbrGYEw/loTyUh/JQHspDud/yf7ncFy0AaAEA
