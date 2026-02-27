# To invoke generate_sources directly, enter nushell and run:
# use update.nu
# update generate_sources

def get_latest_release [repo: string]: nothing -> record {
  try {
    http get $"https://api.github.com/repos/($repo)/releases/latest"
  } catch { |err|
    error make { msg: $"Failed to fetch latest release for ($repo): ($err.msg)" }
  }
}

def get_release_by_tag [repo: string, tag: string]: nothing -> record {
  try {
    http get $"https://api.github.com/repos/($repo)/releases/tags/($tag)"
  } catch { |err|
    error make { msg: $"Failed to fetch release tag ($tag) for ($repo): ($err.msg)" }
  }
}

def get_asset [release: record, asset_name: string]: nothing -> record {
  let matches = ($release.assets | where name == $asset_name)
  if ($matches | is-empty) {
    error make { msg: $"Asset not found in release ($release.tag_name): ($asset_name)" }
  }
  $matches | first
}

def hex_to_sri [hex_hash: string]: nothing -> string {
  nix hash to-sri --type sha256 $hex_hash | str trim
}

def hash_from_asset [asset: record]: nothing -> string {
  let digest = ($asset | get digest? | default "")

  if ($digest | str starts-with "sha256:") {
    let hex_hash = ($digest | str replace "sha256:" "")
    return (hex_to_sri $hex_hash)
  }

  (
    nix store prefetch-file --hash-type sha256 --json $asset.browser_download_url
    | from json
    | get hash
  )
}

export def generate_sources []: nothing -> record {
  let linux_release = get_latest_release "Alex313031/thorium"
  let tag = $linux_release.tag_name
  let prev_sources: record = open ./sources.json

  if $tag == $prev_sources.version {
    return {
      prev_tag: $tag
      new_tag: $tag
    }
  }

  let mac_release = get_release_by_tag "Alex313031/Thorium-MacOS" $tag

  let linux_asset = get_asset $linux_release $"Thorium_Browser_($tag | str replace "M" "")_AVX2.AppImage"
  let darwin_x86_asset = get_asset $mac_release "Thorium_MacOS_x64.dmg"
  let darwin_arm_asset = get_asset $mac_release "Thorium_MacOS_ARM64.dmg"

  let sources = {
    version: $tag
  }
    | upsert "x86_64-linux" {
      url: $linux_asset.browser_download_url
      hash: (hash_from_asset $linux_asset)
    }
    | upsert "x86_64-darwin" {
      url: $darwin_x86_asset.browser_download_url
      hash: (hash_from_asset $darwin_x86_asset)
    }
    | upsert "aarch64-darwin" {
      url: $darwin_arm_asset.browser_download_url
      hash: (hash_from_asset $darwin_arm_asset)
    }

  $sources | to json --indent 2 | save --force "sources.json"

  {
    prev_tag: $prev_sources.version
    new_tag: $tag
  }
}
