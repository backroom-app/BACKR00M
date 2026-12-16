#!/bin/zsh
# Share a music folder from this Mac with Backroom on your iPhone.
#
# What this does, step by step (nothing else):
#   1. Asks which folder to share (your Music folder unless you drag in another).
#   2. The first time only: downloads Caddy, a free open-source web server, from
#      its official GitHub release, checks it against the fingerprint written
#      below, and keeps it in ~/Library/Application Support/Backroom Share.
#   3. Shares that one folder, read-only, on your home network, behind a random
#      key that is part of the address. Without the key the Mac answers "not found".
#   4. Keeps the Mac awake while it shares, and prints the address to type into
#      Backroom (Settings > Modules > Music Folder).
# Closing this window or pressing Control-C stops sharing. Nothing is installed
# system-wide, nothing starts by itself later, and nothing leaves your network.
# To remove everything: delete ~/Library/Application Support/Backroom Share.

set -e
caddy_version=2.10.2
caddy_sha512_arm64=3b8a4b24054bddd96cae8da5c34e48c19105be29859d6f09e37344b7e188881cfd6b0a91af3f3e8f1d10987153e6bad70d1752c967e1360cc0041fc7736076ec
caddy_sha512_amd64=d6077f7a35663b1b0436a45341e96828bb8025221b777417c781c30c56931e45209b0e5468cd6eb8ec881728c20f142a4333a878c82a10b49913384cffaf541d
home="$HOME/Library/Application Support/Backroom Share"
port=${BACKROOM_SHARE_PORT:-8080}
mkdir -p "$home"
cd "$home"

print
print "Backroom Share"
print "--------------"
folder=${1:-}
if [[ -z $folder ]]; then
  print "Press Return to share your Music folder ($HOME/Music),"
  print -n "or drag another folder into this window and press Return: "
  read -r folder
fi
folder=$(print -r -- "$folder" | sed -e 's/^ *//' -e 's/ *$//' -e "s/^'\(.*\)'$/\1/" -e 's/\\\(.\)/\1/g')
folder=${folder:-$HOME/Music}
folder=${folder%/}
if [[ ! -d $folder ]]; then
  print "Can't find the folder \"$folder\"."; exit 1
fi

if [[ ! -x ./caddy || "$(./caddy version 2>/dev/null)" != v$caddy_version* ]]; then
  case $(uname -m) in
    arm64) arch=arm64 sum=$caddy_sha512_arm64 ;;
    x86_64) arch=amd64 sum=$caddy_sha512_amd64 ;;
    *) print "This Mac's processor ($(uname -m)) isn't one Caddy is downloaded for here."; exit 1 ;;
  esac
  file=caddy_${caddy_version}_mac_${arch}.tar.gz
  print "Downloading Caddy $caddy_version (about 15 MB) from github.com/caddyserver/caddy..."
  curl -fsSL -o "$file" "https://github.com/caddyserver/caddy/releases/download/v$caddy_version/$file"
  if [[ "$(shasum -a 512 "$file" | cut -d' ' -f1)" != $sum ]]; then
    rm -f "$file"; print "The download doesn't match Caddy's published fingerprint, so it was deleted. Nothing was shared."; exit 1
  fi
  tar -xzf "$file" caddy
  rm -f "$file"
  print "Caddy checked and ready."
fi

[[ -s key ]] || LC_ALL=C tr -dc 'a-z0-9' < /dev/urandom | head -c 24 > key
key=$(cat key)
if lsof -nP -iTCP:$port -sTCP:LISTEN >/dev/null 2>&1; then
  print "Port $port is already in use. Close what uses it, or run: BACKROOM_SHARE_PORT=8090 zsh \"$0\""; exit 1
fi

cat > Caddyfile <<EOF
{
	admin off
	auto_https off
	log {
		output discard
	}
}
:$port {
	handle_path /$key/* {
		root * "$folder"
		file_server browse {
			hide .*
		}
	}
	handle {
		respond 404
	}
}
EOF

name=$(scutil --get LocalHostName 2>/dev/null || hostname -s)
ip=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || true)
print
print "Sharing:  $folder (read-only)"
print "Who can see it: devices on this Wi-Fi network that know the address below."
print
print "Type this into Backroom > Settings > Modules > Music Folder > Music folder address:"
print
print "    http://$name.local:$port/$key"
[[ -n $ip ]] && print "    (or http://$ip:$port/$key if the first doesn't work)"
print
print "If macOS asks whether caddy may accept incoming connections, choose Allow."
print "Keep this window open while you listen. Close it or press Control-C to stop sharing."
print
exec caffeinate -i ./caddy run --config Caddyfile --adapter caddyfile
