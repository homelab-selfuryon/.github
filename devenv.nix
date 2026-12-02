# Shared base (hooks, treefmt, actionlint, zizmor, shellcheck, jq) comes from platform-kit.
{ pkgs, ... }:
{
  packages = [ pkgs.renovate ];

  # Generated: catalog.json by the `catalog` repository, tiers.json by scripts/tiers.sh from it.
  # Kept byte for byte as written, so CI can compare tiers.json with a fresh run.
  treefmt.config.programs.prettier.excludes = [
    "catalog.json"
    "tiers.json"
  ];
}
