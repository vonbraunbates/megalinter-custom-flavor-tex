## Updating upstream MegaLinter

The upstream version checker runs weekly and reports available releases in the GitHub Actions job summary. It does not automatically modify the repository or publish releases.

When an update is available:

1. Review the upstream release notes and removed linters.
2. Update `MEGALINTER_VERSION`.
3. Amend `linters.txt` where necessary.
4. Run `make setup`.
5. Review generated changes and restore any repository-specific security hardening.
6. Update `CHANGELOG.md` and `docs/MIGRATION.md` where applicable.
7. Submit a pull request.
8. Validate and publish the new flavour release.

