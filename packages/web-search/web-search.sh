usage="usage: web-search <query> | web-search --read <url>"
# about 5k tokens, so a page or two fits beside the conversation
limit=20000
# some sites turn curl's own user agent away
agent="Mozilla/5.0 (X11; Linux x86_64; rv:140.0) Gecko/20100101 Firefox/140.0"

if [[ $# -eq 0 || $1 == -h || $1 == --help ]]; then
  echo "$usage" >&2
  exit 2
fi

if [[ $1 == --read ]]; then
  if [[ $# -ne 2 ]]; then
    echo "$usage" >&2
    exit 2
  fi
  url=$2
  page=$(mktemp)
  trap 'rm -f "$page"' EXIT

  type=$(curl -fsSL --compressed --max-time 20 --max-filesize 10000000 -A "$agent" -o "$page" -w '%{content_type}' "$url")
  case $type in
    text/html* | application/xhtml*) text=$(w3m -dump -T text/html -O UTF-8 -cols 100 <"$page") ;;
    text/* | application/json* | application/xml*) text=$(<"$page") ;;
    *)
      echo "web-search: $url is ${type:-of no type}, not a page to read" >&2
      exit 1
      ;;
  esac

  # cut here rather than with head, which would fail the pipe
  if ((${#text} > limit)); then
    printf '%s\n\n[cut at %d characters]\n' "${text:0:limit}" "$limit"
  else
    printf '%s\n' "$text"
  fi
  exit
fi

results=$(curl -fsS --get --max-time 20 --data-urlencode "q=$*" --data format=json "$SEARXNG/search" |
  jq -r '.results[:8] | to_entries[] | "\(.key + 1). \(.value.title)\n   \(.value.url)\n   \(.value.content // "" | gsub("\\s+"; " "))\n"')

if [[ -z $results ]]; then
  echo "web-search: nothing found for: $*" >&2
  exit 1
fi
printf '%s\n' "$results"
