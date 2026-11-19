# Odin Package Manager (OPM) Roadmap

> **Location:** [`projects/opm/plans/ROADMAP.md`](file:///Users/prakash/Documents/Repositories/projects/opm/plans/ROADMAP.md)  
> **Subsystem:** [`projects/opm/`](file:///Users/prakash/Documents/Repositories/projects/opm)  
> **Tech Stack:** Odin, C  
> **Mission:** Sovereign package manager and C/Rust binding generator for the Odin programming language.

---

## ⚡ 1. Now (Committed / Active Execution)

| Feature ID | Initiative | Plan Link | Status | Target |
| :--- | :--- | :--- | :--- | :--- |
| `FEAT-OPM-RESOLVER` | **Deterministic Lockfile & Dependency Graph**: Content-hashed package resolution and lockfile generator. | [`README.md`](../README.md) | **Implemented / Gated** | Q4 2026 |
| `FEAT-OPM-PUBLIC-RELEASE` | **Public Toolchain Packaging**: Release distribution and GitHub Actions CI matrix (`FEAT-PUBLIC-RELEASE`). | [`../../plans/active/public_projects_publishing_roadmap.md`](../../plans/active/public_projects_publishing_roadmap.md) | **Active** | Q4 2026 |

---

## ⏳ 2. Next (Scoped & Queued)

| Feature ID | Initiative | Plan Link | Status | Target |
| :--- | :--- | :--- | :--- | :--- |
| `FEAT-OPM-BINDGEN` | **Automated C/Rust Header Binding Generator**: Automated `.odin` foreign import generation from C header files. | [`README.md`](../README.md) | **Next** | Q1 2027 |
| `FEAT-OPM-REGISTRY-P2P` | **Decentralized Package Registry**: Content-addressed Git and IPFS package fetching with cryptographic signatures. | [`README.md`](../README.md) | **Next** | Q1 2027 |

---

## 🏁 3. Verification & Operational Commands

- **Build OPM**: `odin build src -out:bin/opm`
- **Verify Invariants**: `go run scripts/audit.go`
