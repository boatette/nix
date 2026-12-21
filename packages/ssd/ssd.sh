SSD_ROOT="${SSD_ROOT:-/mnt/storage}"
BAK_ROOT="${BAK_ROOT:-$SSD_ROOT/bak}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}"

APP="ssd"

readonly DIRS=(
  "Desktop:Desktop"
  "Documents:Documents"
  "Music:Music"
  "Pictures:Pictures"
  "Projects:Projects"
  "Videos:Videos"
  "ai-models:ai-models"
  ".local/share/PrismLauncher:PrismLauncher"
  ".local/share/spotbye:spotbye"
  ".spotbye:spotbye-data"
  ".ssh:ssh"
  ".claude:claude"
  ".gemini:gemini"
  ".config/antigravity:antigravity"
  ".local/share/qutebrowser:qutebrowser-data"
  ".config/qutebrowser/bookmarks:qutebrowser-bookmarks"
)

readonly FILES=(
  ".face:.face"
  ".claude.json:claude.json"
  ".zsh_history:zsh_history"
  ".config/qutebrowser/quickmarks:qutebrowser-quickmarks"
  ".config/qutebrowser/autoconfig.yml:qutebrowser-autoconfig.yml"
)

log() { printf '%s: %s\n' "$APP" "$*"; }
err() { printf '%s: %s\n' "$APP" "$*" >&2; }

notify() {
  [[ "${SSD_NOTIFY:-}" == 1 ]] || return 0
  command -v notify-send >/dev/null 2>&1 || return 0

  local urgency=normal
  case "$1" in
    normal | critical | low)
      urgency=$1
      shift
      ;;
  esac

  notify-send -a "$APP" -u "$urgency" "$@" || true
}

usage() {
  cat <<EOF
usage: ssd <command>

  backup    mirror the home directories onto the SSD
  restore   copy them back, without overwriting anything present

Both are no-ops when \$SSD_ROOT is not mounted.

Environment:
  SSD_ROOT   mount point (default: /mnt/storage)
  BAK_ROOT   backup tree (default: \$SSD_ROOT/bak)
  SSD_NOTIFY set to 1 to send a desktop notification on completion or failure
EOF
}

ssd_present() {
  ls "$SSD_ROOT" >/dev/null 2>&1 || true
  findmnt -rno FSTYPE "$SSD_ROOT" 2>/dev/null | grep -qvx autofs
}

cmd_backup() {
  if ! ssd_present; then
    log "$SSD_ROOT is not mounted, nothing to do"
    return 0
  fi

  # a fresh install mirrored over the backup before it was restored would wipe it
  if [[ -d "$BAK_ROOT" ]] && [[ ! -f "$STATE/ssd-restore.stamp" ]]; then
    err "$BAK_ROOT has not been restored yet, run ssd restore first"
    notify critical "SSD backup refused" "Restore $BAK_ROOT before backing up over it"
    return 1
  fi

  mkdir -p "$BAK_ROOT" || {
    err "cannot create $BAK_ROOT"
    notify critical "SSD backup failed" "Cannot create $BAK_ROOT"
    return 1
  }

  local rc=0 entry name src dst

  for entry in "${DIRS[@]}"; do
    name=${entry%%:*}
    src="$HOME/$name"
    dst="$BAK_ROOT/${entry##*:}"

    if [[ ! -d "$src" ]] || [[ -z "$(ls -A "$src" 2>/dev/null)" ]]; then
      log "skipping $name (missing or empty)"
      continue
    fi

    log "backing up $name"
    rsync -a --delete "$src/" "$dst/" || {
      err "rsync failed for $name"
      rc=1
    }
  done

  for entry in "${FILES[@]}"; do
    name=${entry%%:*}
    src="$HOME/$name"
    dst="$BAK_ROOT/${entry##*:}"

    if [[ ! -f "$src" ]]; then
      log "skipping $name (missing)"
      continue
    fi

    mkdir -p "$(dirname "$dst")" || {
      err "cannot create $(dirname "$dst")"
      rc=1
      continue
    }

    log "backing up $name"
    rsync -a "$src" "$dst" || {
      err "rsync failed for $name"
      rc=1
    }
  done

  if ((rc == 0)); then
    log "done"
    notify "SSD backup complete" "Mirrored home to $SSD_ROOT"
  else
    notify critical "SSD backup failed" "One or more entries did not sync"
  fi
  return $rc
}

cmd_restore() {
  local stamp="$STATE/ssd-restore.stamp"

  if ! ssd_present; then
    log "$SSD_ROOT is not mounted, nothing to restore"
    return 0
  fi

  if [[ ! -d "$BAK_ROOT" ]]; then
    err "no backup at $BAK_ROOT"
    return 0
  fi

  local rc=0 entry name src dst

  for entry in "${DIRS[@]}"; do
    name=${entry%%:*}
    src="$BAK_ROOT/${entry##*:}"
    dst="$HOME/$name"

    [[ -d "$src" ]] || continue

    mkdir -p "$dst" || {
      err "cannot create $dst"
      rc=1
      continue
    }

    log "restoring $name"
    rsync -a --ignore-existing "$src/" "$dst/" || {
      err "rsync failed for $name"
      rc=1
    }
  done

  for entry in "${FILES[@]}"; do
    name=${entry%%:*}
    src="$BAK_ROOT/${entry##*:}"
    dst="$HOME/$name"

    [[ -f "$src" ]] || continue

    mkdir -p "$(dirname "$dst")" || {
      err "cannot create $(dirname "$dst")"
      rc=1
      continue
    }

    log "restoring $name"
    rsync -a --ignore-existing "$src" "$dst" || {
      err "rsync failed for $name"
      rc=1
    }
  done

  if ((rc == 0)); then
    mkdir -p "$(dirname "$stamp")"
    date -Iseconds >"$stamp"
    log "done"
    notify "SSD restore complete" "Restored home from $SSD_ROOT"
  else
    notify critical "SSD restore failed" "One or more entries did not restore"
  fi

  return $rc
}

cmd="${1-}"
[ $# -gt 0 ] && shift

case "$cmd" in
  backup | restore)
    APP="ssd-$cmd"
    "cmd_$cmd" "$@"
    ;;
  help | -h | --help) usage ;;
  "")
    usage >&2
    exit 2
    ;;
  *)
    echo "unknown command: $cmd" >&2
    usage >&2
    exit 2
    ;;
esac
