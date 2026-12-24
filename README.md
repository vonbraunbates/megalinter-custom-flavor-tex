# megalinter-custom-flavor-tex

A custom Megalinter flavour for latex linting, containing:
- All latex linters
- Spell checking
- Repository security linters where proportionate
- Markdown and link checking to support documentation

This minimises the size of the Docker image required to run Megalinter.  The advantage of this over including the `chktex` linter as a single action is that this flavour also provides checks for the ecosystem required to host tex files on github with "good enough" security practices.

