{
  self,
  inputs,
  lib,
  config,
  ...
}:
let
  inherit (builtins)
    attrNames
    stringLength
    ;
  inherit (lib)
    mkOption # `lib.options` for anything relating to option definitions
    types # `lib.types` for module system types
    ;

  getDefaultPlatform =
    system: if (lib.splitString "-" system |> lib.last) == "linux" then "nixos" else "darwin";

  getPlatformDef =
    platform:
    if platform == "nixos" then
      {
        configKey = "nixosConfigurations";
        builder = inputs.nixpkgs.lib.nixosSystem;
      }
    else
      {
        configKey = "darwinConfigurations";
        builder = inputs.nix-darwin.lib.darwinSystem;
      };

  buildSystemConfig =
    cfg:
    let
      platformDef = getPlatformDef cfg.platform;
      attrs = {
        inherit (cfg) system modules;
        specialArgs = {
          inherit self inputs;
          inherit (cfg) username;
        }
        // cfg.specialArgs;
      };
    in
    {
      ${platformDef.configKey}.${cfg.hostname} = platformDef.builder attrs;
    };
in
{
  options.host = mkOption {
    type = types.submodule {
      options = {
        username = mkOption {
          default = "tkoyasak";
          type = types.str;
        };
        hostname = mkOption {
          type = types.str;
        };
        system = mkOption {
          default = "x86_64-darwin";
          type = types.str;
        };
        platform = mkOption {
          default = getDefaultPlatform config.host.system;
          type = types.enum [
            "nixos"
            "darwin"
          ];
        };
        modules = mkOption {
          default = [ ];
          type = types.listOf types.path;
        };
        specialArgs = mkOption {
          default = { };
          type = types.attrs;
        };
        apps = mkOption {
          default = { };
          type = types.attrsOf (
            types.submodule {
              options = {
                script = mkOption {
                  type = types.str;
                  description = "Shell script to execute";
                };
                description = mkOption {
                  type = types.str;
                  description = "Description shown in help";
                };
              };
            }
          );
        };
      };
    };
  };

  config = rec {
    flake = buildSystemConfig config.host;

    perSystem =
      psArgs@{
        lib,
        pkgs,
        system,
        ...
      }:
      let
        cfg = config.host;
        platformDef = getPlatformDef cfg.platform;

        mkApp = script: description: {
          type = "app";
          program = pkgs.writeShellScript "app" script |> toString;
          meta.description = description;
        };

        appDefs = {
          build = {
            script = ''
              exec nix build --impure -L .#${platformDef.configKey}."${cfg.hostname}".system "$@"
            '';
            description = "Build the system configuration";
          };

          switch = {
            script =
              if cfg.platform == "nixos" then
                ''
                  sudo nixos-rebuild switch --impure --flake .#${cfg.hostname}
                ''
              else
                # Preserve USER/HOME so `builtins.getEnv "USER"` inside the
                # sudo'd nix-darwin evaluation still resolves to the invoking
                # user instead of root.
                #
                # Use the pinned nix-darwin input's darwin-rebuild rather than
                # `nix run nix-darwin` (the registry alias resolves to the
                # latest nix-darwin, which dropped x86_64-darwin and so has no
                # runnable app on this host).
                ''
                  sudo USER="$USER" HOME="$HOME" ${lib.getExe inputs.nix-darwin.packages.${system}.darwin-rebuild} switch --impure --flake .#${cfg.hostname}
                '';
            description = "Activate the system configuration";
          };

          update = {
            script = ''
              exec nix flake update "$@"
            '';
            description = "Update flake.lock";
          };

          fmt = {
            script = ''
              exec nix fmt "$@"
            '';
            description = "Format code";
          };

          check = {
            script = ''
              exec nix flake check --impure --no-build "$@"
            '';
            description = "Run flake checks (eval only, no build)";
          };

          help = {
            script =
              let
                maxNameLength =
                  attrNames (appDefs // cfg.apps) |> map (name: stringLength name) |> lib.foldl' lib.max 0;

                formatCommand =
                  name: def:
                  let
                    padding = lib.replicate (maxNameLength - stringLength name) " " |> lib.concatStrings;
                  in
                  ''echo "  nix run .#${name}${padding}  ${def.description}"'';
              in
              ''
                echo "Available commands:"
                echo ""
                ${lib.concatStringsSep "\n" (lib.mapAttrsToList formatCommand (appDefs // cfg.apps))}
              '';
            description = "Show this help message";
          };
        }
        // cfg.apps;

      in
      {
        checks =
          flake
          |> (f: (f.nixosConfigurations or { }) // (f.darwinConfigurations or { }))
          |> lib.filterAttrs (_: v: v.pkgs.stdenv.hostPlatform.system == system)
          |> lib.mapAttrs (_: v: v.config.system.build.toplevel);

        apps = appDefs |> lib.mapAttrs (name: app: mkApp app.script app.description);

        pre-commit.settings.hooks = {
          # gitleaks is not in git-hooks.nix's built-in hook set; define it inline.
          gitleaks = {
            enable = true;
            name = "gitleaks";
            description = "Detect secrets in staged changes.";
            entry = "${lib.getExe pkgs.gitleaks} git --pre-commit --redact --staged";
            pass_filenames = false;
          };
          treefmt = {
            enable = true;
            package = psArgs.config.treefmt.build.wrapper;
          };
        };

        # `nix develop` (auto-loaded via direnv from .envrc) provides this
        # repo's editing toolchain — kept out of global home.packages so
        # only directories that opt-in see them.
        #
        # Formatters/linters come from treefmt-nix's build outputs so the
        # `programs.<name>.enable = true` config in flake.nix is the single
        # source of truth — adding a tool there exposes it both to
        # `nix run .#fmt` and the editor CLI without duplication.
        # LSPs (not treefmt programs) are listed bare.
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.nil # Nix LSP
            pkgs.nixd # Nix LSP (stronger evaluation, complements nil)
            psArgs.config.treefmt.build.wrapper
          ]
          ++ (lib.attrValues psArgs.config.treefmt.build.programs);
          # Also installs the pre-commit hook into .git/hooks.
          shellHook = psArgs.config.pre-commit.installationScript;
        };
      };
  };
}
