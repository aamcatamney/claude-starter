# Continuous integration

Workflows run on a **self-hosted runner** labelled `self-hosted, linux, X64`.

`ci.yml` picks its runner per event. Pushes to `main` and pull requests from branches in this repository — all of which already require write access — use the self-hosted runner. **Pull requests from forks fall back to `ubuntu-latest`**: a fork PR is untrusted code, and `npm ci` and `dotnet test` would run it on your own machine, on a runner that persists between jobs. Keep that fallback while the repository is public.

## Keeping it fast

- **Pull requests run only the jobs they affect.** A small `changes` job (on `ubuntu-latest`; it runs no repository code) lists the PR's files: client-only changes skip the backend job, backend-only changes skip the frontend job, and Markdown or `docs/` changes skip both. Touching `ci.yml` runs both, and pushes to `main` always run both. Jobs are skipped rather than the workflow, so required status checks still pass.
- **The release builder persists.** `release.yml` uses a named BuildKit builder with `keep-state`, so base images, layers and the Dockerfile's npm and NuGet cache mounts stay on the runner's disk. A fresh builder per run re-downloaded all of it — about five of a seven-minute release. This only pays off on a persistent runner; on `ubuntu-latest`, swap `keep-state` for `cache-from`/`cache-to: type=gha`.
- **Integration tests clone a migrated database.** See [ADR 0004](adr/0004-integration-tests-share-a-container-and-isolate-by-database.md).

BuildKit garbage-collects its own state, but if the runner's disk fills, `docker buildx prune --builder <repo>-release` clears it; the next release rebuilds from scratch.

## Runner requirements

The self-hosted machine needs:

- A .NET 11 SDK reachable by `actions/setup-dotnet` (linux-x64) and Node by `actions/setup-node`
- A running Docker daemon, for Testcontainers and for the release image
- Nothing else — the image targets `linux/amd64`, which is native here, so no QEMU is involved

`template-bootstrap.yml` targets the same runner, which only works while generated repositories can reach it — see [Using this template](../README.md#option-1--use-this-template-button-automatic).

To return to GitHub-hosted runners, set `runs-on: ubuntu-latest` across `.github/workflows/*.yml`.
