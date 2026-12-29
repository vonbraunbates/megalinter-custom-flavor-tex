# Maintainer guide

## Prerequisites

- Git
- GNU Make
- Node.js and npm
- GitHub CLI (optional)
- Docker (for local container validation)

## Sources of truth

- `linters.txt`: selected MegaLinter linters.
- `Makefile`: maintenance recipes and upstream MegaLinter version.
- `CHANGELOG.md`: release history.
- `docs/MIGRATION.md`: downstream configuration changes.

Generated flavour configuration should remain consistent with `linters.txt`.

## Makefile recipes

| Recipe | Purpose |
|---|---|
| `make setup` | Regenerate the custom MegaLinter flavour configuration. |
| `make list-linters` | Display the effective linter selection. |

## Updating the flavour

1. Review the upstream MegaLinter release notes and removed-linters documentation.
2. Check the compatibility of all entries in `linters.txt`.
3. Update the upstream MegaLinter version where required.
4. Modify `linters.txt` to add, remove or replace linters.
5. Run `make list-linters` to verify the selection.
6. Run `make setup` to regenerate the flavour.
7. Review generated changes, particularly workflow permissions and dependency pins.
8. Update `CHANGELOG.md`.
9. Document any downstream configuration changes in `docs/MIGRATION.md`.
10. Raise a pull request and verify the container build.
11. Test the resulting image in a representative consuming repository.
12. Publish the release.

## Release assurance

Before publishing, verify:

- The image contains the intended linters.
- Deprecated linters have been removed.
- GitHub Actions dependencies are pinned to full commit SHAs.
- Workflow permissions follow least privilege.
- PR reporting and artifact uploads work.
- No unintended files or credentials are included.
- Image size and execution time remain proportionate.

Record the upstream MegaLinter version and published container digest in the release notes.

