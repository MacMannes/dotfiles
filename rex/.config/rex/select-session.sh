#!/bin/sh
# Switch every Rex app attached to this float's session (local or remote, e.g.
# over Tailscale) to a session. Usage: select-session.sh <session-id> <label>
set -u

# Floats get REX_BLOCK but no REX_SESSION, so look the session up from the block.
float_session=$(rex block inspect "$REX_BLOCK" --json | jq -r '.session_id')
clients=$(rex api call session.list_clients "{\"session_id\":\"$float_session\"}" |
    jq -r '.clients[] | select(.info.kind == "app") | .client_id')
failures=""
for client in $clients; do
    # A freshly created session may not have reached the app yet; wait for it.
    for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
        rex api call client.list | jq -e --arg c "$client" --arg s "$1" \
            '.clients[] | select(.client_id == $c) | (.session_ids // []) | index($s)' >/dev/null && break
        sleep 0.1
    done
    error=$(rex -C "$client" do session.select session_id="$1" 2>&1) || {
        # A timeout means the app is slow or unreachable; the switch may still land.
        case "$error" in
        *"did not answer within"*) ;;
        *) failures="$failures\n$client: $error" ;;
        esac
    }
done
if [ -n "$failures" ]; then
    printf '\nCould not switch to "%s":%b\nPress Return to close.' "$2" "$failures"
    read -r _
fi
