# Migration guide

This document describes configuration changes required in repositories consuming the custom MegaLinter TeX flavour.

## Migrating from v1.x to v2.0.0

### Markdown Link Check replaced by Lychee

Upstream MegaLinter has retired `MARKDOWN_MARKDOWN_LINK_CHECK` in favour of `SPELL_LYCHEE`.

#### Required changes

- [ ] Update the custom MegaLinter image reference.
- [ ] Remove `MARKDOWN_MARKDOWN_LINK_CHECK` from explicit linter selections.
- [ ] Add `SPELL_LYCHEE` where explicit linter selections are used.
- [ ] Remove obsolete Markdown Link Check configuration variables.
- [ ] Migrate custom link-checking configuration to Lychee's TOML format, where required.
- [ ] Run MegaLinter and verify link-checking results.

#### MegaLinter configuration

Remove:

```yaml
MARKDOWN_MARKDOWN_LINK_CHECK_CONFIG_FILE: .github/linters/.markdown-link-check.json
```

If a custom Lychee configuration is required, add:

```yaml
SPELL_LYCHEE_CONFIG_FILE: .github/linters/lychee.toml
```

The previous JSON configuration cannot be reused directly. Review and migrate URL exclusions, timeouts, retries and other settings.

#### References

- [MegaLinter removed linters](https://megalinter.io/10.2.0/removed-linters/)
- [MegaLinter Lychee descriptor](https://megalinter.io/10.2.0/descriptors/spell_lychee/)
- [Lychee documentation](https://lychee.cli.rs/)

