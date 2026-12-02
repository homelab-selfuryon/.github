#!/usr/bin/env bash
# Writes tiers.json, the Renovate preset of platform-kit release waves, from catalog.json (this
# repository's view of the catalog, sent by the catalog's CI as a `catalog/sync` PR).
#
# platform-kit reaches every repository right away, apps of tier-2 two days after a release and
# apps of tier-1 five days after: a broken release meets tier-3 apps first. CI checks that
# tiers.json is what this script writes.
set -euo pipefail
cd "$(dirname "$0")/.."
jq --sort-keys '
  def repos($t): [.apps | to_entries[] | select(.value.tier == $t) | "homelab-selfuryon/\(.key)"] | sort;
  def wave($t; $age): if (repos($t) | length) > 0 then [{
      description: "platform-kit reaches \($t) apps \($age) after a release.",
      matchPackageNames: ["homelab-selfuryon/platform-kit"],
      matchRepositories: repos($t),
      minimumReleaseAge: $age
    }] else [] end;
  {
    "$schema": "https://docs.renovatebot.com/renovate-schema.json",
    description: "Generated from catalog.json by scripts/tiers.sh; do not edit. Release waves of platform-kit by the tier of each app.",
    packageRules: ([{
      description: "platform-kit reaches every repository right away, except the apps of the waves below.",
      matchPackageNames: ["homelab-selfuryon/platform-kit"],
      minimumReleaseAge: null
    }] + wave("tier-2"; "2 days") + wave("tier-1"; "5 days"))
  }' catalog.json >tiers.json
