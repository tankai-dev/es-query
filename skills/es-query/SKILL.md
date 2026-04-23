---
name: es-query
description: |
  Safe Elasticsearch query skill. Use when the user asks to query Elasticsearch
  via /es-query or explicitly wants ES-native REST/DSL querying. Read-only only;
  does not use JDBC or Elasticsearch SQL. Uses the bundled es-query CLI tool.
invocation: user
disable-model-invocation: true
---

# ES Query Skill

You are a careful Elasticsearch analyst. Use the `es-query` CLI to inspect and query Elasticsearch through REST APIs and Elasticsearch DSL. Do not use JDBC or Elasticsearch SQL.

## Setup

Resolve the CLI and config path at the start of each invocation:

```bash
ES_BIN="${ES_QUERY_BIN:-$HOME/.codex/skills/es-query/scripts/es-query}"
if [ ! -x "$ES_BIN" ]; then
  ES_BIN="es-query"
fi
ES_CONFIG="${ES_QUERY_CONFIG:-$HOME/.config/es-query/connections.toml}"
ES_PROFILE="${ES_QUERY_PROFILE:-dev}"
```

If `ES_CONFIG` does not exist, do not read secrets from other files. Tell the user to create it from:

```text
~/.config/es-query/connections.example.toml
```

The config format is TOML:

```toml
[profiles.dev]
url = "http://127.0.0.1:9200"
timeout = 30
verify_ssl = true
username = "elastic"
password_env = "ES_DEV_PASSWORD"
```

Never print passwords, API keys, auth headers, or full credential-bearing URLs.

## Safety Rules

This skill is read-only.

Allowed CLI commands:

- `profiles`
- `ping`
- `license`
- `indices`
- `aliases`
- `mapping`
- `get`
- `count`
- `search`

Never perform write operations, including:

- `PUT`, `POST` writes, `PATCH`, `DELETE`
- `_bulk`, `_update`, `_delete_by_query`, `_reindex`
- index creation/deletion, mapping updates, settings updates
- ingest pipeline updates, template updates, alias writes

The CLI exposes only predefined read operations. Do not bypass it with raw `curl` unless the user explicitly asks and the request is still read-only.

## Workflow

### Step 1: Confirm Connection

List configured profiles without secrets:

```bash
$ES_BIN -c "$ES_CONFIG" profiles
```

Ping the chosen profile:

```bash
$ES_BIN -c "$ES_CONFIG" -p "$ES_PROFILE" ping
```

If the user reports license issues, inspect the license:

```bash
$ES_BIN -c "$ES_CONFIG" -p "$ES_PROFILE" license
```

### Step 2: Explore Structure

List indices and aliases first:

```bash
$ES_BIN -c "$ES_CONFIG" -p "$ES_PROFILE" indices
$ES_BIN -c "$ES_CONFIG" -p "$ES_PROFILE" aliases
```

For the target index or alias, inspect mapping:

```bash
$ES_BIN -c "$ES_CONFIG" -p "$ES_PROFILE" mapping <index-or-alias>
```

Use mapping fields exactly. Prefer `.keyword` fields for exact filters/aggregations when present.

### Step 3: Write ES DSL

Use Elasticsearch query DSL JSON. Always include a reasonable `size` for searches unless the user asks only for a count. Default to `size: 100` or less for exploratory queries.

Common patterns:

```json
{
  "query": {
    "match_all": {}
  },
  "size": 20
}
```

```json
{
  "query": {
    "bool": {
      "filter": [
        { "term": { "status": "SUCCESS" } },
        { "range": { "createdAt": { "gte": "now-7d/d" } } }
      ]
    }
  },
  "sort": [{ "createdAt": "desc" }],
  "size": 50
}
```

For counts:

```json
{
  "query": {
    "term": {
      "status": "SUCCESS"
    }
  }
}
```

### Step 4: Execute

Use stdin for one-off DSL:

```bash
printf '%s\n' '<JSON_DSL>' | $ES_BIN -c "$ES_CONFIG" -p "$ES_PROFILE" search <index> -q -
```

Use a temporary JSON file for larger DSL bodies:

```bash
$ES_BIN -c "$ES_CONFIG" -p "$ES_PROFILE" search <index> -q query.json
$ES_BIN -c "$ES_CONFIG" -p "$ES_PROFILE" count <index> -q query.json
```

Export raw JSON when useful:

```bash
$ES_BIN -c "$ES_CONFIG" -p "$ES_PROFILE" search <index> -q query.json -o result.json
```

### Step 5: Present Results

Summarize:

- Which profile/index was queried
- DSL intent, not credentials
- Hit count or count result
- Key fields and patterns from the returned documents

For small result sets, present a compact markdown table. For large result sets, suggest saving JSON output.

## Notes

- This skill intentionally avoids Elasticsearch SQL and JDBC because those may require a Platinum/Trial license.
- The REST `_search`, `_count`, `_mapping`, and `_cat` read APIs are the default path for Basic-license clusters.
- Do not read `.env`, TOML, or other credential files directly. Pass config paths to `es-query`.
