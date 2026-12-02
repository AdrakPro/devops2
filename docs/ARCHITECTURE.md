# Architecture

*Placeholder — the full architecture (diagrams, ports, trust boundaries) is
written in Phase 7 once the environment is running.*

Planned topology:

- **CTL1** (`192.168.56.20`) — Swarm manager + Docker Engine, runs the
  control-plane Swarm stack: Gitea, private registry (TLS + basic auth),
  Portainer CE.
- **SRV1** (`192.168.56.21`), **SRV2** (`192.168.56.22`) — Swarm workers
  (Docker Engine only).
- Two Swarm stacks: `infra` (control plane) and `app` (Movie Viewer).
- The app: `db` (PostgreSQL, persisted volume), `backend` (FastAPI),
  `frontend` (nginx serving the React build and proxying `/movies` + `/health`).
