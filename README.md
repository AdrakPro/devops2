# DevOps 2 — Docker Swarm infrastructure

A complete container platform built with Vagrant + Ansible on VirtualBox: a
three-node Docker Swarm (`ctl1` manager, `srv1`/`srv2` workers) with Gitea, a
private TLS registry and Portainer CE on the control node, plus the Movie
Viewer application built and run on the swarm from that registry.

## Overview

| Machine | IP | Swarm role | Services |
| --- | --- | --- | --- |
| ctl1 | 192.168.56.20 | manager | Gitea, registry (TLS + basic auth), Portainer CE |
| srv1 | 192.168.56.21 | worker | database |
| srv2 | 192.168.56.22 | worker | backend, frontend |

The application is the three-tier Movie Viewer (React + FastAPI + PostgreSQL)
from the previous project, containerized and deployed as a Swarm stack. See
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for the full design.

## Quick start

```bash
./scripts/init-environment.sh          # vagrant up + Ansible (swarm + control plane)
./scripts/init-application.sh          # import the app code into Gitea
./scripts/build-application.sh         # build + push versioned images
./scripts/deploy-application.sh        # deploy the app stack
./scripts/undeploy-application.sh      # remove the app (--purge also drops data)
```

After deployment the application is available at http://192.168.56.21 and
Portainer at http://192.168.56.20:9000. Full instructions are in
[`docs/RUNBOOK.md`](docs/RUNBOOK.md).

## Configuration

All settings are environment variables; copy `.env.example` to `.env` and
adjust. Sensitive values (passwords, TLS keys) are Docker secrets and are never
stored in the repository.

## Team

| Person | GitHub | Area |
| --- | --- | --- |
| Adam | AdrakPro | Vagrant, Ansible (swarm + provisioning), init-environment |
| Maciek | MaciejSkrzypa | App containers, build/deploy/undeploy scripts |
| Dawid | dawidlinek | Control plane (Gitea/registry/Portainer), init-application, docs |

## Highlights

- **One command to rule it all** — `init-environment` is just `vagrant up`; the
  Vagrantfile triggers the whole Ansible playbook once all machines exist.
- **Private registry with TLS + basic auth** — a self-signed cert generated at
  provisioning time, trusted by every node, credentials protected by htpasswd.
- **Secrets everywhere** — registry key/htpasswd, Portainer admin and the DB
  password are Docker secrets; only non-sensitive settings come from env vars.
- **Real versioning** — images are tagged with explicit versions, no mutable
  `latest`; deploy picks a requested version or the newest one in the registry.
- **State that survives** — the database lives on a pinned volume, so the app
  keeps its data across undeploy/deploy and VM restarts.

## Reflections

### Adam (AdrakPro)

The most interesting part for me was wiring Vagrant and Ansible so that a
single `vagrant up` builds the whole swarm. Idempotency of `docker swarm init`
and sharing the join token between plays took a few iterations to get right.

### Maciek (MaciejSkrzypa)

I focused on containerizing the three tiers. The trickiest bit was the
frontend: baking `VITE_API_URL` at build time and letting nginx proxy the API
so the backend port stays closed to the host.

### Dawid (dawidlinek)

I owned the control plane. Setting up a TLS registry with basic auth and
distributing the CA to every node taught me a lot about how Docker trusts
registries and about keeping credentials out of the repository.
