# es-query

`es-query` is a safe, read-only Elasticsearch query CLI plus a Codex Skill. It uses Elasticsearch REST APIs and Elasticsearch DSL only; it does not use JDBC or Elasticsearch SQL.

## Features

- Read-only commands for `ping`, `license`, `indices`, `aliases`, `mapping`, `get`, `count`, and `search`
- Elasticsearch DSL query execution from JSON files or stdin
- Local profile config in `~/.config/es-query/connections.toml`
- Codex Skill installation into `~/.codex/skills/es-query`
- No real credentials in the repository

## Installation

### Codex Automatic Install Recommended

In Codex, send this message after this repository is pushed:

```text
请按照 https://raw.githubusercontent.com/tankai-dev/es-query/main/docs/setup.md 的指引安装 es-query
```

Codex will follow the setup guide, install the CLI, and configure the Skill.

### Manual Install

```bash
git clone https://github.com/tankai-dev/es-query.git
cd es-query
bash install.sh
```

Then edit:

```text
~/.config/es-query/connections.toml
```

Example:

```toml
[profiles.dev]
url = "http://127.0.0.1:9200"
timeout = 30
verify_ssl = true
username = "elastic"
password_env = "ES_DEV_PASSWORD"
```

Prefer `password_env` or `api_key_env` instead of plaintext secrets.

## Usage

```bash
~/.codex/skills/es-query/scripts/es-query -p dev ping
~/.codex/skills/es-query/scripts/es-query -p dev indices
~/.codex/skills/es-query/scripts/es-query -p dev mapping your_index
~/.codex/skills/es-query/scripts/es-query -p dev search your_index -q query.json
```

Stdin query:

```bash
printf '%s\n' '{"query":{"match_all":{}},"size":5}' \
  | ~/.codex/skills/es-query/scripts/es-query -p dev search your_index -q -
```

## Repository Layout

```text
es-query/
├── config/
│   └── connections.example.toml
├── docs/
│   └── setup.md
├── scripts/
│   └── es-query
├── skills/
│   └── es-query/
│       └── SKILL.md
├── install.sh
└── README.md
```

## Safety

This project intentionally exposes only read operations. Do not add write commands such as index creation, mapping updates, `_bulk`, `_update`, `_delete_by_query`, `_reindex`, or `DELETE`.
