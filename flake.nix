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
    self,
    nixpkgs,
    flake-utils,
    rust-overlay,
  }:
    flake-utils.lib.eachDefaultSystem
    (
      system: let
        overlays = [(import rust-overlay)];
        pkgs = import nixpkgs {
          inherit system overlays;
        };
        src_contents = builtins.readDir ./src;
        src_directories = pkgs.lib.attrsets.filterAttrs (k: v: v == "directory") src_contents;
        language_directories = builtins.attrNames src_directories;
        languages = builtins.listToAttrs (map (name: {
            inherit name;
            value = import ./src/${name} pkgs;
          })
          language_directories);
      in {
        formatter = pkgs.alejandra;
        devShells =
          builtins.mapAttrs (
            language: config:
              pkgs.mkShell {
                buildInputs = config.packages;
                shellHook = ''
                  export PS1='${config.prompt_prefix}:\w$ \e[m'
                  cd src/${language}
                  ${config.shellHookExtra or ""}
                '';
              }
          )
          languages;
      }
    );
}
