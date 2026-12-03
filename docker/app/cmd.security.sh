#!/usr/bin/env bash
#
# Startup wrapper for the "security" image (see Dockerfile.security).
#
# Why this exists:
#   Spring Boot binds an EMPTY environment variable (e.g. TOLGEE_PLAUSIBLE_DOMAIN="")
#   to the empty string, not to null. Several code paths only test `== null` or use
#   `?.let { ... }` (Plausible reporter, PostHog configuration), so a blank value
#   would silently ENABLE the integration instead of disabling it.
#   Unsetting blank variables here gives "empty" the meaning people expect: "not configured".
#
# The actual startup logic stays in cmd.sh, which we exec at the end.

# Optional integrations that must be either unset or fully configured, never blank.
BLANKABLE_VARS=(
    TOLGEE_SENTRY_SERVER_DSN
    TOLGEE_SENTRY_CLIENT_DSN
    TOLGEE_POST_HOG_API_KEY
    TOLGEE_POST_HOG_HOST
    TOLGEE_PLAUSIBLE_DOMAIN
    TOLGEE_CHATWOOT_TOKEN
)

for var_name in "${BLANKABLE_VARS[@]}"; do
    # ${!var_name} is bash indirect expansion: the value of the variable named in $var_name.
    if [ -n "${!var_name+x}" ] && [ -z "${!var_name}" ]; then
        unset "$var_name"
    fi
done

exec /app/cmd.sh
