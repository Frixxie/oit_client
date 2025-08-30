# AGENTS.md

## Build, Lint, and Test
- Build/run: `gleam run`
- Run all tests: `gleam test`
- Run tests in a specific file: `gleam test test/oit_client_test.gleam`
- No explicit lint command; use `gleam format` for formatting

## Code Style Guidelines
- Use snake_case for functions and variables
- Use PascalCase for type and module names
- Place all imports at the top of each file
- Prefer explicit type annotations for public functions
- Use pattern matching for control flow and error handling
- Handle errors with `Result` and `Option` types
- Avoid side effects in pure functions
- Keep functions small and focused
- Document public functions with comments
- Format code with `gleam format` before committing

## Notes
- No Cursor or Copilot rules are present
- Follow Gleam community best practices: https://gleam.run/writing-gleam/
