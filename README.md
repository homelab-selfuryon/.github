# .github

Organization-wide defaults for [`homelab-selfuryon`](https://github.com/homelab-selfuryon): the org
profile, default community health files, and the shared Renovate preset. Documentation of the whole
system lives in [`meta`](https://github.com/homelab-selfuryon/meta).

| Path                                                          | Purpose                                        |
| ------------------------------------------------------------- | ---------------------------------------------- |
| `profile/README.md`                                           | Shown on the organization page.                |
| `SECURITY.md`, `CONTRIBUTING.md`                              | Defaults for every repository without its own. |
| `.github/ISSUE_TEMPLATE/`, `.github/pull_request_template.md` | Default issue and PR templates.                |
| `default.json`                                                | Renovate preset.                               |

## Renovate preset

Every repository's `.github/renovate.json`:

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["local>homelab-selfuryon/.github"]
}
```

The preset:

- starts from `config:best-practices`;
- pins GitHub Actions and reusable workflows by digest;
- automerges minor, patch and digest updates once the required checks pass; 0.x minors count as
  breaking and wait for a person;
- waits 3 days after a release (`minimumReleaseAge`), except for security fixes, and raises OSV
  vulnerability alerts;
- refreshes `Cargo.lock` weekly;
- proposes Rust (`rust-toolchain.toml` and the Containerfile build image together, as one PR) on
  Mondays after 09:00 UTC only, after the weekly `devenv update` has brought the version into
  `devenv.lock` (rust-overlay);
- writes Conventional Commit messages (`chore(deps): ...`; security fixes `fix(deps): ...`, so
  release-please cuts a patch release of the app).

App repositories add one rule of their own: `platform-kit` updates are `fix(deps)`, so
release-please releases them. The render of what the app deploys changes, and `chore` releases
nothing.

### platform-kit release waves

A platform-kit release does not reach every app at once:

| Apps                            | Get the update           | Merged                                 |
| ------------------------------- | ------------------------ | -------------------------------------- |
| tier-3 and non-app repositories | right away               | by Renovate, when every check is green |
| tier-2                          | 2 days after the release | the same                               |
| tier-1                          | 5 days after the release | the same                               |

- The tiers come from the catalog: its CI sends `catalog.json` (this repository's view: the tier of
  each app) as a `catalog/sync` PR, together with the `tiers.json` that `scripts/tiers.sh` writes
  from it. CI checks that the two match.
- Renovate merges platform-kit updates itself (`platformAutomerge: false`), so it waits for every
  check, not only the required one. An app's `render-diff` job (github-workflows) fails a Renovate
  PR whose update changes what the app deploys: such a PR waits for a person, who reads the diff in
  the job summary.

Custom managers:

- `cue.mod/module.cue`: `"github.com/homelab-selfuryon/<repo>@v0": { v: "vX.Y.Z" }` is looked up in the
  GitHub tags of `homelab-selfuryon/<repo>`.
- `registry/latest.json` is not here: `platform-components` declares its manager itself (it also
  captures the OCI digest; a second manager without it made Renovate try to pin and fail).

Note: the preset is referenced with `local>`, so the Renovate app needs access to this repository.
The workflows and CUE modules of the org are public, so no extra credentials are involved.

## Development

```sh
devenv shell     # renovate, actionlint, zizmor
renovate-config-validator default.json .github/renovate.json
```

Licensed under Apache-2.0.
