{
  coreutils,
  curl,
  jq,
  writeShellApplication,

  llamaOrigin ? "http://127.0.0.1:9931",
  model ? "qwen3.6-35b",
}:
writeShellApplication {
  name = "ask";
  meta.description = "Ask the local models a question from the shell, with anything piped in as context";

  runtimeInputs = [
    coreutils
    curl
    jq
  ];
  runtimeEnv = {
    ASK_MODEL = model;
    LLAMA = llamaOrigin;
  };

  text = builtins.readFile ./ask.sh;
}
