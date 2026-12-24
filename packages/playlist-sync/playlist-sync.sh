usage() {
  echo "usage: playlist-sync [--watch] <playlists directory>" >&2
  exit 2
}

watch=
if [[ "${1-}" == --watch ]]; then
  watch=1
  shift
fi
[[ $# -eq 1 && -d "$1" ]] || usage

root=$(realpath "$1")

tracks() {
  local track
  # the C locale, so the order is the same in a terminal and under systemd
  find "$1" -type f -not -name '.*' \
    \( -iname '*.flac' -o -iname '*.mp3' -o -iname '*.m4a' -o -iname '*.ogg' \
    -o -iname '*.opus' -o -iname '*.wav' -o -iname '*.dsf' -o -iname '*.dff' \) |
    LC_ALL=C sort -f |
    while IFS= read -r track; do
      # relative to the folder above, which is mpd's music directory and the player's root
      printf '%s\n' "${track#"${root%/*}/"}"
    done
}

sync_all() {
  local dir name list tmp
  for dir in "$root"/*/; do
    [[ -d "$dir" ]] || continue
    dir=${dir%/}
    name=${dir##*/}
    list="$root/$name.m3u"
    tmp="$root/.$name.m3u.tmp"

    tracks "$dir" >"$tmp"

    # an empty folder is more likely half-restored than a playlist with nothing in it
    if [[ ! -s "$tmp" ]] || cmp -s "$tmp" "$list"; then
      rm -f "$tmp"
      continue
    fi

    # renamed into place, so mpd never reads a half-written list
    mv -f "$tmp" "$list"
    echo "$name.m3u: $(wc -l <"$list") tracks"
  done
}

if [[ -z "$watch" ]]; then
  sync_all
  exit
fi

# inotifywait's own "Watches established." line triggers the first sync
inotifywait -m -r -e close_write,create,delete,move --exclude '\.m3u(\.tmp)?$' "$root" 2>&1 |
  while read -r _; do
    # wait for a burst of changes to settle
    while read -r -t 3 _; do :; done
    sync_all
  done
