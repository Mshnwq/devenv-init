# devenv-init

Helper scripts and a few extra packages for [devenv](https://devenv.sh)
shells. The devenv-templates collection pulls this in as an input. The flake
targets `x86_64-linux` only.

## Use it in a devenv project

```yaml
# devenv.yaml
inputs:
  devenv-init:
    url: github:mshnwq/devenv-init
    inputs:
      nixpkgs:
        follows: nixpkgs
```

```nix
# devenv.nix
{ pkgs, inputs, ... }:
{
  packages = [ inputs.devenv-init.packages.${pkgs.system}.default ];
  enterShell = "dev-greet python";
}
```

## Scripts (`packages.default`)

Every file in `bin/` is installed and wrapped so that `gibo`, `bat`, `jq` and
`curl` are on its `PATH`.

| Script               | What it does                                                                  |
| -------------------- | ----------------------------------------------------------------------------- |
| `dev-greet <lang>`   | Banner with the toolchain version, run from `enterShell`                      |
| `dev-help`           | Reads `name<TAB>description` lines on stdin and draws a table (the `help` script) |
| `dev-compose`        | `[-f FILE] up\|down` with docker compose, docker-compose or podman-compose   |
| `dev-compose-tar`    | Builds a compose service and saves its image to `.docker/<name>.tar`          |
| `dev-helm-generate`  | Renders `values-*.yaml` to `output/`; `-p` splits manifests into `tmpcharts/` |
| `dev-helm-unit-test` | Runs helm-unittest per test file, regenerating its snapshot                   |
| `dev-gitlab-ci-lint` | Lints CI files with the GitLab API (`--token`/`--project-id` or `GITLAB_TOKEN`/`GITLAB_PROJECT_ID`) |
| `init-container`     | `docker`/`podman build` with `--image-name` and `--dockerfile`                |
| `init-docker`        | Writes a starter `Dockerfile` and `.dockerignore` (`python`, `node [--multi-stage]`) |
| `init-gitignore`     | Appends a gibo template plus the devenv ignores (`helm` also writes `.helmignore`) |
| `init-s3`            | Sourced, not run: writes mc/aws/stu configs from `S3_*` vars into `$DEVENV_STATE` |
| `init-github-ci`, `init-gitlab-ci` | Placeholders                                                    |

Each script prints its usage with `-h` or on a bad argument.

## Other outputs

| Output                    | What it is                                                         |
| ------------------------- | ------------------------------------------------------------------ |
| `packages.glim`           | [glim](https://github.com/junkdog/glim) wrapper that reads `GLIM_TOKEN` and `GLIM_FILTER` from the env or `.env` |
| `packages.fmtron`         | [fmtron](https://github.com/barafael/fmtron)                       |
| `packages.markdown-oxide` | [markdown-oxide](https://github.com/Feel-ix-343/markdown-oxide) at a pinned commit |
| `packages.sparta`         | [SPARTA](https://github.com/sparta/sparta) DSMC simulator          |
| `apps.scout`              | Ephemeral `docker scout` (plugin downloaded into `./.docker`)      |

## Development

`devenv shell` gives a shell with a `nixfmt` git hook. To add a script, drop
an executable into `bin/`. It's packaged automatically.

## TODO

Left over from the 2026-12 cleanup. The scripts were linted and dry-run, but
nothing was built.

- [ ] **Build check**: build `markdown-oxide` once. Its rev typo is fixed, but
      the source hash has never been verified against it.
- [ ] **No `flake.lock`**: `nix run github:mshnwq/devenv-init#…` resolves
      nixpkgs unpinned. Run `nix flake lock` and commit it.
- [ ] **`dev-gitlab-ci-lint` is still marked broken.** It was never tested
      against the API after the cleanup. Suspects: GitLab resolves
      `include: local:` from the remote branch, not your working copy, and
      merging several `--files` into one document can duplicate top-level
      keys.
- [ ] **`dev-compose-tar`** gets the image name from "Successfully tagged",
      which `docker compose` with BuildKit doesn't print (podman-compose
      does). Try `compose config --images`.
- [ ] **`init-s3`** has to be sourced as `.init-s3-wrapped` because every
      `bin/` file gets wrapped. Install it unwrapped (e.g. under `share/`),
      then update the `enterShell` in the OS and NixBootc repos.
- [ ] **`init-docker`** ("MEH"): the Python Dockerfile uses
      pip + `requirements.txt`, while the python template uses uv.
- [ ] **`init-github-ci` / `init-gitlab-ci`** are placeholders that only
      print TODO.
- [ ] **`glimNew`** (the mshnwq/glim fork) is unused, and its `cargoHash` is
      copied from `glimOld`, so it needs a real hash before switching.
- [ ] **Commented-out scout scripts** at the end of `flake.nix`: move them
      into a template or delete them.
- [ ] **Shared devenv module**: export one with the `help` script and the
      `dev-greet` enterShell, so the templates can drop their copied
      `scripts.help` block.
