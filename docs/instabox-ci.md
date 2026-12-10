# Optional InstaBox validation

This is a manual, no-deploy rehearsal. The existing registry, pull request, screenshot, and Cloudflare deploy workflows are unchanged. Do not register the shared VM as a runner in the public Trick-it repository.

## Before enabling

1. Set up the private CI service for this repository on `ygrip-instabox`. Give it a fixed repository, a dedicated unprivileged Trick-it build user, and a fresh work directory for each job. Accept only the full SHA of an approved `ygrip/trick-it` main commit; verify it against main before checking it out and invoking `bash scripts/ci/instabox-build.sh <sha>`. Never accept caller-chosen repositories, refs, commands, or paths. Ensure the account cannot read other projects' workspaces or credentials.
2. Protect `main` and create the GitHub environment `instabox-ci` restricted to the `main` branch. Add the environment secrets `INSTABOX_CI_URL` (the dedicated HTTPS origin, no path) and `INSTABOX_CI_TOKEN` (the dedicated private-port bearer token, also checked by the service). Never use an InstaBox administration key or SSH credential in this workflow.
3. Provision Node.js 22, npm, Git, disk space, and Chromium OS dependencies on the VM. Install system packages as the operator beforehand; give the job user no sudo. Set up only the read-only, repository-scoped bundle credentials needed by Trick-it's registry, separately on the private service. The script consumes the same supported `TOOLS_GITHUB_TOKEN`, `TOOLS_PARTNER_TOKEN` or `TOOLS_APP_ID` / `TOOLS_APP_PRIVATE_KEY` variables as hosted CI; use only those needed, and limit GitHub App access to required bundle repositories. Do not supply deployment or other projects' credentials.
4. Set the repository variable `INSTABOX_CI_ENABLED` to `true` only when the infrastructure is ready. Manually run **Validate Trick-it on InstaBox (manual)** on `main`. Confirm both an awake run and a natural auto-pause wake. Clear the variable to disable the workflow without changing hosted CI.

The GitHub-hosted job submits only a SHA to `POST /v1/builds`, polls `GET /v1/builds/<id>`, and reports success only for the requested commit with a zero exit code. An uncertain POST response is not retried. Check the private service before manually retrying. There is no artifact handoff or production routing.
