{ config, pkgs, ... }:

let
  contextLength = 16384;
  modelLimits = {
    context = contextLength;
    output = 4096;
  };
  inherit (config.services.ollama) port;
in
{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    environmentVariables.OLLAMA_CONTEXT_LENGTH = toString contextLength;
  };

  programs.opencode = {
    enable = true;
    settings = {
      model = "ollama/gpt-oss:20b";
      # Keep inference on Ollama if the configured model is unavailable at startup.
      policies = [
        {
          action = "provider.use";
          resource = "*";
          effect = "deny";
        }
        {
          action = "provider.use";
          resource = "ollama";
          effect = "allow";
        }
      ];
      # Give the local model direct tool calls instead of Code Mode's JavaScript catalog.
      permissions = [
        {
          action = "execute";
          resource = "*";
          effect = "deny";
        }
      ];
      providers.ollama = {
        settings = {
          baseURL = "http://127.0.0.1:${toString port}/v1";
          # Prefilling the tool definitions on CPU can exceed the five-minute default.
          headerTimeout = 600000;
        };
        models."gpt-oss:20b" = {
          name = "GPT-OSS 20B";
          limit = modelLimits;
        };
        models."qwen3.5:27b" = {
          name = "Qwen3.5 27B Instruct";
        };
      };
    };
  };
}
