{
  description = "Flake that provides Thorium Browser binaries for Linux and macOS.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      nixpkgs,
      ...
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          sources = builtins.fromJSON (builtins.readFile ./sources.json);
        in
        rec {
          thorium-browser-unwrapped = pkgs.callPackage ./thorium-browser-unwrapped.nix {
            inherit (sources.${system}) hash url;
            inherit (sources) version;
          };

          thorium-browser = pkgs.callPackage ./thorium-browser.nix {
            inherit thorium-browser-unwrapped;
          };

          default = thorium-browser;
        }
      );

      apps = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          update = {
            type = "app";
            program = "${pkgs.callPackage ./update-scripts { }}/bin/commit-update.nu";
            meta.description = "Update Thorium sources and flake lock";
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
