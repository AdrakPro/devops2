# Runbook

*Placeholder — step-by-step run and test instructions are written in Phase 7.*

Planned flow:

1. `./scripts/init-environment.sh` — `vagrant up` (creates the three VMs and
   provisions them with Ansible).
2. `./scripts/init-application.sh` — copy the app code into the Gitea repo.
3. `./scripts/build-application.sh` — build and push versioned images.
4. `./scripts/deploy-application.sh` — deploy the app stack (optionally with
   `APP_VERSION`).
5. `./scripts/undeploy-application.sh` — remove the app from the swarm.
