## Git Commit Conventions

All commit messages must follow the following format:

`<type>(<scope>): <description>`

### Allowed Types

- `init`: Initialize the project.
- `feat`: Introduce a new feature.
- `fix`: Fix an existing issue.
- `style`: Change code formatting without affecting behavior.
- `theme`: Modify visual appearance or theming.
- `refactor`: Restructure existing configuration.
- `perf`: Improve performance.
- `docs`: Update documentation.
- `chore`: Perform routine maintenance.
- `build`: Modify the build system.
- `deps`: Update dependencies.
- `revert`: Revert a previous change.
- `remove`: Remove features or packages.
- `security`: Improve system security.

### Rules

- Write commit messages in English.
- Use lowercase types and scopes.
- Use imperative verbs in descriptions.
- Do not end descriptions with a period.
- Keep each commit focused on a single logical change.
- Use the affected module or application name as the scope.
- Mark breaking changes with `!`.
- Do not commit credentials, tokens, private keys, or unencrypted secrets.

### Examples

- `feat(niri): add window navigation keybindings`
- `fix(fcitx5): resolve input method switching issue`
- `theme(noctalia): enable dynamic wallpaper colors`
- `deps(flake): update nixpkgs inputs`
- `refactor(home): split application modules`