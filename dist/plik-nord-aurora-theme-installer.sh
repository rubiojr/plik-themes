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
H4sIAAAAAAAAA+w96VocR5L6zVOkW7sGbKovuhuEgBkESGaNBAZJnt399vOXXZXdXaKO3qxqDmPt
s+yz7JNtRB51dV2gBskeasaijszIyIjIuPLoqWNfGOGEuaz17KGuNlwb/T7+7Wz028m/+nrW6Xc6
64Nue2Oj86zdWW+vd5+R/oNhlLhmQUg5Ic/4bGj7n3hhuarvf9JrGvPf9ix23ZyErrPgNpDBg16v
gP+ddqe/keF/v72+/oy0F4xH7vVPzv/t7yzfDG+mjCDjd5e28Q/xxgadTncaKB2N3SUC1/aEUUve
isfvDIO8PXy/Rwwj8dZlISXmhPKAhTuNWTgyNhuklS3gUZftNC5tdjX1edggpu+FzIMKV7YVTnYs
dmmbzBAPa8T27NCmjhGY1GE7nUJwFgtMbk9D2/cSEEPmQhuU35CR7TAymzo+tUjAODYxDyt6wkvC
pbNw4vNG6ksE/i0NJzabkVe+9cm+sKm3Rvah9w4LjD0v9G2PEVUkBgBtxo2GdghoAb2HMPwAXXxs
7G63xE2yINJ7//w8TW7H9i7IhLPRTsMMgtYl8yyfN+G2QThzdhpBeAOoTBgDIiOTkR7XYUsUaBXD
Ad5/ORATRpbv1oeT7urrvY9H+yfvcrorYQFLQnMWEttEdstWR/QSH5vwT4TZdkvKrXwY+tZNAp5l
XxLbkpLY2E1xWCDx0+HeweFZCodoKDCOXENB4L7jMA6ywLzZfsidDKSoJdOhQQC0gSoUBIMbI2dm
WzmlszW4n8VuDtPT46OfyfHJm5M5ZIvRgCHlGusEmWCYIM2Ml7Qi+93Z3aaK2M9bvzV2T0E/bLco
yCt8Km62Be1WdOD9ySmok3cf7or/C4k/t8eTkExsy2KecR1UdYSWfsYLeGuP5OD/bTgLQ98j339P
7OA1o+GMs0OPDh1mrSxjAaCdbVJUPMurWOq7GeiXRmUTmo6OP7a96uK727bu+4iSETUc37xAVWHv
kr0UFsCRUmiLIk49ajwMMW5vEW5TFP/8+ct6/L03DKYvH50o+m+TWm6dPmsS1Sw+Jy9XnHnmREsM
ApEd/3riYjo2ECZYXq3feVXlHt2/YDdDn3LL8BUJ9n3XpZ5FwKqwSnCy3a9HqrEdTmbD+pSahOE0
2Gq1ZL2m6bst7vuhMR630KlrhZyxlkuDsM7gnKOlhKroeO7PuMnAJ7LY/elzJxuxQlx/iO7caqW5
KEUn15RIU6htSeDqO9fSd864mGSLkgDwEkb2uJnWHf9MxqWQAN+2PSmR44JPOa+l08p4wikWr3EQ
7L178+F47+zfzsnHo8Nf531T7dNSbzxzKDeEb4tExZtCHzSDhHrMuOQnJ+8z3vD2CHQKDBYtOuKp
UdMxFqhmuD0ELuwjciaGhRlkK1zV7enua58TAUNEaACE3N7mgEYGT7MkzxBA9iVLAwlsxqU0pkgh
o08ScHOn8SkKfz4FqWDnE72ksiDSXN5l2xhxiDuvfH6xBmrOmkHMRKSZGkIca8NTWbMqBLxHsxD0
OXqYlbWAwWEt8JKOMuQCiRbpha+d7ni6Mlci/4dB+4O0cY/876D7lP99lCvDf5X5WWwb5fnf7nqn
28nmf+HhKf/7GFfrB/IajGJAfmgtLf19BLfGiII3fyvUt3p2bedmizSOhOGVgTJYgy0y485Ko9ls
YbGgJT4bZ0z4Hc0rfzTqNlYBBHdpuNJQzy9juFcMkzZbpNduJ96KLOEW8bCa83Lp82Kwessse+be
Aan+lyF1MmUeOadeUIyYD0UCKGFwSTFoeohfmswPNUpYLTLE9av/7bnNRvZ1YzXl4uhOM3fIII6B
QBhAoBVvrK7dtZECQt4LTgbMPaCEYRJIyGfsnt0KLsfP8eNv+FV9LKAiFM0VHC0jJbLT+mHpnc8t
CKy4zymZUoeFIcPABkJMxtnW0tLz4WjQGVBiEM6spedWe3Njow1PUN4bs6XnbGgON4fw4oY5jn+1
9JyuD9mmCS/GENh7UL+3CSEEPE9nfOqwpaVfGYGIwr5khJIhNS/G3J+BV4mepcXYFLzrS/AuKaqC
EfddAjYB3OgROtTg9cIDVrUovyDCWjSXUGGA9njj+EPqCPUhpo7kaJgoanTa7X+VtPAvGR8BqgYM
DwjqfEEJdA5VDZdyCL22iBp2U2pZtjeOnucBurZnpN+WjsM18hNzLhlGkmtkD3rqrOE0kD1Kssr+
HTjV6U+vy9QU5ovilpsD+db0HZ9vkeesz16M2i8JkMYRSWn0kNcglvGBnKGPcmD1kFxYKWaEoet3
2XqvJ+tj0bYBBpoJFiXZpuqj4F7Y0F+BvQshy0QQDdgIHbQpSJSSOPIRwz/k0nMRCKbZJBmST9U0
nlskBBEMppSD7tCwoYcgxwHIt0Pk5J2wJ393QetSgm9RzFZcei0n9bbIxmBzer2qsAAIAicpArpv
STxjATEcNkL1rFmU+MKV5tafPivsqvGCymm8sui+2Gh/EbqdEnw7cwi7wljVxFihlsW403lUlEFP
jllNjNOolSKxXoLE+hwSP8lpOaGK5K0Eq9uNxFkpFyP0p1uk29Nw9OuhH0LoDhUGKUWglEqEjvI8
YiODc+YOM4KbIGRu/PoVTlu+pea5eI/eVvytcc7GPiMfjhJgZH1jZideobFKaKtyvTGEcZ+jLIag
TsAVino3vSaB79gWed4z+4MBFXWD2RAnpC370la0/BxRc9JJ6WpJvvac/lzv5urPQYH+7ObqT1kS
7SI3QNuY0hY02wPmym8iFyR0EVpkcK6mYMNM6HniczChln+FttdjLxMdoVsTNEdr8fOlHdghsxJv
kGmJR2qGaABvC3EVDVrM9GVuKNFoUwJRc5QpCipR7raRYomitudF0jv1ATUBkTOHIhYv0wYzNqfC
mRcJORwDKjdXDmVubEwic6e5qHtrbYIVejE/IEhj35/B8AdegZWtL6pJoRSiNC+RgiaYnpdJP/CP
lLPt+DTUJC4ghkgdG8PQU3UsO5g6FNC1PSGBQ0xxZ5yNvuIDEPI9zi8gGZsh3t0WdCZlDROcndch
qqecgnIPYDjo99ox2iIohEOHFY8HCSIpWgK3XdKcUo85BkoP9KM+stlGZNcxXyu77uLdbZpGnXZq
eCufKRrzmdHdy5ch2dC+nGoRSXfhWBOgBXpojnNDVgLqMjAsN/4sJDQgrxgw1B7NHFCoMxasIobo
PzZBYwcmeO16aKU9mMuJaE2aGaAU96/+UyWd5VTKf+XUAwzMFVEZPOgODs9VoR2VOviRqLEFCp/7
11rBRhI2cpiiBjhhY88A1eICy6UQyw+fZgF05sZQK4nij4oyvusyHZbj7J18qpTkK5AQ44pTGE1D
zuiFgS/mhTz5n27ygNOxsNUH3J9KT9GCO+N3ELa0DKjRulloN6MvQikKGqR7n5ScuDBKp1JS7Wa3
HxAG6twA9pcPoPvJeVN0DhHMdC7qRaSUQYcYo1gJKJXZjbW2BaQzcByrEj4arBAY1NGYX0e2qC3+
h6pOB3G2F7DIlX6N7Th2EErOg7QaCrEMmlkvTb9PuWiIXALzuwhocjistzOtbBHgWkITZFjTnmNo
5MlkmQWc7iQ4Hbs8kWnPlIg7JY14PWWn6xjY8ztSI6oLsaRpOwX80HRvJ+lu4BLCmqNWjFc9bEED
ZqCAT3BJ0TamXRCZJxDKicp0AlpJDNt1eYGC9OMktCCk4SzIh1MyOnMdKmj2GBflBTPXxUWWQmjR
dTL0m6z1iAS2oNM1R3SRMsi3aL+c7fuWMuf/zXGlgpGKEIr0VDFjUEfLpShKRYsHI4rAIj8visj6
/XbCu/AvmCeqNkO8BR+XUVPXyjWsKZcr62Xl29eDKF0DlssB/1giSzO839w025YMHXDqdMT9ANMW
1BFyhNwMUElBQKBlTMKUQhU503Rr5JtzgiWVnAB+RbmLYYQYttREQisY6HT4FjSInzg0FIimk1my
qEnwSrCogUKCOrxQAaT8zEglt5ubfTm0JBhlgIuhrA973X43GRzBKHJgkAmfCxxWIgAFBMYVWE/0
VlIBV8qvlWm5PKuAI0043YSPh3SlvUbU/5uD/mqxFZOdkMK8ph9Tnn/twZT0p4ubkguW8+OguFQi
sZc/Ik+ReGrsCEKuqb8QQ43ozClmSJEqKFL7ea5xrnNdbUEkqOq+cVuoPrludAtFAjU+Gd4Q1bk1
LUO+p4bDikjzCYF/jeNvVZIGXY+pAlceyGXNy5f4oPhxjD5k1sWTdr9bZPdfvHiR/lIs+3f32SId
ODdFk5Mm6BalCeLQKUFarcFS75LKLEctpEdyUgJTn7K6SEfp4Ncwh8U+vu1N0ftBdIEGdG0pgM/m
3UeBZkUvy4jisZ3VRRGJBE5bWyBWJpv4jtAwGsHU68xo2OhvjF50dV/3UPzk7gtMooDEy3GBNkXM
LYBlCYQKnvjc/h1X6DgEOyuCEOmyyIpz8U8s43OijJ8M5ll1/DoNXbBftpzvstUYU2LYtGMXWgcL
g2jMlKAaWULGNZVauKOBhFfgewSxSnCy3qeMyLJueiaWKR+xczMgepAIR7WSInOJpIoI95VIUsqV
9WKKTHAb2lPDUGtK+RTMwF0IAv0NJ8H4/ZlUrfgGc4pvgAFPr67i03y/t96aT5Iql05ZR0W5SCLu
aTWrbH4CdEpJ6nflSjJnqmjfd6e4Lm8K9k/xHT09OUeT0Q9KIHANbiaK6NWIPuecaInAORuj1mWW
nJhVbUK1A//KE5vD/gAkpzfw55cz+OcA9HDI5lVRQlk04yTjPCo6rOfgU6sEn2Ye6D/wapWuW9Ht
rxF2yeDjiGAeZwpOApTbprurlThsjbAVwx8ZYkNfCiNQECJlUCKyUlnkllKRHq3sgyBWDUwdWoao
iKWrMc0tprgsPfWAgfTR0IfAZ8hAiQJdXduyxBclBilpK+XwjzmMVlmYyMnJ+u5d9N01SkKFkRVL
C1oLhhwIWgsEbZUYIvZS8ZWYxI8Ht9J+DzG4FejU4NbvKjwgueSgzM05kHp6xVJikeoj5ili9ZXU
6IWzzcmWdMLicwpCWknJV/ndwGBZrKoQkZ0L1UjoQ4RqBRpBudYidtFVVJff1SM006BtMMbAMFAp
dR03J4RM4Ebs5ohKNLGo1xw7N9OJsPXzKYDI6ujsuE5VSFmOaCCAgpgiwHzYqW+J0s1o51xZvbhU
ehZLDoKBHH1fe0Hb03WnK7H+E0YZrhpZ/CLgu6//7Q36naf1v49x5fFf7IRZ4DkQFec/dPvrvQz/
B31c//20/vfhr6XknupkMjE69qGze3srkn64awa3eautMvMVMTGmqxVuX8/Zw93pEHXnj0YBC41O
dqeQmAeKNhlx14hTBWK3UTAbunYIAHGV3YqYT16bQmnM36/mbRXCDS8eY5aaK4lA4Ao93HqTu69w
WyRE1MYXWb4h9lrpexFR7DR0RIreV6OV2cQV0UBNQoPL4YGjUHQMwFQDlW4HOE0vSza3394qcJ8/
54PLbnuSL9ObvVJEOj07+XiUdwhC1I8kW4S3XNQVhw6ZmFLYaUy5L9YXNTKS0CVq35ghCjd2T1XB
7ZZ4kYNlFg8FabPsxASVW0PWzWEi+qGwiDgqo3mxtEQzNzWLV73BELjti7NJgrhNXNUQ3aMYRg8Q
Ven7GludATYMQDwWQ2juqEt1KkJ3xA7jnQazbLl9SxDnPlsY8yXo+OTN0bvFio/c1FklO8dYarGC
IxUAyo1CId4E18iyIY1kWqwSudOdxrEsiHPIoHl9z7nRzFgYD97tvT1cLAtwVrmSA++g0EMxQCJQ
Qv8UhiXkRyQXSOrDt3tHx4ulNXOp7VQS+xBLPRS1FQol5E4jWUJvgecCCX66d37+68nZwQJontkD
z9mIs2Ai9zM7tnmx0xgzj3EaslPlXKysNrQhT+lesrNDlsE0UGdZ7qKvNokKYrVJVAUfitUxIiXc
jgul1FaaBt/FNKghF7pfCxSNt3v/IK+Pjg/J+dF/LEL/TXfbMlvNOCaEoslcoyNez8AlcHEZca6b
JSAkGO7Sa1zsdW7/Xq1I39JruTIMSz8U41MI5fM+D+cSlqbQzojKd+JopcT5N4tl+4dz8Fm/UbZ/
AEC12Y6FH5rtMUKFbJ/DuYLtEdqPy/b37xdhe/MZXpe9gEMtzkK5xfJUH/2hcciEo+mIpeKcFikf
1TGRmNfOb0EJkzdzh3WCEZIMZMLQ+UidmZSeYOJfiVcfPIjQ0apEQ265Ltw4zqkpgRElVLD4sOGh
wjIKEWfYUwgPxV+pZOAGJ9skFWpEhXMExXq1q5XRqzxGFES77yk4+SN77+DtokNI2ZWqYSpOSXuY
QaoQ+PIxKkeZOWHmxdC/LtDPGfdNNX7fcbGgQ44QxbkzhxK3hYlGdc6QKqxmomMn/V+gU64dBCvL
JvVM5iyvRlTBua14arCxuy8KbLckjCKAMq2IpJmHpJaLNXb9ixiMxPxr53brXHn5f7EieYETAFX5
//XOejb/P+hvPOX/H+Nays/UZ7XadWB0ujpLvyluXEvdOGN1ozfpFWT7xV41uWg6sZDWpXOqpvrs
20wJtX5Lqs0aB+rqHrWJuiuYd0jVL3D+9IVH4ZJQLuuneCYDufFnOJ2gjpzGpSUBubLDCa4QD+SZ
iUenhLMg5LZYctIsbnzmVNgCpyDFkLzUpgNQigSdcTJkROczLHnoAyVyz0iEXjFKotVWVbO18Pp3
IBQiFVBxOoUgIlIOFxaJ/AFYSZ9TXIsxQqpycsWGZAiMB41cCX14Q4Qax9UYCJGDrkOPVK3JeJQe
Hgm8CeV4yodGxEycP6rOF60EdKNIJdbRKEpBB9WOJCpZTHZI4xquhgQNlBRE+59WE7U9N4UsPipn
xYY2XOEnB0NA/CsPl17dRJ3AgSGoItm6AOZst8oGTXEwV9uBEa8LtUpSTw6yeiYz39nVBdXz+pcf
Cp4oKdzEUsc4qlVzfkOwrE4mQIhjVaPo4b86O/n1/JC8+vD+/Um+p1+jd7jZu6IxUVv5d2JSe6fx
Sgic7qr8Nu8vyhRAMhUsBXUlb3o5n7YaZrysKrozAka5Ppu5HjhckKUhxuuyck6tbewS2UUI26BO
DfqkvOHiUuUH9t45RBCfprtiYH6p9KNIvTl8d3i2976WUOUM495dDsZPS9QbZVQrZEots8ybXqgl
VSkRyBMqPX+xW5vzdxEq3cs6wKtFqs75z+d7H78CN8/BK6ngpI4BE5xEX2YxXERID8TCM+UKPR4L
zw4/nvz8FZh4xi7BFFUpeZkUSHCRi2qLGo24yPjBOImIPjgf75LdyTtQOnGr/6BUfDg9Ptk7IMdH
5++FTHwTMamct5gyij9kJGM429MO7BdFrHPI99T+l2izf5H/lyDW0QFpAcXe/Vw4iqKfarm9HbPw
g0D8A3dWZBdWP39u7N7eqg41IegTx54XgBryVjVKB2hti7CR7YDTv0XiVuWfA4obbHDrWJv8QSx4
2lqWZ6Atk6KFbOUIHf7j9OjssBwhdj21IR5LohOGDk7cg3/+N7LsMZz7kaWWodjKPM4/Jiquqh7k
tvXH//1vZbfuEGFEgjOoKzhqwaGWZ7EbM5Jmse2l7Ddz0pKEM7qxHK1hZS1MIrDEf3BRTZlACahJ
BTedOY7c0FOha6GVyQzi5jNGLcxc4xzjStQuPq0WCY2kcrGK/PLQL2JMt4apUgbx7cnHYiHVZizX
Ukkv0k0bLDQyeoiXroG8m7m6q18BdctJXWSF7m9LvnYq9U955eX/5Qkpi5sAKM//t9u9Qfb3Hzfa
3afzvx/lKlz/T1Ln5ES7AQa7CWNA+Thozrgjtb94inYKiB+FG9TcLWC740iVJlP5YvYff3dCQZc4
QXOEOmDGfjkjeK4PrrG/91yhnNsrmdfbxwJ/xqm9Wlfe+J/iz0I92vxfu7Pe7c/P//Wexv9jXH/F
/T/oen39XT9zcPTRKaLyXEpdPKfWE+FRGuKnYFW9uy6fiKitVvWGzLBgfPtjww7E2f+FqH9jCy8k
P/9iCy++katA/4uV2IsyARX6v9vrZ/f/bvTaT/s/H+X6K+r/P8f+z7/ixrc77nlbdBrmbntQv9UN
N6m9NYqwc8imaFs1l7C4fTbpV3+yBZxSL5BYMTy5FLn2H6c/Hu/8h/76YD1r/we9jSf7/yhXYtOI
7cF9Y95q52i29aIVl8npIPFTzalfEs1OvOHPC0T7J1HTiW2TMnm9nPUBEPLJu0Ny/tPJ+/yfvdUq
BqCKU/8Sm0fmf1AbbPNv8C1czvUPpJ1QAIMrOzQnhtDYhVtH8WOhHsapmXiNvmHhms+ZWbIbI7Oo
vxhwvK5fTuVAt86hV6U14jX/EVn+v72rbW4bR9Lf51dwXHNjpy5ynLeZu2SdLU2sZFxrWz5bye3M
lxQt0bbOkqii6Ex8Sva3H7oBUACJlwZFyUouqN2JLBEg0EADjX55+k2a9UtUMbZgM7oNwWwXt2aQ
wA1B9fe3um/ebBXfTuSXJyKp9IEggbG5+BLgi8EbEBHtIomYZjFz2qmYpqN8OG3h+Qdwb2xZo4nJ
WuN2eNEStfa3etgB7rY7GoG7LDeKDIoMaTJCjKd2sXV715Eu/O+2VNOmI1jIH/qX1XMZfWV6Z532
8eHJ2wZYhc1UEo+/MUbhg6rLJwVJVssl5/ia4eTqflf+JM1h9YMXNsesXiz93Yg7FkgWgUwuf10n
E+lqnfLEhhmgo2f5rOAJNqb7YAs0t7Z/O6paXMPZAjcD+HwfnFG8fAWsQWjbzR0qZVbLIGfyTWtm
kDZGeIzjyW084qcCJC+4xFVfeLpwDiqfFTE7KCZ30TiFt94HD1gBM8JZQF6l7oMDiitxgwzwE0ca
3fW3DXfLa7iDFlwj60RMhHWEJbs5RyHoahlHagHWzDenGTsQ+jkPSLmVJ0d+HfXZyZJg1tLZLoaN
SJFrythnmgs9HVxU2ZfsY6KwGgKuKt/ep9zV+Wevc3JgxCEIZy82Zclk8CHPR9/aEbMYWV1O0Wiz
Wl7p4KuMjaF7ICZ8RL9FkI1i9OpfM1/xLkp+KPfq4g4XJMplvHvJvTDH6+7xceekd94Aa8iUePfB
GPLdTfJFggN77W3ZzRQKVVbLErKjxuZ2HOucuw5d5/l09uLRo0GcsYsAuy0nF/FotDtJ8kdsv/8f
dkKAFjK7gZ380exukscOIuaQe5h17sPFKJ7cOJb1sWjRurofrJlr2wMItR3zUFBMBSOiXsUuGcke
R8NZNLudTtMMTkI47uJoBPlop1mCiS3Z70Uo77o528i7hvZEbFfle+nfYOwX2dxROWLcXFpsLTrj
7e9vP7YIb8K4V/3R4aLhJ5ZmCdGeNJDLLnScHp61e4fdk6h3aEB6DJ2i6g9KA4WZs5o0z7a7Vsy3
HOaEGL/qterJ8kbT1QEczziW2WSl5m44cTaB7y2ZcbWEjZRIIPdhopY6xjwsmqNQhCBM5gSTtOaC
kZoMd6YCsolaf2lYpxJ+jUFxmeQuAVEtlpNRLQIJap0Ti5BSy0zsSjGllJmviy211JwRgKigLBOp
rFu4HVWsIu9ZB4KQOsenvT+kYWzTtmeftGafCSlhQxCSW1fC7fCT5C+uLt7Js9vkgQMYzSBZ8aw/
QQo6gYvBFXFMtoonhcoAbTVs0YPmAa9KFrHJvnBeQ8UkSsbT/E40a1lFhiCooDAX/BNW00H3v0+W
sq1K1YjRugru9N0Ds/hQGYB81yLMKTKEBVVpulgMYlvjuXnFsihxvZEHLFeY8ZUSLcAuBP+VLdqF
cLUne3sPKpEDpn2/jthljDT03WqVqEN2+u0ZOd5AZwsb967ZJeBWMcbM5+xOkHcKXcABAguYQw8J
IzYNRotyk4tNzCti5zHCQ35oYwS1Zd9x7Tn+/UaJwE9y2YXyspIlcJOxbzBwI0MJc5ndxjytOIbo
NhsZZs1933BuIO3z6M/DU1MgfoXbK7uK9qt1h4l+/hkvt/k1I0ovlent2ApkP/xoscLWPBi1+NQ/
h9N21r9m12OceghOMm8Z3MPLo8QRWAG+I1C6kI2uVE+yqMifGXq4uOFi+qP0dtCSpBY6GTZua3Mx
J4jlfLLHYoavsNfd0z94XPo3srbs0uH9rx8oqKNje970Io0t9pzqY0KfZ+GXZtdqOr0rtIbTO7Yx
OmjhGkVDMcP4J0eVPUB0+PPmVuqPFY0s0Hkbl2V600vbgwEqKdQDqf6yNFIJfPkGWTpt/W/KrorF
FmE5LC9b/Aa1v5VOENkd/9r5Cc8wy6kJteANss4B+yxqPPwJcpfmjorjWzg+8X6S2XQF/AUxu7p+
hKzanBjFF9SDU5tjH+LMBvAyhb94XgogteAo0CAj5dfGMb3OP3vNMUz1/r8yhnHMsH92l5rZhUwK
UXc9NsADjMPb2TZpOawmGm0NsIb6kEalWAVAN8M0mxYAYaaFpsIyz/aLpnIoFze6zZkvmUeXPF8L
fUWNibILblxAEZP3zqw5qD11AlFkxdLXTtlXLPr8WZqtED58IxlWwU0hzT+3GjS7BBbAKugGDZmR
l558FT1f5MJQAPMNDvz/WfbZN5rmy1F8FdVFYWOzT7GM8XviAcXCRUgAzdGaFm9nE8okC2ErNXSu
CdiyglKFSHFw1j2N/oSQBBrNXMKhL/ihJkEdRLRKG5oA6VLq1pEdZc1a8qOsTJEhFy+iy5FQaCZJ
pA/M3kLn6TEMwiA5sIbzMQ6z5BGOtl7BvxxeydkaR21yPgKFIIvZ1q7bSOO3qaVZRB6H75K19QrX
kA8EkQJTSb02YAVlXcDBgthqBED6or6KrOUVMCnm55q3hQWBahOw0Y0WJ6DAhCx+sggxkAaA/b81
5SrZiihThr7jWtrPbAUOkuy3uxezNMvfDJPRAD91My2BKmU3XrBR9wYB6ayB572uzRJoHKB7oBEe
nDjJNmEGeoUIebOcsc0Mz5lcyOcGS7vjOg1TgrlEX3eP3h07rtMlCn2atX6lensAlOHlKPnkYxvX
GSaL4crEsRL5Z/NiMZWFSHiZ9m9nO9udwTCHXfKNADtsbUf/zuEPs+QyyVjziW9z9GxE9EGmbK9h
/xM9ooylZMCX/2rwjX6iqDM2IdXA7BJxDuH38jXv5Vf+2sMJ1m+V39sSP5CmMc7zrAUyznweUWYx
sulDZfHNY00kdAzig/yF4awmwCd9aJrawYPbIaTrc491PreAb0LdB4AQ4jzM65Gh/RptrOGEsOVR
wMc9Gj8oLtTNSEEsdTZSvk3CWhPnQyCdiq6HYXdSRCsasKeXv1Tgz5qSoRufOhAbZKHKgkjYR+Jz
x58rGA7ZxcFqOkR/1A7R+zkzKYuXuDsrBxwOkt1YB0keD0dMXIh+LH9Xe+UOqYfKfF5+52dGlFE8
nSWv4YkvX5Srl29/9uTUEO+SJ5ITPdi91StTyIGZF31c6AEqxPRxe56lk6tX48Hz6AVjLf6X2unj
wXO2815kPidG2RJozyxN9dhP9cb/DZ1lBZD0xp1nRGJglOdZ9+1Z5/w8+q195r2/+rYGdeEu7hBc
V8XkZ4+7roT4ztKrDBKe1N08AiR++a7WRZxF6h8tyLY2hSCKfj78SBBZsxQUTbIJ1oK/SpwN49ZH
8IWeANkEe8kmfPKk3sJ4ONnf2guqEX/a33q8R6ij+xpXuvlvLyP29hb/+cnz6SdPHluCagK5VLx2
0XYEjdO8h19Ve0mQNvy9qy/D48+aaxXXGVWD3LQaSzKd10VePf1jzC64FN+pCi5KKAbWI0jYsqB3
Cu8nOzqv2XWUGLjA07scON0cKpVIxny1lC4Cqh3R5ONqKgq6Geq4dyF0i/17wDOL7Tx4GYkfZnk6
Pc3SaXyFnoLwy1/DySD9axfMxztKBgaY3YePHzyMtj/MktElyWee1Fma3lgWuqMajcepGXKKnjqu
L8TsbFDkIiJuKNhVPxOQkqnhk4X3nC/9HT4dwFyCScD76l4YhCqpy0L0aLNXUb3bSrxCOX3XzSPk
eaHnjgpbdTbHf2OF8IV3wB3CI+7p/1UsQUuUAkV3I8uaVxFPjbCKHZatkBAlkQitEK8gLamw1Soc
XNA8tKoVi24ZGFC6puWqZ/QJXaPY3ZDFKeprzhxWV56NW+tCv3n/a11LdNTcUm/colDPAIte/EYD
rNnBxewphtqY3VEyucqvm/ITGg0nN2yHH/Osm8EBj67Ll81U7AxvlCglUoQELnKxomNujanWihxr
kelrd5Y1wu4nCHgR92/gcjcZMJlklGYvojyLJzNuHHwZXaCp/EU0cfoFQQkQ4GiCm1NsW9JYIuMT
fE4PzZglqHkx14X/a8J/RpzsteX/efz4l2dPv+f/uafCN/ruW+Euatrc0ecKMDwpeVifyTysz2Qe
1mfL5mGVu5O6/djPEVr6VTxpAt1NPTnHDW/w5bWotEHNc4EcSktLXCvTRaUVOqSJlh2DVEPJoEF6
vgzP4j+PoJjycJSLwgyHJ6fvqjDjxkp1oGqKyoixRJaJlSQgoXK0JbsFuRktq0hDyjEoprwZgWyj
NUdfqbIsspoEVVMyoATVq7pfwd5K859SS22IGVkMCVmC6tvFbnIzBNQdKARPuZDHNBDcDWZ0Pwpt
uTTF66WUN98cu4dTFkopPc+SXF+vnWa5/rRWH75GxrdBORGacP20lHhIEUCL+gvRhBCTUH6jitIT
3+bXrYvcln1LayJccxpwjiytM5XpmgK1pVJ4blKrqXuac2kiSPOIdPt61Yf41epuYbD433a7bwmB
/C7dnosb/Oo9tt1eDq92r9L0apS0WT3AK++jjT5Yy0dgLMFQb/F17sVK56Q6HLTgHD50F+sE6OI4
q/AmabyCPMLh4jlVmtXW4U+YZer97/e/zNKP12tbY2zAm7HA2KAbXV39YdYfJa00eH0xivz/UAWb
9L/X6bjJ9O8e/e+Tp78+fVbW/z7f2/uu/11H+eEHHiRx3jmLfu8K7GibFtihBPYnBYQ3EGErS3xS
VD88edOloSx6hIq/TV/N5zCaXRTVwIRmQiYvnppgWIDlIZU6wmCuR9XwbAT4X+mWsvUKHxS7Egl/
cfrq58nFbPqy+nBBn/Nem5pcwYjciCMAX1NTTALrAI92mUXgLLx4dpf7CswEgUwVOTJ3qRqaVR2V
emkejyJwxMeaVWd9pa0cni189t3UdODd2GK+Scs0DNdEP1PJ8d/KYQnWkWl8lVjtAOVIcAPsjCUc
vDb4TOfgsBe1X7/uvjuxokTZ0YN+vIxvkg/KLnNvtIVg2na/n95OcjJ5NUgmiCyFXCvQQnPkPeq+
7b4LIOw9U5FtruktnYCz4dWklUKSFiThEdZujni97j86J1awP/uqFIam/X3hez9zobOsha6iR730
JpnMyORlF4mbRBKX122OuHwDXYq6OXZpU4grzrplNtcGyXvQOer0OlH76Cic0qunZwVWq+KbGErN
PItn1xIji49djLt5moaeVptAz9CzSQcd0wa+NEHVj7Wwx8TG7HMyDN0tFhpGiwOKdZrNjigkE4B2
ByLq922Y9rLwvTrqsxvFBWbTHSC6+EI7xNMeAt4ZAJFDjhDWoyH78W8XmcfS0rtO7qLr+GMCTUKO
32nSH14OMVMOtvqvR7ugI8j6KCpGO7w3+1ufoGxF5pRZOCqjXG8im3Qi2os0i+B40PolEr9J02DJ
VPhEPij+fhpiUVF6gFZEemAbPq46ACjmPYE6V7C2ZqnTrW8i6RTVi0ekEkFuoRqBHAMl2oCwBbl3
cXXhb2ydz5It91Y24HFtwVZSsc0hTn6Ca21HkJTi7lT02AnBOB3dzrb8uABagwFe4TIzCG5RQe7n
9EAIisVz9VYg/Jq0e1b0DdLJGomEmw3ucqvww3vu2wnK95AE4PIJC6Rw1nbIjzisXfwvZQHP50oF
BxIDvt7p902HqijcRYo1XF3XXoBD2XHOuIN2Hn3G5KMvtsfsMn073m4GVqPQNS5wTYj94ptIo70w
xSpoVXi40nu2Y4dt23LDdQYJachCH9kg+W5JXmqBMEJcpwkp1+FdlG3Nv52tzBTNlSWQKKl71jEJ
mPgUVciEMJb+bTZLjbpkYhBL+VmXy7Nick1ycc3HjFnEjc+9RZp6zZ246dITlCNQII4x67ZZm6C9
cDNimjgbvjk86nXOAm8cUvsDqwEH3FQ00xLXjYCDMHSGLVdIp6bEe2JyE4bYk7984X9S9lAM+XSo
PoxVA3dRXVXR3D5aKDP0bRTIGcWj0eZupS5FXz3eWS3LqHKlyLw1lDm4mpcsS3EvHPCLKpaoVqfD
g+gRD7b0rmgtOnCR244PESME53MZuzscRJ7YQGzSqyJQu2rMc1cuEqIGzXayN1a50JSQrkYHMRlf
h9bBBHLiJVr3+Fc1erc4VPzbUVYYWkXmPzxFvKhtCva1VtG/NfHL1Qv/Fka4yKivpl7F53O1loeU
2BHvcl0S3dvFw7+E8jA0ZogXFmOWCNPs3xwC1+YcxemFguFkS02nvcUYEcybeFgEBrOVrIEYUlgf
WxdnZHgI8MutUvAuIZa33GvCImoofrdozn+Qqi9UQF5918zIhybo2kpoMkBdCRp/dq38YE90IZCt
UgKTh9qqbrKkDYyo8NNwIL4SQW5xPV5OpLNejlcg3C0uxYWU7rgVr++utLgJ31osv5aZIPxU33OU
4v9n8v/ktqNZYy6gbv/PvSdPnz4v+X/++mTv6Xf/z3WUHzwSkbCvPZfR/M81Y6owM7bG8SeO5Wnw
Dq2wtLQMmTcbtxqkbG0t4LmlDMY7BFKYWMUEjR0b8n8QtpCFWKjaqfAtCOd8sMDLrn7r2nwKRct8
Xq3ogL12q1uKxiZ2TGtiaJsdyzpsoDYka9HKWOBYWy5E9c1SYpKfUUONSlCu9iiQhWguhjCN82un
YFsypRbApW5jaglwlHJh1OMgKvmiCZJKiMVTx850CTfu2AnDjWVTIye+jWI6/9E1fW34P0+fPX6y
V8H/efLr9/N/HUXEf7QPjg9P/AEgKbsKDyfxCH20MUev+oUMfqiIAKQAkfPO2XtTjEdtJzx/DMgp
W/zR+ySbDdmODNrAj/zzrvjXFRciH71K32sPm542b3ZSryf6va2GiUAeoh35iuHsjN2L41kS/T3a
FkfBNuvvNr9HQ+a7jD/g2n4dtpaQrhwPmXhl7Qeb/9zWiTpxGTyiZYNcMymuw+cQkkJ2zQR3vVb/
mm2+wj0Tqxuoty7P7M0gYqjHMGpbeaTnKhywIb7q66Mh25QDPNjhaUk/+Nwc9YTrIgapfS005AYr
IEQQBQUBhQsgVF+ajEs7WFfjAqXpQlfpYSwdKvRMQYB18R083tflisEuEYa+1fHCxmY8nthQjuNP
CAztikwUMfzj+NObRS4hj17Y82pq12DF0boGT66tayLNRdTrHWHHrpL8d7Vv7PvzPBtOrmQHhZaI
fb820pH7xoi3bL82DYTlG2NSPL9wMkWIMvy9jnWkhkiXoqNX//L2JJ3cjdPbmaEbsfzt3fr6swj7
1iK+V//iUui4wTRbDhv3+nk0Oz/UDhaz1mump2vzEkNxOdCgCDz6FQV0FVlBLUHr4T1qeBP8PRmN
Ura6dCUNNwfsRn+kt1GcJWC7BeeO0V00HE/ZDKSTOIe84vN5MTBRJ9pRvxsOvnx5sOtfiu4nDNan
9YaBlXsRFgqGtfGG0z553TmKDo9P2cLvnsBtJyBEy9GJgDAtbKVOqBaqb8IitaAs7kqLlWNHo7D2
2BmqpQauhjUbFLAVT/oJyRFXewU5XIs/7fTPCXhsNQnHlxfOlowEQ50yuM9xPQR53/AHO5RrSH00
3YtRhQry+qPKsiMqTrP043CQZGy/pFdeCa6Q8UXEdWnS5y8TMCaLDrFEpo+olrAlNSI5ltYfJdUf
VBZ2PeTB0jMp34HDEuvt8UIfgOBFD0IGDK0iixhalVf5eq0q917RHvtGNrVKytYLPz5cHDY0s3nd
GGT1VENq4HbFBFYQ0geCMYeDaH9/v2QIG9ru0MbhOQ/A9GaVkcoKLVcTqIxP6/MH0EieiRtOLtO6
swbQTai15VPW1Dyo6E6rmQugyyZNQh2xsOLK2/xE1JIIw5xZsOvfTuA+/uR3+dUeJ97WnZGxpsZ8
EbKmOjSnYM3m5QuWtY0z/KpWN3hWFsV12GhzM75/c68SmxpUuBkqow1TEFGegcLYO48u7piQqEHf
ZPFgmKrYN/DcBzEruzO2i/ZzRuzoYzy6hYRNKLCBHM2f5Mx7DadMxep/GY9myUNkiYeRDDnjRlXw
1YGmAtUVy/QcJO7leg7COYFfG5wzjNQKnbQPWMswdcmsLwmAj4RT4IA1kUwGw8lVqJ5p+e7HS/e+
Te48cRINkMq+gpc/HrMKn758CQ/Rx8FR4vRrjIQakwpFxKXCWPjH2oPhM9XYkBo2nuBPtgNOe6h2
qFLDwlRo+Hy9QbgGtFRYvdZwrRB7rYXmw+215slamvJwSFHuamk2JH/JQYSE6qulwbD9Sp9oIfxa
tUo4P+7lIcQwRPYHnAeyiHOBEsPPt0zlVQ/UFSyOlbA1HGozqQeCoDWxBCCCWuQhVItwD9UXa1SU
B9rKyEi8/eGj7uC+JfbWwTqgD7Q3rhQGQXvTpkMilLrbLECC1nSQhtHYIRVAgYaREG6FpbNDQ5xT
V9cTAp2g1VsPjIL2ypVBKqilcXgFbQjflHm+cf2tD77B1tzqNbgEaAfXWO9Vh+uBf9B6sLkrbrWY
E9/L9/K9fC/fy/2X/wO6oVBuAGgBAA==
