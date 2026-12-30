# Contributing

## Setup

```sh
export PATH="/opt/mise/shims:$HOME/.blood/bin:$PATH"
cd rustcore && cargo build --release && cd ..
blood check && blood test
```

## Rules

- Run `blood check` and `blood test` before committing.
- Add a test for new non-trivial logic.
- Keep FFI surface small; declare symbols in both `extern service` and `ffi.symbols`.
- Commit + push after each task; update Kaneo status to Done.
