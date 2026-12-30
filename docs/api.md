# API Reference

## Core

- `run_agent(api_key, model, prompt) -> str` — run a single agent turn.
- `dispatch_tool(name, args) -> str` — route a tool call.

## Tools

- `read_file`, `write_file`, `edit_file` — file operations.
- `run_shell`, `safe_run_shell` — shell execution (sandboxed).
- `grep`, `glob` — search.
- `fetch_url`, `search_web` — web.
- `git_status`, `git_diff`, `git_commit` — git.

## Providers

- `deepseek_complete(api_key, model, content) -> str`
- `openai_complete(base_url, api_key, model, content) -> str`

## Memory & Context

- `new_conversation`, `push_message`, `len`, `compact`, `summarize`
- `new_memory`, `store`, `recall`

## Security

- `is_allowed`, `has_permission`, `validate_path`, `validate_url`, `log_action`

## FFI (Rust)

- `rust_add`, `rust_greet`, `rust_http_get`, `rust_http_post`, `rust_hash`
