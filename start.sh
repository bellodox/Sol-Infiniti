#!/bin/sh
# SpaceXpanse: Sol Infiniti launcher for Linux and macOS. Same choices as Start.cmd on Windows.
#   No .mjs file in this folder: player package. Asks for the relay address and opens the game in the browser.
#   .mjs files and index.html: menu (relay and game, relay only, play elsewhere, solo, quit).
#   Some but not all relay files: lists what is missing.
# Run:  sh start.sh        (macOS: double-click Start.command)
# Options are passed to the relay launcher, for example:  sh start.sh --mode server --yes
HERE=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "$HERE" || exit 1

pause_if_terminal() { if [ -t 0 ] && [ "${SOL_NO_PAUSE:-}" != 1 ]; then printf '\nPress Enter to close. '; read -r _ignored; fi; }

open_url() {
  # $1 = address. Prints it when no opener exists, so the player can paste it into a browser.
  if [ "${SOL_NO_BROWSER:-}" = 1 ]; then echo "Open this address in your browser: $1"; return 0; fi
  if command -v open >/dev/null 2>&1 && [ "$(uname -s)" = Darwin ]; then open "$1" && return 0
  elif command -v xdg-open >/dev/null 2>&1; then xdg-open "$1" >/dev/null 2>&1 && return 0
  elif command -v sensible-browser >/dev/null 2>&1; then sensible-browser "$1" >/dev/null 2>&1 && return 0
  fi
  echo "Could not start a browser. Open this address in your browser: $1"
}

# Characters that would end or change a file address are percent-encoded.
file_url() { printf 'file://%s/index.html' "$HERE" | sed -e 's/%/%25/g' -e 's/ /%20/g' -e 's/#/%23/g' -e 's/?/%3F/g'; }
# The relay address goes into the address fragment, percent-encoded like encodeURIComponent.
encode() { printf '%s' "$1" | sed -e 's/%/%25/g' -e 's/:/%3A/g' -e 's,/,%2F,g' -e 's/&/%26/g' -e 's/=/%3D/g' -e 's/+/%2B/g' -e 's/\[/%5B/g' -e 's/\]/%5D/g'; }

# https is required; plain http only for this computer. No spaces, credentials, query or fragment.
valid_relay() {
  case "$1" in *[[:space:]]*|*@*|*\?*|*\#*) return 1 ;; esac
  # Only characters an https address needs; nothing that could break out of the launch page below.
  case "$1" in *[!A-Za-z0-9.:/_~%-]*) case "$1" in 'http://[::1]'|'http://[::1]':*) ;; *) return 1 ;; esac ;; esac
  case "$1" in
    https://?*) return 0 ;;
    http://localhost|http://localhost[:/]*|http://127.0.0.1|http://127.0.0.1[:/]*|'http://[::1]'|'http://[::1]'[:/]*) return 0 ;;
  esac
  return 1
}

solo() {
  [ -f index.html ] || { echo "Missing index.html. Extract the entire ZIP before starting."; pause_if_terminal; exit 1; }
  open_url "$(file_url)"
  echo; echo "Solo game: $HERE/index.html"
  echo "If the browser did not open, open index.html in your browser."
  exit 0
}

player() {
  [ -f index.html ] || { echo "Missing index.html. Extract the entire ZIP before starting."; pause_if_terminal; exit 1; }
  default=""; [ -f relay.txt ] && default=$(head -n 1 relay.txt | tr -d '\r' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
  while :; do
    echo; echo " SpaceXpanse: Sol Infiniti"; echo
    echo " Type the relay address you were given, for example https://play.example.org"
    if [ -n "$default" ]; then echo " Press Enter to use $default"; else echo " Press Enter to play solo, offline."; fi
    echo " Type Q to quit."
    printf 'Relay address: '; IFS= read -r relay || exit 0
    relay=$(printf '%s' "$relay" | tr -d '\r' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
    case "$relay" in q|Q|quit|Quit|0) exit 0 ;; esac
    [ -n "$relay" ] || relay="$default"
    [ -n "$relay" ] || solo
    if valid_relay "$relay"; then
      relay=${relay%/}
      # Some systems drop the #part of a file address on the way to the browser, so a small local page forwards to it.
      if printf '<!doctype html><meta charset="utf-8"><title>Sol Infiniti</title><script>location.replace("index.html#relay=%s")</script><a href="index.html#relay=%s">Open Sol Infiniti</a>\n' "$(encode "$relay")" "$(encode "$relay")" > "$HERE/.play.html" 2>/dev/null; then
        open_url "$(printf 'file://%s/.play.html' "$HERE" | sed -e 's/%/%25/g' -e 's/ /%20/g' -e 's/#/%23/g' -e 's/?/%3F/g')"
      else open_url "$(file_url)#relay=$(encode "$relay")"; fi
      echo; echo "The game opened in your browser. Enter your callsign and the access key you were given."
      pause_if_terminal; exit 0
    fi
    echo "That is not a valid address. Use a full https:// address such as https://play.example.org"
  done
}

need_node() {
  if ! command -v node >/dev/null 2>&1 || ! node -e 'process.exit([22,24].includes(Number(process.versions.node.split(".")[0]))?0:1)' 2>/dev/null; then
    echo "The relay needs Node.js 22 or 24 (LTS, with npm). Install it from https://nodejs.org (macOS: brew install node; Linux: your package manager or nvm), then start again."
    echo "You can still play on another relay or solo."
    return 1
  fi
}

run_relay() { need_node || return 1; node start-local.mjs "$@"; }

menu_client() {
  echo; echo "   1  Play on another relay"; echo "   2  Solo, offline"; echo "   0  Quit"
  printf 'Choose 1-2, or 0 to quit: '; IFS= read -r c || exit 0
  case "$c" in 1) player ;; 2) solo ;; *) exit 0 ;; esac
}

# Options given on the command line go straight to the relay launcher.
if [ "$1" = "--solo" ]; then solo; fi
if [ $# -gt 0 ]; then
  [ -f start-local.mjs ] || { echo "This folder has no relay files. Use the full package to run a relay."; exit 1; }
  run_relay "$@"; exit $?
fi

# No .mjs file at all: player package.
set -- ./*.mjs
[ -e "$1" ] || player

missing=""
for f in osg-relay.mjs start-local.mjs launcher-config.mjs zip-reader.mjs source-tree.sha1 Start-Local-OSG.ps1 tests/real-osg-smoke.mjs; do
  [ -f "$f" ] || { echo "Relay file missing: $f"; missing=1; }
done
if [ -n "$missing" ]; then
  echo; echo "This folder has some relay files but not all of them. Extract the entire ZIP again."
  if [ -f index.html ]; then echo "You can still play on another relay or solo."; menu_client; fi
  pause_if_terminal; exit 1
fi

if [ ! -f index.html ]; then run_relay --mode server; rc=$?; [ "$rc" = 0 ] || pause_if_terminal; exit "$rc"; fi
echo; echo " SpaceXpanse: Sol Infiniti"; echo
echo "   1  Relay and game on this computer"
echo "   2  Relay only (server side, no game window)"
echo "   3  Play on another relay"
echo "   4  Solo, offline"
echo "   0  Quit"
printf 'Choose 1-4, or 0 to quit: '; IFS= read -r c || exit 0
case "$c" in
  1) run_relay --mode both; rc=$?
     # Ctrl+C and a normal end stop here; a failed start falls back to offline solo play, as on Windows.
     case "$rc" in 0|130|143) exit 0 ;; esac
     echo; echo "Relay startup failed. Opening offline solo play instead."; echo "Your OSG world has not been replaced by a fallback database."; solo ;;
  2) run_relay --mode server; rc=$?; [ "$rc" = 0 ] || pause_if_terminal; exit "$rc" ;;
  3) player ;;
  4) solo ;;
  *) exit 0 ;;
esac
