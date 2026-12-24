
# Loki Monitoring Setup

## 1. Overview

This monitoring stack uses three tools:

- Loki: Stores application logs.
- Promtail: Collects Docker container logs.
- Grafana: Displays and queries application logs.

## 2. Start Monitoring Services

Run the following commands from the repository root:

```bash
docker compose -f monitoring/docker-compose.yaml up -d
docker compose -f monitoring/docker-compose.yaml ps
```

## 3. Configure Grafana

1. Open http://localhost:3000.
2. Login using the default username and password: admin.
3. Change the default password.
4. Navigate to Connections > Data sources.
5. Add Loki as a data source.
6. Enter http://loki:3100 as the URL.
7. Click Save & test.

## 4. Generate Application Logs

```bash
curl -i http://localhost:8080/
curl -i http://localhost:8080/healthz
curl -i http://localhost:8080/missing-page
```

The missing-page request is expected to generate an HTTP 404 response.

For Nomad deployments, replace port 8080 with the allocated host port.

## 5. Log Labels

- job: Identifies the Docker logging job.
- container: Identifies the container name.
- service: Identifies the application service.
- nomad_alloc_id: Identifies the Nomad allocation when available.

## 6. LogQL Queries

View Docker logs:

```logql
{job="docker"}
```

View NGINX access logs with non-200 status codes:

```logql
{job="docker", service="nginx-app"}
| regexp `"[^"]*" (?P<status>[0-9]{3}) `
| status != "200"
```

View HTTP 404 responses:

```logql
{job="docker", service="nginx-app"}
| regexp `"[^"]*" (?P<status>[0-9]{3}) `
| status = "404"
```

## 7. Troubleshooting

If logs are unavailable, check:

```bash
docker logs loki
docker logs promtail
docker logs grafana
```

Verify that Promtail can access the Docker socket and connect to Loki.

## 8. Validation Status

Monitoring configuration has been created.

Runtime validation, actual LogQL results and Grafana Explore screenshots are pending.

## 9. Stop Monitoring Services

```bash
docker compose -f monitoring/docker-compose.yaml down
```

## 10. Limitations

This setup is intended for a local assessment environment.

Promtail is included to meet the assessment requirements.
Grafana Alloy is recommended for future implementations.

## Actual Validation Results

All three monitoring containers started successfully.

Loki datasource connected successfully in Grafana.

Docker application logs returned HTTP 200 and HTTP 404.

Nomad allocation:
1cbbf166-7805-e6e8-23c2-270d6698e8ea

Nomad missing-page request:
24/Dec/2026:11:31:12 +0000
GET /missing-page HTTP/1.1
Status: 404

Verified labels:
- job: docker
- service: nginx-app
- container: nginx allocation container
- nomad_alloc_id: present

Non-200 filtering was successfully verified through Loki API.
