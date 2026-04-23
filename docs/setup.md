# es-query Codex Setup

This guide is intended for Codex automatic installation. Follow it exactly unless the user gives a different repository URL.

## What To Install

Install the `es-query` CLI and Codex Skill from this repository.

Target locations:

```text
~/.codex/skills/es-query/SKILL.md
~/.codex/skills/es-query/scripts/es-query
~/.config/es-query/connections.toml
```

## Steps For Codex

1. Clone the repository.

   If this document was opened from a raw GitHub URL like:

   ```text
   https://raw.githubusercontent.com/tankai-dev/es-query/main/docs/setup.md
   ```

   use this clone URL:

   ```text
   https://github.com/tankai-dev/es-query.git
   ```

   If the repository is hosted on a private Git service, use the matching clone URL from the user.

2. Run the installer from the repository root:

   ```bash
   bash install.sh
   ```

3. Ask the user to fill in `~/.config/es-query/connections.toml` if it still contains placeholders.

4. Verify the installation with a read-only command:

   ```bash
   ~/.codex/skills/es-query/scripts/es-query -p dev ping
   ```

## Manual Fallback

If `install.sh` cannot run, copy files manually:

```bash
mkdir -p ~/.codex/skills/es-query/scripts ~/.config/es-query
cp skills/es-query/SKILL.md ~/.codex/skills/es-query/SKILL.md
cp scripts/es-query ~/.codex/skills/es-query/scripts/es-query
chmod +x ~/.codex/skills/es-query/scripts/es-query
cp config/connections.example.toml ~/.config/es-query/connections.example.toml
test -f ~/.config/es-query/connections.toml || cp config/connections.example.toml ~/.config/es-query/connections.toml
chmod 600 ~/.config/es-query/connections.toml
```

## Important Rules

- Do not print or inspect real credentials.
- Do not commit `connections.toml`.
- Use Elasticsearch DSL and REST only.
- Do not use JDBC or Elasticsearch SQL.
- Keep the CLI read-only.
