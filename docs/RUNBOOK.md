# Runbook

Step-by-step instructions to build, run and test the environment from the host
machine. All commands run from the repository root.

## Prerequisites

- VirtualBox, Vagrant and Ansible on the host.
- The project SSH key at `keys/id_ed25519` (git-ignored). If you reuse the box
  from the previous lab, copy its key here or set `SSH_KEY` in `.env`.
- Optional: copy `.env.example` to `.env` and adjust values.

## 1. Build the environment

```bash
./scripts/init-environment.sh
```

This runs `vagrant up`, creates `ctl1`, `srv1`, `srv2` and provisions them with
Ansible (Docker, the swarm and the control-plane stack). After it finishes:

- Portainer: http://192.168.56.20:9000
- Gitea: http://192.168.56.20:3000

## 2. Import the application code

```bash
./scripts/init-application.sh
```

Copies the app source (default `APP_SRC=../devops-university/src`) plus the
Docker overlay into the `app` repository on Gitea.

## 3. Build the application images

```bash
./scripts/build-application.sh [VERSION]
```

Clones the Gitea repo on `ctl1`, builds the three images and pushes them to the
private registry. Without `VERSION`, a timestamp version is used. There is no
`latest` tag.

## 4. Deploy the application

```bash
./scripts/deploy-application.sh [VERSION]
```

Deploys the `app` stack. Without `VERSION`, the newest version found in the
registry is used.

The application is available at http://192.168.56.21 (nginx on port 80); it
proxies the API to the backend.

## 5. Remove the application

```bash
./scripts/undeploy-application.sh          # keep data
./scripts/undeploy-application.sh --purge  # also remove the DB volume and secret
```

The database volume keeps its data across `undeploy`/`deploy` and across
`vagrant halt`/`vagrant up`.

## Useful checks

```bash
cd ansible && ansible-playbook -i inventory.ini site.yml   # re-run provisioning
vagrant ssh ctl1 -c 'docker node ls'                        # swarm status
vagrant ssh ctl1 -c 'docker stack ls'                       # infra + app stacks
vagrant ssh ctl1 -c 'docker secret ls'                      # secrets
vagrant ssh ctl1 -c 'docker service ls'                     # services
```

## Troubleshooting

- `init-environment` fails to SSH: the box only accepts the key baked into it;
  make sure `keys/id_ed25519` matches the key used to build the box.
- Build cannot push: log in to the registry on ctl1 and confirm the CA cert is
  in `/etc/docker/certs.d/192.168.56.20:5000/`.
- The page loads but shows no movies: check the backend replicas and the
  `db_password` secret; the backend waits for the database on startup.
- Changing a password: update `.env`, re-run provisioning, and re-create the
  affected Docker secret (secrets are created once and not overwritten).
