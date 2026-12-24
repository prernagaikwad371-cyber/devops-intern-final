
#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://localhost:8080}"

echo "Checking application at: $URL"

if ! HTTP_CODE=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 10 "$URL"); then
    echo "FAILURE: Unable to connect to $URL" >&2
    exit 1
fi

if [ "$HTTP_CODE" = "200" ]; then
    echo "SUCCESS: Application is healthy (HTTP 200)"
    exit 0
else
    echo "FAILURE: Expected HTTP 200, received HTTP $HTTP_CODE" >&2
    exit 1
fi
