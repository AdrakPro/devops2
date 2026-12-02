# DevOps 2 — Docker Swarm infrastructure

Container platform built with Vagrant + Ansible: a three-node Docker Swarm
(**CTL1** manager + **SRV1**/**SRV2** workers) with Gitea, a private TLS
registry and Portainer CE on the control node, plus the Movie Viewer
application built and run on the swarm from that registry.

> Work in progress — the quick start, architecture and team sections are filled
> in as the project is implemented (see `docs/` and the commit history).

## Overview

| Machine | Role |
| --- | --- |
| CTL1 | Swarm manager + Docker Engine + Gitea + private registry (TLS + basic auth) + Portainer CE |
| SRV1 | Swarm worker (Docker Engine) |
| SRV2 | Swarm worker (Docker Engine) |

The application is the three-tier Movie Viewer (React + FastAPI + PostgreSQL)
from the previous project, containerized and deployed as a Swarm stack.

## Contents

- Architecture — [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)
- Runbook / instructions — [`docs/RUNBOOK.md`](docs/RUNBOOK.md)
- Automation — `scripts/` (init-environment, init-application, build-application,
  deploy-application, undeploy-application)
- Configuration — [`.env.example`](.env.example)

## Team

| Person | GitHub | Area |
| --- | --- | --- |
| Adam | AdrakPro | Vagrant, Ansible, init-environment |
| Maciek | MaciejSkrzypa | App containers, build/deploy scripts |
| Dawid | dawidlinek | Control-plane, init-application, docs |

## Reflections

*To be filled in by each participant after the environment is running.*
