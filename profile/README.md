<img alt="homelab-selfuryon: a small company's Kubernetes platform, built in public. Release, deploy, GitOps, security and dev environments by default." src="https://raw.githubusercontent.com/homelab-selfuryon/meta/main/diagrams/org-banner-dark.png">

A worked example of how a small company's **platform team** runs Kubernetes with **CUE** and secure
defaults, and how product teams (Rust only) ship onto it without an internal developer portal and
without Helm charts of their own. Everything is public and runs on a single-node homelab cluster: the
point is the shape of the system, not the scale.

**Start with [`meta`](https://github.com/homelab-selfuryon/meta)**: the delivery flow, the decisions
(with the options we rejected) and the security baseline.

## Highlights

- **One file per app.** A team writes Rust and one `deploy.cue`; the platform renders the rest.
- **Pull only.** CI builds, signs (cosign keyless) and publishes OCI artifacts; the cluster pulls
  them by digest. No CI job holds cluster credentials.
- **A lockfile per cluster.** Every chart and image is pinned by digest in the cluster's
  `pins.json`, promoted by pull request; admission allows only the platform images of the render.
- **Least privilege, generated.** Each platform component declares the cluster-scoped objects it
  may create; its Flux RBAC and a Kyverno policy come from that list. Argo CD acts as each team.
- **Identity instead of secrets.** Secrets are files from OpenBao, read with the pod's own
  ServiceAccount; cross-repository pull requests use octo-sts, not personal access tokens.
- **Everything as code.** Teams and apps are declared once in a catalog; GitHub and OpenBao are
  OpenTofu; every repository has a devenv shell.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/homelab-selfuryon/meta/main/diagrams/delivery-dark.png">
  <img alt="App repositories and platform-components publish signed OCI artifacts and open PRs to gitops with new digests; the cluster pulls: Flux applies the platform sets and the Argo CD Applications, Argo CD syncs team apps as the team, Kyverno guards admission." src="https://raw.githubusercontent.com/homelab-selfuryon/meta/main/diagrams/delivery-light.png">
</picture>

## Repositories

| Repository                                                                        | What it is                                                                           |
| --------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| [`meta`](https://github.com/homelab-selfuryon/meta)                               | **Start here.** How the org fits together, delivery flow, decisions, security.       |
| [`platform-components`](https://github.com/homelab-selfuryon/platform-components) | Clusters and platform components in CUE, released as signed OCI artifacts.           |
| [`gitops`](https://github.com/homelab-selfuryon/gitops)                           | What runs where: digests per cluster and environment.                                |
| [`platform-kit`](https://github.com/homelab-selfuryon/platform-kit)               | The paved road: the CUE `#App` module and the devenv layers.                         |
| [`github-workflows`](https://github.com/homelab-selfuryon/github-workflows)       | Reusable workflows: build, sign, render, publish, promote.                           |
| [`catalog`](https://github.com/homelab-selfuryon/catalog)                         | Teams and apps declared once; each repository that needs them gets its view as a PR. |
| [`platform-terraform`](https://github.com/homelab-selfuryon/platform-terraform)   | OpenTofu for the GitHub org and OpenBao.                                             |
| [`.github`](https://github.com/homelab-selfuryon/.github)                         | This profile, community health files, the shared Renovate preset.                    |
| [`rust-app-template`](https://github.com/homelab-selfuryon/rust-app-template)     | Template for a new Rust app.                                                         |
| [`notes-api`](https://github.com/homelab-selfuryon/notes-api)                     | Example app: notes REST API on Postgres.                                             |
| [`notes-stats`](https://github.com/homelab-selfuryon/notes-stats)                 | Example app: calls `notes-api` with a projected ServiceAccount token, no shared key. |

## Contributing

Issues and pull requests are welcome; see [CONTRIBUTING](https://github.com/homelab-selfuryon/.github/blob/main/CONTRIBUTING.md).
To report a vulnerability, follow [SECURITY](https://github.com/homelab-selfuryon/.github/blob/main/SECURITY.md).
