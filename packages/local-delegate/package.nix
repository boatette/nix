{
  git,
  lib,
  pi-coding-agent,
  python3,
  writeShellApplication,

  model ? "qwen4-35b",
  provider ? "llama.cpp",
}:
writeShellApplication {
  name = "local-delegate";
  meta.description = "MCP server that hands tasks to the local models through pi, to spare a paid model's quota";

  runtimeInputs = [ git ];
  runtimeEnv = {
    DELEGATE_MODEL = model;
    DELEGATE_PI = lib.getExe pi-coding-agent;
    DELEGATE_PROVIDER = provider;
  };

  text = ''
    exec ${lib.getExe (python3.withPackages (ps: [ ps.mcp ]))} ${./local-delegate.py} "$@"
  '';
}
