# Shared Dev Container Features

- Keep shared tools and VSCode extensions in `src/dev-tools/`.
- Keep languages, application dependencies, service names, and workspace paths in each consuming project.
- Support Debian/Ubuntu containers; do not copy credentials into images or repositories.
- Increment the Feature version for every published change.
- Run Feature tests before publication. Keep all design documents consistent.

- Keep configuration-generation Templates in `templates/`; version Templates independently of Features. Publish them under `nokhysh/devcontainer-templates` to keep collection metadata separate.
