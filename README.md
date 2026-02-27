# Thorium Browser Flake

Nix flake for Thorium Browser binaries with automated updates.

This flake provides:

- `x86_64-linux` using Thorium AVX2 AppImage
- `x86_64-darwin` using the official Thorium x64 DMG
- `aarch64-darwin` using the official Thorium ARM64 DMG

## Install

Add to your flake inputs:

```nix
inputs = {
  thorium-browser.url = "github:kbwhodat/thorium-browser-flake";
  thorium-browser.inputs.nixpkgs.follows = "nixpkgs";
};
```

Then install from your configuration:

```nix
home.packages = [
  inputs.thorium-browser.packages.${pkgs.system}.default
];
```

## Packages

For each supported system:

- `thorium-browser-unwrapped`
- `thorium-browser`
- `default` (alias of `thorium-browser`)

The main executable is `thorium-browser`.

## Updating

Run locally:

```sh
nix run .#update
```

This does the following:

1. Fetches the latest Thorium Linux release tag from `Alex313031/thorium`
2. Resolves matching macOS assets from `Alex313031/Thorium-MacOS`
3. Updates `sources.json`
4. Commits the version bump
5. Updates `flake.lock` with `--commit-lock-file`

GitHub Actions also runs this daily via `.github/workflows/update.yml`.
