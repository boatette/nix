unit=record-region
directory="$HOME/Videos/Recordings"

if systemctl --user --quiet is-active "$unit"; then
  systemctl --user stop "$unit"
  notify-send --app-name "Screen recorder" "Recording saved" "$directory"
  exit
fi

# escape leaves without recording
region=$(slurp -f '%wx%h+%x+%y') || exit 0

mkdir -p "$directory"

# a unit, so the next press can find it; the recorder finishes the file on an interrupt
systemd-run --user --quiet --collect --unit "$unit" --property KillSignal=SIGINT \
  "$(command -v gpu-screen-recorder)" \
  -w region -region "$region" \
  -f 60 -k h264 -q very_high -cr limited \
  -a default_output -ac opus \
  -o "$directory/$(date +%Y-%m-%d_%H-%M-%S).mp4"
