usage="usage: ask [-m model] [-t] [-s system] <question>   (stdin, if piped, is added as context)
  -m  a model from the router (default $ASK_MODEL); -l lists them
  -t  let the model think first
  -s  a system prompt"
model=$ASK_MODEL
think=false
system="Answer briefly and plainly, in Australian English. Use Markdown only where it helps."

while getopts "m:ts:lh" opt; do
  case $opt in
    m) model=$OPTARG ;;
    t) think=true ;;
    s) system=$OPTARG ;;
    l)
      curl -fsS "$LLAMA/models" | jq -r '.data[] | select(.source == "preset") | "\(.id)\t\(.status.value)"'
      exit
      ;;
    h)
      echo "$usage"
      exit
      ;;
    *)
      echo "$usage" >&2
      exit 2
      ;;
  esac
done
shift $((OPTIND - 1))

question=$*
context=
[[ -t 0 ]] || context=$(cat)
if [[ -n $context ]]; then
  question=${question:-Explain this.}
  fence=$(printf '\x60%.0s' 1 2 3)
  question=$(printf '%s\n\n%s\n%s\n%s' "$question" "$fence" "$context" "$fence")
fi
if [[ -z $question ]]; then
  echo "$usage" >&2
  exit 2
fi

# qwen's template reads enable_thinking, inkling's reasoning_effort; qwen4's rejects any level but xhigh, high, low and off
request=$(jq -n --arg model "$model" --arg system "$system" --arg question "$question" --argjson think "$think" '{
  model: $model,
  stream: true,
  # a think that loops stops here rather than running on
  max_tokens: 8192,
  messages: [{role: "system", content: $system}, {role: "user", content: $question}],
  chat_template_kwargs: {enable_thinking: $think},
  reasoning_effort: (if $think then "high" else "none" end)
}')

# the thinking goes to stderr, dimmed, so a pipe gets only the answer
curl -fsSN "$LLAMA/v1/chat/completions" -H 'content-type: application/json' -d "$request" |
  while IFS= read -r line; do
    [[ $line == data:* ]] || continue
    data=${line#data: }
    [[ $data == "[DONE]" ]] && break
    reasoning=$(jq -j '.choices[0].delta.reasoning_content // empty' <<<"$data")
    [[ -n $reasoning ]] && printf '\e[2m%s\e[0m' "$reasoning" >&2
    jq -j '.choices[0].delta.content // empty' <<<"$data"
  done
echo
