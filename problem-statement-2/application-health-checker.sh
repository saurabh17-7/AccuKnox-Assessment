
#!/bin/bash

# Check if application URL is provided
if [ $# -lt 1 ] || [ $# -gt 3 ]; then
    echo "Usage: $0 <URL> [CA_CERTIFICATE] [RESOLVE]"
    exit 2
fi

APP_URL="$1"
CA_CERT="${2:-}"
RESOLVE="${3:-}"

# Configure log directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
LOG_FILE="$LOG_DIR/application-health.log"

mkdir -p "$LOG_DIR" || exit 2

# Display output and save it to log file
exec > >(tee -a "$LOG_FILE") 2>&1

# Configure curl options
CURL_OPTIONS=(
    --silent
    --show-error
    --location
    --connect-timeout 5
    --max-time 10
    --output /dev/null
    --write-out "%{http_code} %{time_total}"
)

# Support self-signed TLS certificates
if [ -n "$CA_CERT" ]; then
    CURL_OPTIONS+=(--cacert "$CA_CERT")
fi

# Optional local hostname resolution
if [ -n "$RESOLVE" ]; then
    CURL_OPTIONS+=(--resolve "$RESOLVE")
fi

echo "========================================"
echo "      APPLICATION HEALTH CHECKER"
echo "========================================"
echo "Date: $(date)"
echo "Application URL: $APP_URL"
echo "----------------------------------------"

# Send HTTP request
RESPONSE=$(curl "${CURL_OPTIONS[@]}" "$APP_URL")
CURL_EXIT_CODE=$?

# Extract HTTP status and response time
read -r HTTP_STATUS RESPONSE_TIME <<< "$RESPONSE"

echo "HTTP Status Code: ${HTTP_STATUS:-000}"
echo "Response Time: ${RESPONSE_TIME:-N/A} seconds"

# Determine application health
if [ "$CURL_EXIT_CODE" -ne 0 ]; then
    echo "Application Status: DOWN"
    echo "Reason: Connection or request failed"
    RESULT=1

elif [[ "$HTTP_STATUS" =~ ^2[0-9][0-9]$ ]]; then
    echo "Application Status: UP"
    echo "Reason: Application is responding successfully"
    RESULT=0

else
    echo "Application Status: DOWN"
    echo "Reason: Unexpected HTTP status code"
    RESULT=1
fi

echo "----------------------------------------"
echo "Log File: $LOG_FILE"
echo "========================================"
echo "       HEALTH CHECK COMPLETED"
echo "========================================"
echo ""

exit "$RESULT"
