## Generated and maintained configuration

The upstream MegaLinter setup generator is used for initialisation and reviewing upstream configuration changes. It must not be run directly against the maintained repository.

Routine changes to the linter selection are made in `linters.txt` and propagated using `make generate-flavour`.

GitHub Actions workflows, security policies and the digest-pinned container reference are maintained independently. Upstream-generated replacements must be reviewed before adoption.

Regeneration must not weaken existing repository or software supply-chain security controls.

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

## Container images and action releases

The custom flavour comprises two independently versioned artefacts:

- **Container image:** the executable MegaLinter distribution, published to GitHub Container Registry (GHCR).
- **GitHub Action:** the distribution interface, defined in `action.yml`, which references a specific container image.

The GitHub Action does not build the container. It instructs GitHub Actions to retrieve and execute an existing image.

### When to rebuild the container

Where changes do not affect the container, retain the existing digest in `action.yml` and publish the new GitHub Action release if required.


| Change | Rebuild required? |
|---|---|
| Add, remove or replace a linter | Yes |
| Upgrade upstream MegaLinter | Yes |
| Update container dependencies | Yes |
| Address a vulnerability in the container | Yes |
| Modify the flavour build configuration | Yes |
| Modify the builder workflow | If the change affects the resulting image |
| Modify repository security settings | No |
| Update documentation or changelog | No |
| Modify downstream linter configuration | No |
| Update `action.yml` metadata | No |

Documentation-only and other non-container changes do not require rebuilding an existing, validated image.

### Container and action pinning

Two distinct identifiers are used to ensure reproducibility:

- **Git commit SHA:** identifies the version of the GitHub Action.
- **Container SHA-256 digest:** identifies the exact container image executed by the action.

The `action.yml` file must reference the container by its immutable digest, rather than a mutable tag such as `latest`.

Downstream repositories should reference the GitHub Action by its full commit SHA.

### Publishing a new container image

1. Update `MEGALINTER_VERSION` and `linters.txt` as required.
2. Regenerate and review the flavour configuration.
3. Merge the approved changes into `main`.
4. Manually dispatch the container builder workflow from `main`.
5. Verify that the build succeeds and the image is available in GHCR.
6. Retrieve and record the published image digest.
7. Update `action.yml` to reference that digest.
8. Review and merge the updated action configuration.
9. Validate the action in a representative consuming repository.
10. Update the changelog and migration guide where applicable.
11. Publish the immutable GitHub release against the validated commit.

The container must be built before the corresponding GitHub Action release is published. Publishing a GitHub release must not trigger another container build.

### Release traceability

Record the following for each release:

- Custom flavour release version.
- Upstream MegaLinter version.
- Git commit SHA used to build the container.
- Container SHA-256 digest.
- Git commit SHA associated with the GitHub Action release.

The container build commit and the action release commit may differ (see next section). This is expected because the container must exist before its digest can be recorded in `action.yml`.

### Container digest verification

The following recipes require Skopeo but do not require a running Docker engine or Colima VM.

| Recipe | Purpose | When to run |
|---|---|---|
| `make image-digest` | Retrieve the published container digest from GHCR. | After building a new container image, before updating `action.yml`. |
| `make check-image` | Compare the published container digest against the digest pinned in `action.yml`. | After updating `action.yml` and before publishing a GitHub release. |

The verification recipe compares the digest associated with the current versioned container tag against the immutable digest recorded in `action.yml`.

Container tags are mutable, even when GitHub release immutability is enabled. If a container tag is subsequently overwritten, verification will fail even if the original digest-pinned image remains available.

Investigate any mismatch before updating `action.yml`. Never automatically replace a pinned digest with an unverified value.

Digest verification establishes image identity and detects unexpected tag changes; it does not replace functional testing or vulnerability assessment.
