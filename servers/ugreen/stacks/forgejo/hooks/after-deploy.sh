#!/usr/bin/env bash
set -euo pipefail

container_name="forgejo"
health_status=""

for attempt in $(seq 1 60); do
    health_status="$(docker inspect -f '{{.State.Health.Status}}' "$container_name" 2>/dev/null || true)"
    if [[ "$health_status" == "healthy" ]]; then
        break
    fi
    sleep 2
done

if [[ "$health_status" != "healthy" ]]; then
    printf '[labnet] warning: %s is not healthy, skipping Authentik login setup\n' "$container_name" >&2
    exit 0
fi

docker exec -u git "$container_name" sh -ec '
    if [ -z "$AUTHENTIK_CLIENT_ID" ] || [ -z "$AUTHENTIK_CLIENT_SECRET" ]; then
        echo "[labnet] Forgejo: AUTHENTIK_CLIENT_ID not set, skipping Authentik login setup"
        exit 0
    fi
    source_id="$(forgejo admin auth list | awk "\$2 == \"authentik\" { print \$1 }")"
    if [ -n "$source_id" ]; then
        forgejo admin auth update-oauth --id "$source_id" --key "$AUTHENTIK_CLIENT_ID" --secret "$AUTHENTIK_CLIENT_SECRET" --auto-discover-url "$AUTHENTIK_DISCOVERY_URL" --scopes "openid email profile"
        echo "[labnet] Forgejo: updated Authentik login"
    else
        forgejo admin auth add-oauth --name authentik --provider openidConnect --key "$AUTHENTIK_CLIENT_ID" --secret "$AUTHENTIK_CLIENT_SECRET" --auto-discover-url "$AUTHENTIK_DISCOVERY_URL" --scopes "openid email profile"
        echo "[labnet] Forgejo: added Authentik login"
    fi
'
