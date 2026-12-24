# DevOps Intern Final Assessment

**Candidate:** Prerna Gaikwad  
**Assessment Date:** 24 December 2026

[![DevOps CI Pipeline](https://github.com/prernagaikwad371-cyber/devops-intern-final/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/prernagaikwad371-cyber/devops-intern-final/actions/workflows/ci.yml)

## Project Overview

An end-to-end DevOps pipeline for an NGINX application using GitHub, Docker, GitHub Actions, GHCR, Nomad, Consul, Promtail, Loki and Grafana.

## Architecture

    GitHub Repository
           |
    GitHub Actions
           |
    Lint -> Build -> Test -> Publish
           |
          GHCR
           |
    Nomad + Consul
           |
    NGINX Container
           |
    Promtail -> Loki -> Grafana

## Prerequisites

Tested environment:
- Ubuntu 24.04.5 (GitHub Codespaces)
- Docker 29.9.2
- Docker Compose 5.6.1
- Nomad 2.1.1
- Consul 2.1.1
- Bash, curl, Git and ShellCheck

## Quick Start

    git clone https://github.com/prernagaikwad371-cyber/devops-intern-final.git
    cd devops-intern-final
    docker build --build-arg BUILD_SHA=$(git rev-parse --short HEAD) -t nginx-app:v1.0.0 app/
    docker run -d --name nginx-app -p 8080:8080 nginx-app:v1.0.0
    ./scripts/sysinfo.sh
    ./scripts/healthcheck.sh http://localhost:8080/healthz
    docker compose -f monitoring/docker-compose.yaml up -d

## Task 1: Git and GitHub

- Public GitHub repository.
- Feature branches and incremental commits.
- Pull request #1 reviewed and merged into main.
- GitHub Actions checks executed before merging.

## Task 2: Linux Scripts

    ./scripts/sysinfo.sh
    ./scripts/healthcheck.sh http://localhost:8080/healthz

Actual system information:
- User: codespace
- UID: 1000
- Hostname: codespaces-db4a4d
- Kernel: 6.8.0-1073-azure
- Memory: 7.8 GiB
- Docker daemon: running

Healthcheck result:

    SUCCESS: Application is healthy (HTTP 200)

Both scripts have executable Git permissions.
ShellCheck passed in CI.

## Task 3: Docker

Base image: nginx:1.27-alpine

    docker build --build-arg BUILD_SHA=$(git rev-parse --short HEAD) -t nginx-app:v1.0.0 app/
    docker run -d --name nginx-app -p 8080:8080 nginx-app:v1.0.0
    curl -i http://localhost:8080/
    curl -i http://localhost:8080/healthz
    docker exec nginx-app whoami
    docker images nginx-app

Actual results:
- Website: HTTP 200 OK
- Health endpoint: HTTP 200 OK
- Container user: nginx (non-root)
- Image content size: 21 MB
- Local disk usage: 73.6 MB
- Docker inspect size: 73643892 bytes

The CI size check passed. Local disk usage exceeds the 60 MB target, although the compressed content size is below it.

![NGINX application](docs/screenshots/nginx-app.png)

## Task 4: CI/CD Pipeline

Workflow: .github/workflows/ci.yml

Jobs:
1. Lint using ShellCheck and Hadolint.
2. Build Docker image with Git commit SHA.
3. Test application and health endpoint.
4. Publish image to GHCR on main branch.

The same built image is transferred between jobs using artifacts.

Registry:
ghcr.io/prernagaikwad371-cyber/devops-intern-final

Actual workflow #12: all four jobs successful.

![CI Pipeline](docs/screenshots/ci-pipeline-success.png)

## Task 5: Nomad and Consul

Start development agents in separate terminals:

    consul agent -dev -bind=127.0.0.1
    sudo nomad agent -dev -bind=127.0.0.1

Validate and deploy:

    nomad job validate nomad/nginx-app.nomad.hcl
    nomad job plan nomad/nginx-app.nomad.hcl
    nomad job run nomad/nginx-app.nomad.hcl
    nomad job status nginx-app
    consul catalog services

Actual results:
- Job validation successful.
- All tasks successfully allocated in scheduler dry-run.
- Deployment successful.
- Running tasks: 1
- Healthy tasks: 1
- Failed tasks: 0
- Auto revert: enabled.
- Consul service: nginx-app
- Allocation ID: 1cbbf166
- Assigned port: 26822

    curl -i http://127.0.0.1:26822/
    curl -i http://127.0.0.1:26822/healthz

Both endpoints returned HTTP 200 OK.
The assigned port may change on redeployment.

Verified deployed build SHA:
5d730d7ffb8fba313cac544d7b95c98ca35d3697

![Nomad Deployment](docs/screenshots/nomad-deployment.png)

## Task 6: Monitoring

    docker compose -f monitoring/docker-compose.yaml up -d

Components:
- Grafana 11.5.2
- Loki 3.4.2
- Promtail 3.4.2

Grafana URL: http://localhost:3000
Loki datasource URL: http://loki:3100

LogQL query:

    {job="docker",service="nginx-app"} | regexp `"[^"]*" (?P<status>[0-9]{3}) ` | status != "" | status != "200"

Actual results:
- HTTP 200 healthcheck logs collected.
- HTTP 404 missing-page logs collected.
- Non-200 filtering verified through Loki API.
- Nomad allocation ID label verified.
- Nomad GET /missing-page returned HTTP 404 at 11:31:12 UTC.

![Grafana Logs](docs/screenshots/grafana-logs.png)

See monitoring/loki_setup.md for setup instructions.

## Troubleshooting

1. ShellCheck SC1128: Blank line before the shebang.
   Fixed by placing the Bash shebang on the first line.

2. WSL installation required a Windows restart.
   Used GitHub Codespaces as the Linux environment instead.

3. Grafana query failed due to an invalid empty selector.
   Fixed by specifying job and container labels.

4. GHCR initially returned registry denied.
   Verified package access and reran the failed job.
   Publication succeeded. Exact original cause was not confirmed.

## Limitations

- Nomad and Consul use development mode.
- Single-node demonstration, not production infrastructure.
- Promtail is retained to meet the assessment requirements.
- Docker disk usage exceeds 60 MB locally.
- GitHub Actions reported a Node.js deprecation warning.
- Nomad reported a non-blocking shutdown_delay warning.
- The scripts use Bash for pipefail support.

## Author

Prerna Gaikwad

## Upstream Reference

Source: https://github.com/aramirol/tictactoe

License: MIT

The original reference files and license are preserved in
upstream/. The upstream commit is recorded in upstream/COMMIT.txt.

The working assessment application was independently implemented
before selecting this reference. It uses a customized static page,
NGINX on port 8080, non-root execution, a health endpoint,
and Nomad instead of Kubernetes.
