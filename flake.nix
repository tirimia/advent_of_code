{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };
  };
  outputs = {
    nixpkgs,
    flake-utils,
    rust-overlay,
    ...
  }:
    flake-utils.lib.eachDefaultSystem
    (
      system: let
        overlays = [(import rust-overlay)];
        pkgs = import nixpkgs {
          inherit system overlays;
        };
        languageToDeps = with pkgs; {
          gleam = [gleam erlang_27];
          rust = [
            (rust-bin.selectLatestNightlyWith (toolchain:
              toolchain.default.override {
                extensions = ["rust-src" "rust-analyzer"];
              }))
          ];
          haskell = [ghc haskell-language-server haskellPackages.HUnit];
          emacs = [emacs];
          typescript = [biome bun nodePackages_latest.typescript-language-server];
          golang = [go];
          python = [python3 ruff];
        };
      in {
        formatter = pkgs.alejandra;
        devShells =
          builtins.mapAttrs (
            language: buildInputs:
              pkgs.mkShell {inherit buildInputs;}
          )
          languageToDeps;
      }
    );
}
