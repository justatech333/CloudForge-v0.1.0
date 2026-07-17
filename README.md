# CloudForge

> **Pre-release:** CloudForge milestone 1 is an experimental foundation for trusted operators. It is not yet a hostile multi-tenant sandbox or a production-equivalent replacement for Heroku, Railway, or Coolify.

CloudForge is an open-source, self-hosted Platform-as-a-Service for deploying Dockerized applications to your own server through a clean web dashboard. The first milestone provides account authentication, project management, image-based deployments, Traefik routing, deployment history, persistent build logs, runtime logs, and container lifecycle controls.

> **Milestone status:** functional foundation. It is suitable for local development, evaluation, and extension. Complete the Docker smoke test and review the documented production hardening items before exposing it to a network. The project name is provisional; see [Branding](docs/BRANDING.md).

## Features

- Go + Gin REST API with modular domain, repository, service, HTTP, and infrastructure layers
- JWT authentication through an HttpOnly cookie, with optional Bearer-token support
- Registration switch that defaults to disabled in production
- PostgreSQL persistence and versioned SQL migrations
- User-owned project CRUD with partial updates
- Docker image pull, container create/start/stop/remove, and runtime log retrieval
- Asynchronous deployment records with `queued`, `building`, `succeeded`, and `failed` states
- Application states: `stopped`, `building`, `running`, and `failed`
- AES-256-GCM encryption for project environment variables at rest
- Automatic Traefik labels and custom-domain routing
- Next.js App Router dashboard built with React and Tailwind CSS
- Separate application/control-plane networks, restricted Docker socket proxy, resource limits, log rotation, and non-root API image
- Unit tests, CI, OpenAPI specification, and operational documentation

## Architecture

```mermaid
flowchart LR
    Browser[Next.js dashboard] -->|REST + HttpOnly JWT cookie| API[Go / Gin API]
    API --> Services[Application services]
    Services --> Repositories[Repository interfaces]
    Repositories --> PostgreSQL[(PostgreSQL)]
    Services --> Runtime[Docker runtime adapter]
    Runtime --> Proxy[Docker socket proxy]
    Proxy --> Docker[Docker Engine]
    Traefik[Traefik] --> Proxy
    Traefik --> Apps[Managed application containers]
    Docker --> Apps
```

The backend follows dependency inversion: handlers depend on services, services depend on repository/runtime interfaces, and PostgreSQL/Docker are replaceable adapters. See [Architecture](docs/ARCHITECTURE.md).

## Repository layout

```text
cloudforge/
├── .github/workflows/ci.yml
├── backend/
│   ├── cmd/api/                    # Composition root and HTTP server
│   ├── internal/
│   │   ├── auth/                   # Password hashing and JWT handling
│   │   ├── config/                 # Validated environment configuration
│   │   ├── crypto/                 # Environment encryption
│   │   ├── database/               # PostgreSQL connection pool
│   │   ├── domain/                 # Core models, statuses, errors
│   │   ├── http/                   # Router, handlers, middleware
│   │   ├── platform/docker/        # Docker Engine adapter
│   │   ├── repository/             # Ports and PostgreSQL adapters
│   │   └── service/                # Business/application logic
│   └── migrations/                 # Versioned SQL migrations
├── frontend/
│   ├── app/                        # Next.js routes and layouts
│   ├── components/                 # Reusable dashboard components
│   └── lib/                        # API client and shared types
├── traefik/traefik.yml
├── docs/
├── docker-compose.yml
└── Makefile
```

## Quick start

### Prerequisites

- Linux server or workstation with Docker Engine exposing API v1.51 or newer and Docker Compose v2
- Ports `80`, `443`, `3000`, `8080`, and optionally local-only `8081` available
- A browser that can reach the host

### 1. Configure secrets

Linux/macOS/Git Bash:

```bash
./scripts/bootstrap.sh
```

Windows PowerShell:

```powershell
.\scripts\bootstrap.ps1
```

The script creates an ignored `.env` with a random PostgreSQL password, JWT secret, and AES encryption key. It refuses to overwrite an existing file. Never commit `.env`.

To configure values manually, copy `.env.example` to `.env` and replace every placeholder. For a public deployment, set `APP_ENV=production`, `COOKIE_SECURE=true`, `REGISTRATION_ENABLED=false` after creating the intended accounts, exact HTTPS origins, public dashboard/API domains, `NEXT_PUBLIC_API_URL`, and `TRAEFIK_CERT_RESOLVER=letsencrypt`; then change the ACME email in `traefik/traefik.yml` and run `make prod-up`.

### 2. Start CloudForge

```bash
make up
```

Open:

- Dashboard: `http://localhost:3000` or `http://cloudforge.localhost`
- API: `http://localhost:8080/api/v1`
- Local Traefik dashboard: `http://127.0.0.1:8081` (disable for production)

### 3. Deploy an application

Create a project with a public image such as `nginx:alpine`, set its internal container port to `80`, optionally assign a DNS-resolvable domain, and press **Deploy**. CloudForge will pull the image, persist progress logs, create a constrained container, attach it to the shared network, and expose it through Traefik when a domain is configured.

## Common commands

```bash
make bootstrap  # Generate a safe local .env
make up         # Build and start the local stack
make prod-up    # Start with HTTPS production router overrides
make down       # Stop the stack
make logs       # Follow service logs
make test       # Run tests
make lint       # Run Go vet and ESLint
make build      # Build backend and frontend
make verify     # Run the release verification suite
make package    # Create a source ZIP and SHA-256 file
```

## API

The API base path is `/api/v1`. The browser uses the `cloudforge_access` HttpOnly cookie; external clients may send `Authorization: Bearer <token>`.

| Area | Endpoints |
|---|---|
| Authentication | register, login, logout, current user |
| Projects | create, list, get, patch, delete |
| Runtime | deploy, start, stop, remove container, runtime logs |
| Deployments | history, persisted build logs, and cursor-based log API |
| Health | liveness and readiness |

See [API documentation](docs/API.md) and [OpenAPI](docs/openapi.yaml).

## Security model

CloudForge is secure by default for a single trusted operator: passwords use bcrypt, JWT claims are strictly validated, cookies are HttpOnly/SameSite, CORS uses an exact allowlist, environment values are encrypted before storage, application containers are not launched in privileged mode, and the API reaches Docker through a restricted socket proxy.

Docker control remains a high-privilege capability. Run CloudForge on a dedicated host, do not treat this milestone as a hostile multi-tenant sandbox, and read [Security](SECURITY.md) before production use.

## Current milestone limitations

- Deployments start from prebuilt Docker images; Git clone/buildpack and Dockerfile builds are not implemented yet.
- The deployment worker is in-process. A restart can interrupt active jobs; a durable queue is planned.
- Deployments replace the previous container before starting the new one, so zero-downtime rollout is not yet guaranteed.
- There are no teams, RBAC, registries, volumes, databases-as-a-service, metrics, or autoscaling yet.
- Host-level tenant isolation requires additional controls such as rootless runtimes, dedicated workers, stronger policy enforcement, and network segmentation.

See [Roadmap](docs/ROADMAP.md).

## Documentation

- [Implementation sequence](docs/IMPLEMENTATION.md)
- [Architecture](docs/ARCHITECTURE.md)
- [REST API](docs/API.md)
- [Development](docs/DEVELOPMENT.md)
- [Production deployment](docs/DEPLOYMENT.md)
- [Security policy](SECURITY.md)
- [Contributing](CONTRIBUTING.md)
- [Publishing and releases](docs/RELEASE.md)
- [Validation status](docs/VALIDATION.md)
- [Project name and branding](docs/BRANDING.md)
- [Changelog](CHANGELOG.md)

## GitHub publication

The repository includes the full Apache License 2.0 text, CI, Dependabot, issue and pull-request templates, release packaging scripts, and a tag-driven GitHub release workflow. Before making the repository public:

```powershell
.\scripts\verify-release.ps1
```

or:

```bash
./scripts/verify-release.sh
```

Then perform a real Docker smoke test with `nginx:alpine`, confirm GitHub Actions is green, and verify that `.env` is not staged. With GitHub CLI authenticated, `.\scripts\publish-github.ps1` or `./scripts/publish-github.sh` verifies, commits, creates a private repository, and pushes it. The backend uses the repository-neutral Go module path `cloudforge/backend`; this avoids claiming a GitHub namespace that may not belong to the maintainer. See [Publishing and releases](docs/RELEASE.md).

## Release archives and SHA-256

Run `./scripts/package-release.sh 0.1.0` or `.\scripts\package-release.ps1 -Version 0.1.0` to create a source ZIP and matching `.sha256` file under `dist/`. The checksum verifies archive integrity only; it is not a security audit or proof of authorship. Tagged GitHub releases generate these files automatically.

## License

Apache License 2.0. See [LICENSE](LICENSE).
