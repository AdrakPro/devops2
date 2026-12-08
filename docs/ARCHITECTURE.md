# Architecture

The environment is a three-node Docker Swarm built with Vagrant and Ansible
on VirtualBox, reusing the `base-ubuntu` box from the previous lab. Two Swarm
stacks run on it: the control plane (`infra`) and the application (`app`).

## Topology

```mermaid
flowchart TB
    Host["Host machine"]
    subgraph Net["VirtualBox host-only network · 192.168.56.0/24"]
        subgraph CTL1["ctl1 · 192.168.56.20 · Swarm manager"]
            Gitea["gitea :3000 (ssh :2222)"]
            Registry["registry :5000 (TLS + basic auth)"]
            Portainer["portainer :9000"]
        end
        subgraph SRV1["srv1 · 192.168.56.21 · worker"]
            DB[("postgres<br/>db_data volume")]
        end
        subgraph SRV2["srv2 · 192.168.56.22 · worker"]
            BE["backend (2 replicas)"]
            FE["frontend nginx :80"]
        end
    end

    Host -->|"browser :80"| FE
    Host -->|"browser :9000"| Portainer
    Host -->|"git :3000"| Gitea
    Host -->|"docker build/push :5000"| Registry
    FE -->|"/movies /health"| BE
    BE -->|"5432 overlay"| DB
    BE -->|"pull images"| Registry
```

## Machines

| Machine | IP | Swarm role | Services |
| --- | --- | --- | --- |
| ctl1 | 192.168.56.20 | manager | Gitea, registry, Portainer |
| srv1 | 192.168.56.21 | worker | database (pinned) |
| srv2 | 192.168.56.22 | worker | backend, frontend |

All three are built from the `base-ubuntu` box with the project SSH key, have
Docker Engine installed by Ansible, and join a single swarm initialized on
ctl1.

## Control plane (stack `infra`)

Runs only on ctl1 (`node.hostname == ctl1`) with persistent named volumes:

- **Gitea** (`gitea/gitea:1.22`, sqlite) on `:3000` (HTTP) and `:2222` (SSH).
  The admin user is created by Ansible (`--must-change-password=false`).
- **Registry** (`registry:2`) on `:5000` with a self-signed TLS certificate
  (SAN `IP:192.168.56.20, DNS:ctl1`) and htpasswd basic auth. The TLS key and
  htpasswd are Docker secrets. The CA cert is installed into
  `/etc/docker/certs.d/192.168.56.20:5000/` on every node so Docker trusts it.
- **Portainer** (`portainer/portainer-ce:2.21`) on `:9000`, bound to the
  manager docker socket; the admin password comes from a Docker secret.

## Application (stack `app`)

| Service | Image | Notes |
| --- | --- | --- |
| db | `<registry>/movie-viewer/db:<version>` | PostgreSQL 16, seeded from `database/init.sql`, `db_data` volume, pinned to srv1 |
| backend | `<registry>/movie-viewer/backend:<version>` | FastAPI on 8000 (overlay only), 2 replicas, reads DB password from secret |
| frontend | `<registry>/movie-viewer/frontend:<version>` | nginx serving the Vite build and proxying `/movies` + `/health` to backend, published on :80 |

The browser only talks to the frontend on port 80; the backend is never
published. The database password is injected through the `db_password` Docker
secret (`POSTGRES_PASSWORD_FILE` and the backend entrypoint).

## Secrets

Sensitive values are Docker secrets, never hardcoded in the stacks:

- `registry_cert`, `registry_key`, `registry_htpasswd` — registry TLS and auth.
- `portainer_admin_password` — Portainer admin.
- `db_password` — PostgreSQL password.

Non-sensitive settings (ports, hosts, version, database name) are passed as
environment variables through `.env` and the deploy script.

## Versioning

Every build tags images with an explicit version
(`YYYYmmddHHMMSS` by default, or an argument). There is no mutable `latest`
tag. `deploy-application` runs the version given as an argument, or falls back
to the newest tag found in the registry.

## Provisioning flow

1. `init-environment` runs `vagrant up`; the Vagrantfile runs
   `ansible/site.yml` once after all VMs exist:
   - `common` installs Docker on every node.
   - `manager` initializes the swarm and publishes the join token.
   - `worker` joins the swarm.
   - `control_plane` generates certs/secrets and deploys the `infra` stack.
   - the registry CA is installed and Docker restarted on all nodes.
2. `init-application` copies the app source plus the Docker overlay into Gitea.
3. `build-application` clones Gitea on ctl1, builds and pushes versioned images.
4. `deploy-application` deploys the `app` stack.
