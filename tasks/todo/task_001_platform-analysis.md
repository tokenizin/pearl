---
id: task_001
title: Full platform analysis — architecture, build/release, logic, security, performance + docs gaps
complexity: complex
track: investigation
slice: docs
status: active
created: 2026-12-23
scr: none (investigation only — no product behaviour change)
---

# Task 001 — Full Platform Analysis (investigation)

## Context

PO requested three overlapping analyses of the entire Pearl monorepo, framed as
Understand-Anything knowledge-graph work:

1. Full architecture map + build/release + logic audit + security/risk + performance + visual dashboard.
2. Package map + dependency graph + cross-cutting concerns + logic audit + red flags.
3. Documentation generation (README / API docs / architecture overview / CONTRIBUTING) from actual code.

**Pre-flight findings (PMA, 2026-12-23):**

- No `.ua/` knowledge graph exists yet; no `codemap.yml`, no `tasks/`, no `docs/core/`, no
  `docs/product|architecture|features|scrs/` — NomadWorks has not been initialized in this
  checkout (only `.nomadworks/agents/product_manager.md` is present, untracked).
- Working tree clean except untracked `.nomadworks/`. HEAD `18ef9a0f`.
- Repo: Go 1.26 monorepo (`go.mod`: `github.com/pearl-research-labs/pearl`), Rust (zk-pow,
  pearl-blake3, plonky2 vendored, py-pearl-mining), Python/uv workspace (`miner/*`),
  pnpm/Turborepo frontend (`apps/apps/pearl-desktop-wallet` — only app; `apps/packages/` empty),
  C XMSS FFI, CoreDNS dnsseed, `tools/go.mod` sidecar.
- Scale (excl. `plonky2/` vendored + `.git`): 884 Go files, ~543 Rust/Python/TS files, ~137 MB.
- Existing truth docs: root `README.md`, `CONTRIBUTING.md`, `SECURITY.md`, per-module
  `README.md`/`docs/` (node, wallet, spv, zk-pow, miner, apps). Root `docs/` has only two
  fork-upgrade guides.

Therefore the Understand-Anything graph must be built first (or approximated by specialist
source inspection) before any dashboard/report claims can be trusted. This task is
**investigation only**: no code changes, no commits. Deliverables are evidence + a report
under `evidences/platform-analysis-2026-12-23/` (plus `docs/` drafts only if BA confirms gaps).

## Acceptance Criteria

- AC-1 Architecture map: every top-level module/package with role, language, and inbound/outbound edges (Go internal imports, Rust crates, uv workspace, pnpm workspace), including `plonky2` vendoring and `tools/go.mod` / CUTLASS submodule treatment.
- AC-2 Build & release: `Taskfile.yml` tasks, all 13 `.github/workflows/*`, versioning (changesets + `version/`), installers, and gaps (e.g. no Dependabot config seen, cache generation one-time steps).
- AC-3 Logic audit: contradictions, dead code, duplication, unconventional patterns — each finding file:line grounded, severity rated.
- AC-4 Security & risk: secrets handling, RPC auth, injection surface, access control, dependency posture. Distinguish verified vs. suspected.
- AC-5 Performance: known bottlenecks / N+1 / bundle / slow-import risks, grounded in code or CI config, not speculation.
- AC-6 Documentation: gap list vs. existing README/CONTRIBUTING/SECURITY + a draft architecture overview + API-doc outline; every claim traced to a file.
- AC-7 Dashboard/report: single structured report with summary, findings by severity (Critical/High/Medium/Low), dependency graph (Mermaid), and recommended actions — evidence packet in `evidences/platform-analysis-2026-12-23/` with `SUMMARY.md` + `logs/`.

## Delegation

Parallel investigation (no implementation task active — parallelism rule permits):

1. `technical_architect` — AC-1, AC-3, AC-5 (architecture, deps, logic/perf).
2. `tech_lead` — AC-2, AC-4 (build/release, security/risk), incl. running the Understand-Anything build if feasible.
3. `business_analyst` — AC-6 (docs gaps + drafts).

PMA synthesizes AC-7. Each specialist must return the standard output contract
(Summary / Work Performed / AC coverage / Documentation Impact / Open Risks / Recommended Next Step)
and append a `# Post Implementation Task Updates` section to this file.

## Discussion Record

PO messages (2026-12-23) requested the three analyses above verbatim; consolidated into this
single investigation task to avoid three overlapping passes over the same worktree. No SCR
required — investigation produces findings only; any follow-up fix becomes its own SCR/task.
