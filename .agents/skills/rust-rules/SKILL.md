---
name: rust-rules
description: Local rust procedures and style rules. Use this when creating or changing rust source files and before completing a PR containing rust source file changes.
user-invocable: true
---
# Rust rules

## Style rules

These are additional style rules which extend de-facto Rust formatting and design standards.

 - Use stable toolchain features only.
 - Ask before adding a dependency. New features of an existing dependency don't need approval.
 - Write unit tests in a private `test` module whenever a test can be written. Purely abstract interfaces don't need tests unless asked.

## Review and checks

Run these after implementing a feature and before opening a PR. Only run these when the feature is complete or changes requested in the PR are implemented or when the user explicitly asks. Report on the results of each step after it is complete. Stop executing the list when a warning or error should be addressed. You may execute `cargo` explicitly or use an appropriate MCP server if available.
 - `cargo check --workspace --all-targets`
 - `cargo clippy --no-deps`
 - `cargo fmt --all`
 - `cargo nextest --workspace --all-targets`
 - `cargo bench --workspace --all-targets`
