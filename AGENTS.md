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

- Write commit messages in Traditional Chinese.
- Use lowercase types and scopes.
- Use imperative verbs in descriptions.
- Do not end descriptions with a period.
- Keep each commit focused on a single logical change.
- Use the affected module or application name as the scope.
- Mark breaking changes with `!`.
- Do not commit credentials, tokens, private keys, or unencrypted secrets.

### Examples

- `feat(niri): 新增視窗切換快捷鍵`
- `fix(fcitx5): 修正輸入法切換問題`
- `theme(noctalia): 啟用動態桌布配色`
- `deps(flake): 更新 nixpkgs 輸入`
- `refactor(home): 拆分應用程式模組`
