{
  config,
  lib,
  pkgs,
  ...
}: let
  feature_name = "ollama";

  enabled = builtins.elem feature_name config.nixos.custom.features.enable;
in {
  hardware.graphics.enable = lib.mkDefault enabled;
  services.ollama = {
    enable = enabled;
    package = pkgs.ollama-vulkan;
    environmentVariables = {
      OLLAMA_IGPU_ENABLE = "1";
      OLLAMA_VULKAN = "1";
      OLLAMA_FLASH_ATTENTION = "0";
      # OLLAMA_CONTEXT_LENGTH = "8192";.
    };
  };

  nixos.custom.features.register = feature_name;
}
