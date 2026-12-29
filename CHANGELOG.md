# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

### Changed

### Deprecated

### Removed

### Fixed

### Security

## [2.0.0] — YYYY-MM-DD

### Added

- `SPELL_LYCHEE` for link validation.

### Changed

- Replaced Markdown Link Check with Lychee to improve link-checking performance.

### Removed

- `MARKDOWN_MARKDOWN_LINK_CHECK`, retired in upstream MegaLinter.

### Migration

Consuming repositories must update their MegaLinter configuration and migrate any Markdown Link Check configuration to Lychee.

See [Migration guide](docs/MIGRATION.md).

## [1.0.0] — YYYY-MM-DD

### Added

- Initial custom MegaLinter TeX flavour.
- Selected linters for LaTeX, shell scripts, documentation, configuration files, GitHub Actions and repository security.
- Automated container build and publication workflows.

