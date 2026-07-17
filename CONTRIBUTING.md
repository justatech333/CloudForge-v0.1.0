# Contributing to CloudForge

Thank you for improving CloudForge.

## Workflow

1. Open an issue or discussion for substantial behavior/architecture changes.
2. Create a focused branch and keep commits reviewable.
3. Add tests for new service behavior, validation, security boundaries, and adapters where practical.
4. Update OpenAPI and documentation when behavior changes.
5. Run `make test`, `make lint`, and `make build` before opening a pull request; run `make verify` before a release.
6. Explain security and migration implications in the pull request description.

## Design expectations

- Preserve dependency direction: domain and services must not depend on Gin, pgx, or Docker SDK types.
- Keep interfaces narrow and owned by their consumers.
- Avoid exposing secrets in logs, API responses, test fixtures, or screenshots.
- Prefer explicit code over hidden framework behavior in security-sensitive paths.
- Include reversible SQL migrations and avoid rewriting released migrations.
- Keep UI components accessible and usable without relying on color alone.

## Commit and pull request scope

A pull request should solve one coherent problem. Generated artifacts, vendored dependencies, `.next`, and `node_modules` must not be committed.

## Responsible disclosure

Do not report suspected vulnerabilities in a public issue. Follow [SECURITY.md](SECURITY.md) and use GitHub private security advisories after the repository is published.
