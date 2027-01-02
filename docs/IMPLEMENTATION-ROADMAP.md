# odoo19-installer — Implementation Roadmap

**Canonical roadmap** · Baseline: 2026-12-14 · State: **IN PROGRESS — production network hardening finding identified**

Repository: `binesheb/odoo19-installer`. Derive scope, users, platforms, data sensitivity, integrations and lifecycle from actual repository evidence; do not invent details or imply completion.

## Standards and applicability

Use [NIST SSDF SP 800-218 v1.1](https://csrc.nist.gov/pubs/sp/800/218/final) as the secure SDLC baseline; [OWASP ASVS 5.0.0](https://asvs.owasp.org/), [OWASP Top 10](https://owasp.org/www-project-top-ten/) and [Cheat Sheets](https://cheatsheetseries.owasp.org/) for web/API security at a risk-selected level; [CWE](https://cwe.mitre.org/) for weakness classification; [SLSA v1.2](https://slsa.dev/spec/v1.2/) and [OpenSSF Scorecard](https://scorecard.dev/) for supply chain; and applicable [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks) plus vendor hardening guidance. Adapt to mobile, embedded/firmware, network, infrastructure, data, library or documentation-only scope. This is not a certification claim.

## Requirements and architecture

- [ ] Identify PRD/product brief; if missing, record PRD NOT PRESENT and whether needed.
- [ ] Trace requirements to source/configuration, tests and acceptance evidence.
- [ ] Reconcile stale/contradictory docs and identify one authoritative source per topic.
- [ ] Document system context, interfaces, data classes, trust boundaries, threat model and failure modes.
- [ ] Maintain architecture diagrams and ADRs; link supporting project/security/operations plans here.

## Phases

| Phase | Deliverable / exit gate | Status |
|---|---|---|
| P0 Discovery | Inventory requirements, source, tests, dependencies, CI, deployment and docs | NOT ASSESSED |
| P1 Design | Architecture, threat model, data flows, ADRs, acceptance criteria | NOT ASSESSED |
| P2 Foundation | Reproducible build, secrets/config model, CI and test harness | NOT ASSESSED |
| P3 Delivery | Traceable implementation and acceptance tests | NOT ASSESSED |
| P4 Assurance | Security, SCA, static, integration, resilience and recovery checks | NOT ASSESSED |
| P5 Release | Versioning, release notes, SBOM, provenance/signing where feasible, deploy/rollback | NOT ASSESSED |
| P6 Operations | Monitoring, alerting, backups/restore, support and vulnerability response | NOT ASSESSED |

## Security and privacy workstream

- [ ] Threat model assets, entry points, trust boundaries and abuse cases.
- [ ] Review authentication, authorization, least privilege and isolation as applicable.
- [ ] Validate input/output, injection, file handling, rate limits and abuse controls.
- [ ] Scan secrets; protect credentials in source, logs, images, CI and artifacts; define rotation/incident response.
- [ ] Review encryption, key/certificate lifecycle, data minimization, retention, deletion and auditability.
- [ ] Review dependency provenance, licenses, patching, CI token permissions, protected branches and workflow pinning.
- [ ] Review host/container/network exposure, service accounts, filesystem permissions, backup/restore.
- [ ] For devices/firmware assess enrollment, debug ports, secure boot, signed updates and anti-rollback.
- [ ] Track findings with ID, severity, confidence, path/line evidence, impact, standard mapping, remediation, verification and residual risk.

## Quality and release gates

- [ ] Unit/integration/end-to-end and negative/authorization tests as relevant.
- [ ] Static analysis, lint/type checks, dependency/SCA, license and secret scans.
- [ ] IaC/container/device/configuration scanning where relevant.
- [ ] SBOM, artifact integrity/provenance and signing where feasible.
- [ ] Compatibility, performance, accessibility and resilience checks as relevant.
- [ ] Migration, backup restore, rollback and DR rehearsal for stateful systems.
- [ ] Release requires CI evidence and no unresolved release-blocking findings.

## Operations and documentation

Document prerequisites, supported environments, configuration, ports/network flows, secrets, persistent data, migrations, health checks, logging/metrics/alerts, backup, restore, upgrade, rollback, support and EOL. Maintain authoritative PRD, architecture/ADR, SECURITY, testing, install, operations/recovery and troubleshooting documents where justified; cross-link and avoid duplicate conflicting instructions.

## Work register

Statuses: **NOT ASSESSED, OPEN, PLANNED, IN PROGRESS, BLOCKED, FIXED—UNVERIFIED, VERIFIED, ACCEPTED RISK**. VERIFIED requires implemented change plus test/evidence, reviewer and date. Accepted risk needs rationale, approver and review date.

| ID | Task | Priority | Status | Acceptance evidence |
|---|---|---|---|---|
| ENG-001 | Repository and requirements baseline | High | NOT ASSESSED | Inventory and traceability |
| SEC-001 | Threat model and applicable security assessment | High | NOT ASSESSED | Threat model and mapped tests |
| QA-001 | Automated quality/security gates | High | NOT ASSESSED | Passing CI evidence |
| OPS-001 | Deployment, rollback and recovery validation | High | NOT ASSESSED | Rehearsal or justified N/A |

Each finding must include severity, confidence, exact path/line, evidence, impact, control mapping, remediation, verification, dependency, owner only if known and residual risk.

## Change control

Documentation-only improvements may proceed. Production, credentials, personal data, network exposure, firmware, destructive migrations and persistent storage changes require explicit approval, backup, change plan and rollback. Do not claim fixes without implementation and verification. Review each audit cycle and preserve history.

## Review log

| Date | Result |
|---|---|
| 2026-12-14 | Baseline created; project-specific state remains NOT ASSESSED pending evidence-based review |


## Evidence-based security finding — 2026-12-14

| ID | Severity | Finding | Evidence | Status | Tracking |
|---|---|---|---|---|---|
| ODOO-SEC-001 | P1 | Direct HTTP host exposure and mutable container image tags | `docker-compose.yml` publishes Odoo on all host interfaces; README documents direct HTTP access; Odoo/PostgreSQL images use mutable version tags; Odoo proxy mode is disabled. | OPEN — no fix claimed | https://github.com/binesheb/odoo19-installer/issues/2 |

### Release gate

Do not expose the Odoo host port to untrusted networks. Require a trusted HTTPS reverse proxy, restrict the upstream path, and pin image digests before production use. Validate the live proxy/firewall separately.


## Fresh source-level reassessment — 2026-12-15

### Scope and evidence

Reviewed the complete default-branch recursive tree (not truncated) and retrieved: `README.md`, `docs/IMPLEMENTATION-ROADMAP.md`, `install.sh`, `scripts/update.sh`, `config.env`, `docker-compose.yml`, `UPDATE.md`, `.github/dependabot.yml`, `.github/workflows/ci.yml`, and `.github/workflows/validate.yml`.

The tree contains no PRD, dedicated SECURITY.md, architecture/ADR, test directory, dependency lockfile, SBOM workflow, secret-scan workflow, or deployment/restore rehearsal evidence. The README and UPDATE.md provide installation/update/rollback instructions; they do not establish a tested database restore procedure. The project is an Ubuntu/Docker deployment installer for Odoo 19 Community with PostgreSQL; this is installer/infrastructure governance, not an application codebase requiring a blanket ASVS checklist. ASVS is N/A for the installer itself; if Odoo is exposed as a web application, the Odoo deployment's application assurance is a separate responsibility.

### Reconfirmed and new findings

| ID | Severity | Confidence | Evidence | Impact / affected assets | Remediation and testable acceptance | Status | Residual risk |
|---|---|---|---|---|---|---|---|
| ODOO-SEC-001 | High | High | `docker-compose.yml`: Odoo publishes `"${ODOO_PORT:-8069}:8069"` without a host-IP restriction; README describes direct HTTP URL; `config/odoo.conf` sets `proxy_mode = False`. | Odoo HTTP listener may be reachable on every host interface; untrusted-network exposure risks session/data compromise. | Bind upstream to loopback or a deliberately restricted private interface; require a trusted HTTPS reverse proxy, correct proxy-mode configuration, firewall allowlist and validated forwarded-header trust. Verify listening sockets, external reachability from an untrusted test network, HTTPS redirect/cookie/header behavior and proxy trust boundaries. | OPEN | Live host firewall, DNS, reverse proxy and exposure not inspected. Do not assume currently internet reachable. |
| ODOO-SEC-002 | Medium | High | `docker-compose.yml`: `postgres:${POSTGRES_VERSION:-15}` and `odoo:${ODOO_VERSION:-19.0}` are mutable tags, not immutable digests. | Rebuild/update may pull changed image content without a reviewed source revision; rollback may not reproduce the prior image. | Pin approved image digests (or enforce digest-resolved lock metadata); record image digest in release evidence; update only through reviewed changes. Verify repeated pulls resolve to recorded digests and rollback deploys the prior digest. | OPEN | Vendor image supply-chain and upstream patch cadence remain external dependencies. |
| ODOO-OPS-001 | Medium | High | `scripts/update.sh`: rollback trap resets the Git checkout and restarts Compose; it does not restore PostgreSQL/Odoo volumes or a database snapshot. `UPDATE.md` separately warns to back up before significant upgrades. | A failed Odoo migration or incompatible schema/data change can leave persistent database state incompatible with the previous application revision; Git rollback alone is not a database rollback. | Add an explicit pre-upgrade database backup checkpoint and documented restore procedure; classify app-only vs schema/data migrations; require tested restore before major/minor upgrade where migration risk exists. Verify by restoring a backup into an isolated environment and proving application startup/data integrity. | OPEN | No backup/restore test or production backup policy was inspected. |
| ODOO-SUPPLY-001 | Medium | High | `.github/workflows/ci.yml` uses mutable action refs `actions/checkout@v4` and `ludeeus/action-shellcheck@2.0.0`; `validate.yml` pins checkout to a full SHA. Neither workflow evidences SCA, secret scanning, SBOM or artifact provenance. | Workflow dependency compromise and undetected supply-chain/configuration issues. | Pin third-party actions to verified full commit SHAs with version comments; add proportionate secret/dependency/license scans and SBOM generation; publish provenance for versioned artifacts if/when artifacts are released. Verify permissions, action pins and generated scan/SBOM evidence. | OPEN | No release artifact pipeline currently evidenced; provenance applicability depends on release model. |

### Existing safeguards observed

- `install.sh` uses `set -euo pipefail` and `umask 077`; generated `.env` is chmod 600 and root credential output is chmod 600.
- Configuration is parsed as KEY=value rather than sourced as shell code.
- PostgreSQL is not host-published in the Compose file; the database health check gates Odoo startup.
- The updater checks trusted Git origin, rejects dirty/untracked worktrees and divergent history, requires fast-forward, validates Compose and waits for service health.
- The updater does not delete Docker volumes during its rollback path.
- CI has shell syntax and ShellCheck validation; one workflow uses SHA-pinned checkout and both workflows declare `contents: read`.

These are source/configuration observations only; no installer, Compose stack, CI workflow, host, firewall or restore test was executed.

### Requirements traceability and release gates

| Work item | Priority | Status | Acceptance evidence |
|---|---|---|---|
| ODOO-SEC-001 network boundary / TLS reverse proxy | P0 | OPEN | Restricted bind + firewall/proxy verification from trusted and untrusted networks |
| ODOO-SEC-002 immutable image identity | P1 | OPEN | Digest-pinned images and repeatable deployment/rollback |
| ODOO-OPS-001 database-aware upgrade rollback | P1 | OPEN | Isolated backup restore rehearsal with data-integrity checks |
| ODOO-SUPPLY-001 CI and supply-chain hardening | P2 | OPEN | SHA-pinned actions, least privilege, SCA/secret/license reports, SBOM/provenance where applicable |
| ODOO-DOC-001 operator runbook | P2 | PLANNED | Document proxy topology, firewall ports, secret handling, backup schedule/retention, restore, upgrade compatibility and incident recovery |

Owner: NOT ASSIGNED (no owner evidence retrieved). Dependencies: production proxy/firewall decisions and database backup target are NOT ASSESSED. No completion date is assigned.

### Standards mapping

- NIST SSDF 1.1: PO.1/PO.3 (security requirements and risk), PS.1/PS.2 (protect software and release integrity), PW.4 (secure code/configuration review), RV.1/RV.2 (vulnerability response).
- CWE: CWE-668 (exposure of resource to wrong sphere), CWE-829 (untrusted functionality / supply-chain dependency), CWE-494 (download of code without integrity/authenticity verification) as applicable to the deployment/update trust model.
- CIS Docker and Ubuntu guidance: host daemon exposure, least privilege, image identity, network segmentation, filesystem/secret permissions; exact benchmark profile/version to be selected for the supported Ubuntu/Docker versions.
- OWASP ASVS: not assigned to this installer repository. Odoo web application assurance must be assessed separately at an explicitly selected level; do not infer Odoo compliance from this installer review.

### Review limitations

No builds, shell tests, ShellCheck, Compose validation, image pulls, container startup, vulnerability scans, secret scans, live network tests, production host inspection, database backup or restore were run. Findings remain OPEN; no fix is claimed and none is VERIFIED.


## Deployment lifecycle review — 2026-12-25

ODOO-OPS-001 lifecycle follow-up: generated config/odoo.conf and custom addons previously appeared as untracked files and blocked updater after install; gitignore now excludes deployment-local paths. Updater enforces main, avoids force reset, reports migration recovery boundary; installer supplies openssl even with existing Docker. Shell syntax passed; existing DB restore/rehearsal and production readiness OPEN.

Status: FIXED—UNVERIFIED for runtime/code items until the acceptance tests pass; documentation changes and static checks only verified. Reviewer: automated maintenance. No production execution or destructive operations.

Verification evidence, 2026-12-25, code revision `7080ef16334973c6dd1ea82103e372ca52bcb073`: Exact-code CI: [Validate deployment #27](https://github.com/binesheb/odoo19-installer/actions/runs/51782585434) PASS and [CI #10](https://github.com/binesheb/odoo19-installer/actions/runs/51782585431) PASS, including Docker Compose smoke. This verifies the existing checks, not actual installer/upgrade, existing-database migration, backup restoration, or production host readiness; ODOO-OPS-001 remains open.


### 2026-12-28 — installer preflight

ODOO-OPS-002: enforce nonempty required values and canonical decimal port range in both the config.env baseline and authoritative existing .env before package installation or service launch. This prevents octal interpretation/overflow and blind reuse of blank values. Explicitly refuse an empty existing PostgreSQL password, preserve existing credentials and report variable names only. Added pure shell preflight tests to CI; no installer, Docker service, root credential output, database, or production installation was executed. Concurrent installers, secret file ACLs, immutable image identity, backup/restore and live readiness are separate open gates.

## ODOO-QA-002 — restore the complete CI validation gate (2027-01-01)

The earlier CI [52308758505](https://github.com/binesheb/odoo19-installer/actions/runs/52308758505) failed in ShellCheck: the third-party action did not accept `shellcheck_options`, so external source resolution was not enabled and SC1091 stopped validation before Compose. Exact source `95e610dccfc649046e9ba5c06810d2f39f707850` invokes the runner ShellCheck directly with `-x --format=gcc` on install, update, configuration-validation and test scripts. The optional package-install fallback runs only on the disposable runner if ShellCheck is missing. No warning suppression, installer/deployment logic, credentials, port bindings, image tags or production changes.

[CI 53037637503](https://github.com/binesheb/odoo19-installer/actions/runs/53037637503) passed Bash syntax, 16 configuration preflight cases, ShellCheck 0.9.0 with external sources, Compose configuration and a disposable Docker Odoo/PostgreSQL startup; both containers became healthy, the Odoo HTTP selector returned 200, and test containers/volumes were removed. [Validate deployment 53037637714](https://github.com/binesheb/odoo19-installer/actions/runs/53037637714) also passed. ODOO-QA-002 verified, ODOO-SUPPLY-001 partial: removed the incompatible action; checkout update remains separate, and production digest, backup/restore, restricted HTTPS proxy and actual host/network gates stay open. No release or production execution.

### ODOO-OPS-001A — protect checkout through update and source rollback (2 Jan 2027)

Existing lifecycle recovery and owner-approved maintenance: pin previous and fetched source, recheck branch/HEAD/worktree after fetch, merge the exact commit, and arm rollback only after a verified successful merge. Before rollback, recheck the candidate checkout; if it changed or cannot be verified, fail closed and request manual inspection. Existing Compose health checks, persistent volumes and migration boundaries remain unchanged. Ten mocked POSIX cases cover dirty/status failure, changed branch/HEAD, divergence, failed merge, no change, exact merge, successful source rollback and blocked rollback after concurrent change. No production operation, database restore or release. Base `770e86108ae33df3cd2d26ef46aa04eb5d68f3b8`; all ten mocked tests and Bash syntax passed locally; exact source CI pending. Keep ODOO-OPS-001 full recovery gate open.

Verification — 2 Jan 2027: exact source `57881022164f10784206cd79c0bdc43bf0a289a7`, [CI 53252011573](https://github.com/binesheb/odoo19-installer/actions/runs/53252011573) and [Validate deployment 53252011507](https://github.com/binesheb/odoo19-installer/actions/runs/53252011507) passed. All ten synthetic checkout/rollback cases and 16 installer configuration cases, shell syntax, ShellCheck and Compose config passed. Disposable Odoo and PostgreSQL containers became healthy; HTTP selector returned 200 and the CI stack/volumes were removed. The updater mock test did not execute real Git operations/Docker; the separate smoke test used only fresh CI volumes. ODOO-OPS-001A VERIFIED SOURCE/CI, actual data migration/restore, image digest provenance, and production network/deployment gates remain open. No production operation or release.
