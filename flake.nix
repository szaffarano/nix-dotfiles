{
  description = "Sebas's NixOS configurations";

  nixConfig = {
    extra-substituters = [
      "https://hyprland.cachix.org"
      "https://nix-community.cachix.org"
      "https://szaffarano.cachix.org"
    ];

    extra-trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "szaffarano.cachix.org-1:T4qYO8SxoCddCRetQDQFUDc+tuBZyL7HuGcisMj4wiM="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    hardware.url = "github:nixos/nixos-hardware";

    wofi-tools = {
      url = "github:szaffarano/wofi-power-menu";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.rust-overlay.follows = "rust-overlay";
    };

    org-mcp-server = {
      url = "github:szaffarano/org-mcp-server";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.rust-overlay.follows = "rust-overlay";
    };

    rofi-tools = {
      url = "github:szaffarano/rofi-tools";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    temporis = {
      url = "github:reciperium/temporis";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    zig.url = "github:mitchellh/zig-overlay";

    neovim-nightly = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland-contrib = {
      url = "github:hyprwm/contrib";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur.url = "github:nix-community/NUR";

    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix.url = "github:Mic92/sops-nix";

    nix-colors.url = "github:misterio77/nix-colors";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pre-commit-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-nightly = {
      url = "github:nix-community/flake-firefox-nightly";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    treefmt-nix,
    ...
  } @ inputs: let
    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];

    inherit (self) outputs;
    inherit (nixpkgs) lib;

    localLib = import ./lib inputs;

    flakeRoot = self;
    specialArgs = {
      inherit
        inputs
        outputs
        localLib
        flakeRoot
        ;
    };

    forEachSystem = f:
      lib.genAttrs systems (
        system:
          f (
            import nixpkgs {
              inherit system;
            }
          )
      );

    # Evaluation needs no build, so one system is enough for all hosts.
    evalPkgs = import nixpkgs {system = "x86_64-linux";};
    # Evaluate every machine so a broken host fails before switch time.
    # Reading the derivation path evaluates the whole system configuration.
    hostChecks =
      lib.mapAttrs' (
        name: host: {
          name = "check-${name}";
          value = evalPkgs.runCommand "check-${name}" {} "echo ${builtins.unsafeDiscardStringContext host.config.system.build.toplevel.drvPath} > $out";
        }
      )
      self.nixosConfigurations;

    treefmtEval = forEachSystem (pkgs: treefmt-nix.lib.evalModule pkgs ./treefmt.nix);
  in {
    overlays = import ./overlays {inherit inputs outputs;};

    packages = forEachSystem (pkgs: import ./pkgs {inherit pkgs inputs;});

    devShells = forEachSystem (pkgs: import ./shell.nix {inherit pkgs inputs outputs;});

    formatter = forEachSystem (pkgs: treefmtEval.${pkgs.stdenv.hostPlatform.system}.config.build.wrapper);

    nixosConfigurations = {
      bock = nixpkgs.lib.nixosSystem {
        modules = ["${self}/system/bock"];
        inherit specialArgs;
      };

      weisse = nixpkgs.lib.nixosSystem {
        modules = ["${self}/system/weisse"];
        inherit specialArgs;
      };

      sutil = nixpkgs.lib.nixosSystem {
        modules = ["${self}/system/sutil"];
        inherit specialArgs;
      };

      carbon = nixpkgs.lib.nixosSystem {
        modules = ["${self}/system/carbon"];
        inherit specialArgs;
      };

      pilsen = nixpkgs.lib.nixosSystem {
        modules = ["${self}/system/pilsen"];
        inherit specialArgs;
      };
    };

    checks = forEachSystem (pkgs:
      hostChecks
      // {
        pre-commit-check = inputs.pre-commit-hooks.lib.${pkgs.stdenv.hostPlatform.system}.run {
          src = self;
          hooks = {
            alejandra.enable = true;
            deadnix.enable = true;
            detect-private-keys.enable = true;
            end-of-file-fixer.enable = true;
            mixed-line-endings.enable = true;
            pyright.enable = true;
            ruff.enable = true;
            ruff-format.enable = true;
            rumdl.enable = true;
            shfmt.enable = true;
            statix.enable = true;
            stylua.enable = true;
            taplo.enable = true;
            trim-trailing-whitespace.enable = true;
          };
        };
      });
  };
}
