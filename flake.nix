{
  description = "Unofficial configuration tool for EGG XM2 and OP1 8k gaming mice";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { withSystem, ... }:
      {
        imports = [ flake-parts.flakeModules.easyOverlay ];

        systems = [
          "aarch64-linux"
          "x86_64-linux"
        ];

        perSystem =
          { config, pkgs, ... }:
          {
            packages = {
              egg-mouse-config = pkgs.callPackage ./package.nix { };
              default = config.packages.egg-mouse-config;
            };

            overlayAttrs = {
              inherit (config.packages) egg-mouse-config;
            };

            devShells.default = pkgs.mkShell {
              inputsFrom = [ config.packages.egg-mouse-config ];
              packages = [ pkgs.git ];
            };
          };

        flake = {
          nixosModules.default =
            {
              config,
              lib,
              pkgs,
              ...
            }:
            let
              cfg = config.programs.egg-mouse-config;
            in
            {
              options.programs.egg-mouse-config = {
                enable = lib.mkEnableOption "the unofficial EGG mouse configuration tool";
                package = lib.mkOption {
                  type = lib.types.package;
                  description = "The egg-mouse-config package to use.";
                  default = withSystem pkgs.stdenv.hostPlatform.system (
                    { config, ... }: config.packages.egg-mouse-config
                  );
                  defaultText = lib.literalExpression "egg-mouse-config.packages.\${pkgs.stdenv.hostPlatform.system}.egg-mouse-config";
                };
              };

              config = lib.mkIf cfg.enable {
                environment.systemPackages = [ cfg.package ];

                # uaccess lets the logged-in user use EGG mice (0x3367).
                services.udev.extraRules =
                  # udev
                  ''
                    SUBSYSTEM=="usb", ATTRS{idVendor}=="3367", MODE="0660", TAG+="uaccess"
                    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3367", MODE="0660", TAG+="uaccess"
                  '';
              };
            };
        };
      }
    );
}
