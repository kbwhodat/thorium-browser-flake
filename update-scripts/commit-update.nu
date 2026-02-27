#!/usr/bin/env -S nix shell nixpkgs#nushell --command nu

use update.nu

def commit_update []: nothing -> nothing {
  let thorium_latest = update generate_sources

  git add -A
  let commit = git commit -m $"auto-update: ($thorium_latest.prev_tag) -> ($thorium_latest.new_tag)" | complete

  if ($commit.exit_code == 1) {
    print $"Latest version is ($thorium_latest.prev_tag), no updates found"
  } else {
    print $"Performed update from ($thorium_latest.prev_tag) -> ($thorium_latest.new_tag)"
    print "Updating flake lockfile"
    nix flake update --commit-lock-file
  }
}

commit_update
