{
  coreutils,
  curl,
  jq,
  w3m,
  writeShellApplication,

  searxngOrigin ? "http://127.0.0.1:8192",
}:
writeShellApplication {
  name = "web-search";
  meta.description = "Search the web through searxng, or read a page as text, for the local models";

  runtimeInputs = [
    coreutils
    curl
    jq
    w3m
  ];
  runtimeEnv.SEARXNG = searxngOrigin;

  text = builtins.readFile ./web-search.sh;
}
