{ config, ... }:

let
  model = "qwen3-coder:30b";
  inherit (config.services.ollama) port;
in
{
  services.ollama.enable = true;

  programs.opencode = {
    enable = true;
    settings = {
      model = "ollama/${model}";
      provider.ollama = {
        npm = "@ai-sdk/openai-compatible";
        name = "Ollama";
        options.baseURL = "http://127.0.0.1:${toString port}/v1";
        models.${model}.name = "Qwen3 Coder 30B";
      };
    };
  };
}
