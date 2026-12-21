{
  description = "Launch Whatsapp Web in ungoogled-chromium";

  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };
  };

  outputs = { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;

      systems = [
          "x86_64-linux"
          "aarch64-linux"
          "x86_64-darwin"
          "aarch64-darwin"
      ];

      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      cargoToml = fromTOML (builtins.readFile ./Cargo.toml);

      # Shared by the NixOS and home-manager modules; only the install target differs.
      mkModule = packagesOption: { config, lib, pkgs, ... }:
        let
          cfg = config.programs.whatsapp-launcher;
        in {
          options.programs.whatsapp-launcher = {
            enable = lib.mkEnableOption "Open WhatsApp Web with ungoogled-chromium in a dedicated profile)";
          };

          config = lib.mkIf cfg.enable (lib.setAttrByPath packagesOption [
            self.packages.${pkgs.stdenv.hostPlatform.system}.default
          ]);
        };
    in {
        packages = forAllSystems (pkgs:
          let
            whatsapp-launcher = pkgs.rustPlatform.buildRustPackage {
              pname = cargoToml.package.name;
              version = cargoToml.package.version;

              # Only what the build needs, so editing docs/devenv files doesn't trigger rebuilds.
              src = pkgs.lib.fileset.toSource {
                root = ./.;
                fileset = pkgs.lib.fileset.unions [ ./Cargo.toml ./Cargo.lock ./src ./assets ];
              };

              cargoLock.lockFile = ./Cargo.lock;

              nativeBuildInputs = with pkgs; [
                makeWrapper
                copyDesktopItems
              ];

              desktopItems = [
                (pkgs.makeDesktopItem {
                  name = cargoToml.package.name;
                  desktopName = "WhatsApp";
                  comment = "The dawn of messaging";
                  exec = "/@out@/bin/${cargoToml.package.name}";
                  icon = "/@out@/assets/${cargoToml.package.name}.ico";
                  terminal = false;
                  startupNotify = true;
                  type = "Application";
                  categories = [ "Network" ];
                })
              ];

              postInstall = ''
                mkdir -p $out/assets
                cp ./assets/whatsapp.ico "$out/assets/${cargoToml.package.name}.ico"
              '';

              postFixup = ''
                chmod u+w "$out/share/applications/${cargoToml.package.name}.desktop"
                substituteInPlace "$out/share/applications/${cargoToml.package.name}.desktop" --replace-fail "/@out@" "$out"
                chmod u-w "$out/share/applications/${cargoToml.package.name}.desktop"
                wrapProgram "$out/bin/${cargoToml.package.name}" --set CHROMIUM_BIN "${lib.getExe pkgs.ungoogled-chromium}"
              '';

              meta = {
                description = cargoToml.package.description;
                homepage = cargoToml.package.repository;
                mainProgram = cargoToml.package.name;
                platforms = pkgs.lib.platforms.unix;
              };
            };
          in {
            inherit whatsapp-launcher;
            default = whatsapp-launcher;
          }
        );

        # for nix run
        apps = forAllSystems (pkgs: {
          default = {
            type = "app";
            program = pkgs.lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.default;
          };
        });

        nixosModules.default = mkModule [ "environment" "systemPackages" ];

        homeManagerModules.default = mkModule [ "home" "packages" ];
    };
}
