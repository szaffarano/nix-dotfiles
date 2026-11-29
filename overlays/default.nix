{inputs, ...}: {
  additions = final: _:
    import ../pkgs {
      pkgs = final;
      inherit inputs;
    };

  # neovim = inputs.neovim-nightly.overlays.default;

  zig = inputs.zig.overlays.default;

  # cliphist = import ./cliphist;

  # intel-graphics-compiler = import ./intel-graphics-compiler;

  nur = inputs.nur.overlays.default;

  pass-secret-service = import ./pass-secret-service;

  # forgit = import ./forgit;

  # wl-clipboard = import ./wl-clipboard;

  # spotify-player = import ./spotify-player;

  # For every flake input, aliases 'pkgs.inputs.${flake}' to
  # 'inputs.${flake}.packages.${pkgs.stdenv.hostPlatform.system}' or
  # 'inputs.${flake}.legacyPackages.${pkgs.stdenv.hostPlatform.system}'
  #
  # Thanks Misterio77!
  flake-inputs = final: _: {
    inputs =
      builtins.mapAttrs (
        _: flake: let
          legacyPackages = (flake.legacyPackages or {}).${final.stdenv.hostPlatform.system} or {};
          packages = (flake.packages or {}).${final.stdenv.hostPlatform.system} or {};
        in
          if legacyPackages != {}
          then legacyPackages
          else packages
      )
      inputs;
  };
}
