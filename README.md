# MegaLinter Custom Flavor: tex

[![Dependabot Updates](https://github.com/vonbraunbates/megalinter-custom-flavor-tex/actions/workflows/dependabot/dependabot-updates/badge.svg)](https://github.com/vonbraunbates/megalinter-custom-flavor-tex/actions/workflows/dependabot/dependabot-updates)

A lightweight [MegaLinter](https://megalinter.io/) custom flavour for LaTeX, technical documentation and research software repositories. It aims to reduce container download time and runner disk usage by selecting only relevant linters.

The flavour is independently maintained by [vonbraunbates](https://github.com/vonbraunbates) and built using the upstream MegaLinter custom flavour builder. The current upstream baseline is MegaLinter 10.2.0.

## Embedded linters

- [ACTION_ACTIONLINT](https://megalinter.io/10.2.0/descriptors/action_actionlint/)
- [ACTION_ZIZMOR](https://megalinter.io/10.2.0/descriptors/action_zizmor/)
- [BASH_SHELLCHECK](https://megalinter.io/10.2.0/descriptors/bash_shellcheck/)
- [COPYPASTE_JSCPD](https://megalinter.io/10.2.0/descriptors/copypaste_jscpd/)
- [LATEX_CHKTEX](https://megalinter.io/10.2.0/descriptors/latex_chktex/)
- [MARKDOWN_MARKDOWNLINT](https://megalinter.io/10.2.0/descriptors/markdown_markdownlint/)
- `MARKDOWN_MARKDOWN_LINK_CHECK` (legacy selection; retired upstream and not operational in MegaLinter 10.2.0. Replacement with Lychee is planned for v2.)
- [REPOSITORY_BETTERLEAKS](https://megalinter.io/10.2.0/descriptors/repository_betterleaks/)
- [REPOSITORY_GIT_DIFF](https://megalinter.io/10.2.0/descriptors/repository_git_diff/)
- [REPOSITORY_SECRETLINT](https://megalinter.io/10.2.0/descriptors/repository_secretlint/)
- [SPELL_CSPELL](https://megalinter.io/10.2.0/descriptors/spell_cspell/)
- [YAML_V8R](https://megalinter.io/10.2.0/descriptors/yaml_v8r/)
- [YAML_YAMLLINT](https://megalinter.io/10.2.0/descriptors/yaml_yamllint/)

The authoritative selection is recorded in [`linters.txt`](linters.txt) and the generated [`megalinter-custom-flavor.yml`](megalinter-custom-flavor.yml). Individual repositories can enable a subset of the available linters and supply their own configuration.

## Quick start

### Existing MegaLinter installation

Replace the MegaLinter action reference in `.github/workflows/mega-linter.yml` with:

```yaml
uses: vonbraunbates/megalinter-custom-flavor-tex@<FULL_COMMIT_SHA>
```

Replace the placeholder with the full Git commit SHA of the intended action release (or reviewed candidate commit for pre-release testing). Check that its `action.yml` references the intended container digest. Review [migration guidance](docs/MIGRATION.md) before changing existing linter settings.

### New installation

Create `.github/workflows/mega-linter.yml`:

```yaml
---
name: MegaLinter
on: # yamllint disable-line rule:truthy
  pull_request:
  workflow_dispatch:

permissions:
  contents: read
  pull-requests: write

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  build:
    name: MegaLinter
    runs-on: ubuntu-24.04
    steps:
      - name: Checkout Code
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1
        with:
          fetch-depth: 0
          persist-credentials: false

      - name: MegaLinter
        id: ml
        uses: vonbraunbates/megalinter-custom-flavor-tex@<FULL_COMMIT_SHA>
        env:
          GITHUB_TOKEN: ${{ github.token }}

      - name: Archive MegaLinter reports
        if: always()
        uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9
        with:
          name: MegaLinter reports
          path: |
            megalinter-reports
            mega-linter.log
```

Create `.mega-linter.yml` in the repository root:

```yaml
---
APPLY_FIXES: none
VALIDATE_ALL_CODEBASE: false
DISABLE_ERRORS: false
SHOW_ELAPSED_TIME: true
GITHUB_COMMENT_REPORTER: true
GITHUB_COMMENT_REPORTER_OVERWRITE_COMMENT: true
GITHUB_STATUS_REPORTER: false
```

The workflow uses `pull-requests: write` for the built-in PR comment reporter. No personal access token is required. Most file-based linters check changed files rather than changed lines; repository-level scanners may have a wider scope.

If your repository restricts permitted actions, allow `vonbraunbates/megalinter-custom-flavor-tex@*` while retaining full-length SHA enforcement. Open a PR to test the workflow, review its report and artifacts, then configure the MegaLinter job as a required status check if desired. Add the `merge_group` trigger if using a merge queue. Fork and Dependabot PRs may have restricted tokens that prevent commenting.

See the [MegaLinter installation guide](https://megalinter.io/10.2.0/install-assisted/) for additional configuration options. Review the known issues before relying on the flavour for security or LaTeX assurance.

### Direct container usage

The container is distributed through GitHub Container Registry (GHCR). For reproducible use, obtain the digest from the selected action commit's `action.yml` and use the corresponding image reference:

```bash
docker pull ghcr.io/vonbraunbates/megalinter-custom-flavor-tex/megalinter-custom-flavor@sha256:<DIGEST>
```

The action commit SHA and container SHA-256 digest are different identifiers. The former identifies the action wrapper; the latter identifies the executable image.

## Maintenance and releases

Upstream updates are reviewed before adoption. The Makefile provides maintenance commands for flavour configuration and image digest verification. Container builds and action releases are separate operations; a documentation-only change does not normally require a new image.

- [Maintainer guide](docs/MAINTAINERS.md): Makefile recipes, regeneration, build and release procedures.
- [Migration guide](docs/MIGRATION.md): downstream configuration changes.
- [Changelog](CHANGELOG.md): release history.
- [Upstream custom flavour documentation](https://megalinter.io/10.2.0/custom-flavors/).

## License

A MegaLinter custom flavor is still MegaLinter: this repository and the Docker image it publishes are covered by the [AGPL-3.0 license](https://github.com/oxsecurity/megalinter/blob/main/LICENSE).

The published image is built from the official MegaLinter image and bundles MegaLinter, whose source is available at [oxsecurity/megalinter](https://github.com/oxsecurity/megalinter).

[![MegaLinter is provided by OX Security](https://raw.githubusercontent.com/oxsecurity/megalinter/main/docs/assets/images/ox-banner.png)](https://www.ox.security/?ref=megalinter)

## Known issues and workarounds

### Betterleaks

#### Git repository ownership

**Problem**

Betterleaks may fail to scan repositories when running within a GitHub Actions Docker container, reporting:

```text
fatal: detected dubious ownership in repository at '/github/workspace'
```

This is an upstream issue affecting Git configuration discovery within Betterleaks subprocesses.

See [Betterleaks issue #120](https://github.com/betterleaks/betterleaks/issues/120).

**Workaround**

Add the following environment variables to the MegaLinter step in the consuming repository's GitHub Actions workflow:

```yaml
env:
  GITHUB_TOKEN: ${{ github.token }}
  GIT_CONFIG_COUNT: "1"
  GIT_CONFIG_KEY_0: safe.directory
  GIT_CONFIG_VALUE_0: /github/workspace
```

This limits the Git ownership exception to the mounted workspace rather than disabling ownership checks globally using a wildcard.

The workaround does not require additional GitHub token permissions or a container rebuild.

Verify that Betterleaks completes its scan without ownership errors or partial-scan warnings. Remove the workaround once an upstream fix has been released and validated.

### Chktex

Pre-release integration testing has identified upstream ChkTeX resource-loading and Betterleaks Git ownership failures. These require successful scan verification before relying on the affected checks. 

### Zizmor

Zizmor has been tested in offline mode only, which excludes network-dependent audits. Link checking is not operational in the current selection; Lychee is planned for v2.
