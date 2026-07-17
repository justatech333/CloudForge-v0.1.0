# Security policy

## Supported versions

The project is currently pre-1.0. Security fixes target the latest commit on the main branch until tagged releases and a formal support window are introduced.

## Reporting a vulnerability

Do not open a public issue for a suspected vulnerability. Use GitHub private security advisories after the repository is published, or contact the maintainers through a private address explicitly listed in the repository metadata. Include impact, affected component, reproduction steps, and any suggested mitigation. Do not include real secrets or third-party data.

## Security guarantees in milestone 1

- Passwords are bcrypt-hashed and never returned by the API.
- JWT validation pins the signing algorithm and validates issuer, audience, subject, expiration, issued-at, and not-before claims.
- Browser JWTs are HttpOnly and SameSite cookies; Secure cookies are enabled by configuration for HTTPS.
- Authentication endpoints are rate-limited, and registration defaults to disabled in production.
- CORS uses exact origins and credentials are never paired with a wildcard origin.
- Project ownership is enforced in repository queries.
- Environment values are encrypted with AES-256-GCM before persistence.
- Application containers do not receive privileged mode, host namespaces, or host bind mounts through the current project model.
- CPU, memory, PID, restart, init, no-new-privileges, and log-rotation controls are applied.
- Docker access is routed through a restricted socket proxy in Compose.
- Managed application containers are separated from the PostgreSQL/API control-plane network.
- Public API errors avoid leaking internal details.

## Non-guarantees

CloudForge milestone 1 is not a hostile multi-tenant sandbox. Docker control is a privileged capability; untrusted image execution can exploit kernel/runtime vulnerabilities or abuse network access. The socket proxy is defense in depth, not an authorization system. Use a dedicated host and do not grant accounts to mutually hostile tenants.

The current in-process job runner is not durable, JWTs have no revocation list, and there is no image signature policy, malware scanning, egress firewall, per-tenant VM boundary, or complete audit trail yet.

## Operator checklist

- Set unique high-entropy secrets and never commit `.env`.
- Use HTTPS, `COOKIE_SECURE=true`, and exact allowed origins.
- Keep Docker, the host kernel, PostgreSQL, Traefik, Go dependencies, and Node dependencies patched.
- Keep the Docker proxy and PostgreSQL on private networks.
- Disable or protect administrative dashboards.
- Back up PostgreSQL and the environment-encryption key separately.
- Restrict who can register; add invitation/SSO controls before public exposure.
- Permit only trusted images until image policy/scanning is implemented.
- Monitor container, API, authentication, and host events.

## Release integrity

Release archives include SHA-256 checksum files. A matching checksum detects accidental corruption or replacement of the archive, but does not prove that the source is safe. Verify signed tags when available, inspect the source, and build from a trusted commit.
