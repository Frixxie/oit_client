# AGENTS.md

## Build, Lint, and Test
- Build/run: `gleam run`
- Run all tests: `gleam test`
- Run tests in a specific file: `gleam test test/oit_client_test.gleam`
- Format code: `gleam format`
- Check formatting: `gleam format --check src test`
- Download dependencies: `gleam deps download`

## Code Style Guidelines
- Use snake_case for functions and variables
- Use PascalCase for type and module names
- Place all imports at the top of each file
- Prefer explicit type annotations for public functions
- Use pattern matching for control flow and error handling
- Handle errors with `Result` and `Option` types, use `result.try` for chaining
- Use pipe operator (`|>`) for function composition
- Use `decode` module for JSON parsing with field decoders
- Avoid side effects in pure functions
- Keep functions small and focused (single responsibility)
- Document public functions with descriptive comments
- Use `gleam format` before committing

## Project Patterns
- HTTP requests: Use `gleam_httpc` with `request.to()` and `httpc.send()`
- JSON handling: Use `gleam_json` with custom decoders
- Concurrency: Use `gleam_otp` processes and subjects for async operations
- Error handling: Chain operations with `result.try`, handle timeouts appropriately

## Notes
- No Cursor or Copilot rules are present
- CI runs tests and format checks on push/PR to main/master
- Follow Gleam community best practices: https://gleam.run/writing-gleam/
