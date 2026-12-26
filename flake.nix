{
  description = "Terminal UI for Redis: browse keys, watch them change live, edit safely";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      workspace = (lib.importTOML ./Cargo.toml).workspace.package;
      crate = (lib.importTOML ./crates/app/Cargo.toml).package;

      package =
        { rustPlatform, cacert }:
        rustPlatform.buildRustPackage {
          pname = crate.name;
          inherit (workspace) version;

          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./Cargo.toml
              ./Cargo.lock
              ./crates
              ./site/content/docs
            ];
          };

          cargoLock.lockFile = ./Cargo.lock;

          nativeCheckInputs = [ cacert ];

          meta = {
            inherit (crate) description homepage;
            changelog = "${workspace.repository}/blob/main/CHANGELOG.md";
            license = lib.licenses.mit;
            mainProgram = crate.name;
            platforms = systems;
          };
        };
    in
    {
      packages = forAllSystems (pkgs: rec {
        redis-pane = pkgs.callPackage package { };
        default = redis-pane;
      });

      overlays.default = final: _prev: {
        redis-pane = final.callPackage package { };
      };

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            # Rust version based on rust-toolchain.toml
            pkgs.rustup

            # site/ Node major version based on .nvmrc, pnpm version based on package.json
            pkgs."nodejs_${lib.versions.major (lib.removePrefix "v" (lib.fileContents ./site/.nvmrc))}"
            pkgs.corepack

            # scripts/
            pkgs.python3

            # tests/
            pkgs.cacert
          ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
