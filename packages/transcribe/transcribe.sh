usage="usage: transcribe [-l language] [--srt] <audio or video file>"
# turbo is large-v3 with 4 decoder layers: near its accuracy at several times the speed
model_name=ggml-large-v3-turbo-q5_0.bin
# beside the llms, so ssd backs it up
models=${WHISPER_MODELS:-$HOME/ai-models/whisper}
model=$models/$model_name
language=auto
format=txt

while [[ $# -gt 0 ]]; do
  case $1 in
    -l | --language)
      language=${2:?$usage}
      shift 2
      ;;
    --srt)
      format=srt
      shift
      ;;
    -h | --help)
      echo "$usage"
      exit
      ;;
    *) break ;;
  esac
done
if [[ $# -ne 1 || ! -f $1 ]]; then
  echo "$usage" >&2
  exit 2
fi

if [[ ! -f $model ]]; then
  echo "transcribe: fetching $model_name (550 MB) once" >&2
  mkdir -p "$models"
  curl -fL --progress-bar -o "$model.part" "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/$model_name"
  mv "$model.part" "$model"
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# whisper reads 16 kHz mono wav only
ffmpeg -loglevel error -nostdin -i "$1" -vn -ar 16000 -ac 1 -c:a pcm_s16le "$work/audio.wav"
# whisper logs every step to stderr; only a failure's log is worth showing
if ! whisper-cli -m "$model" -f "$work/audio.wav" -l "$language" -t "$(nproc)" -np -nt "--output-$format" -of "$work/out" >"$work/log" 2>&1; then
  cat "$work/log" >&2
  exit 1
fi
cat "$work/out.$format"
