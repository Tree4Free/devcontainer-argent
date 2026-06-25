#!/bin/sh
set -e

echo "Activating feature 'argent'"

# Feature options are passed in as uppercased environment variables.
VERSION="${VERSION:-latest}"
TELEMETRY="${TELEMETRY:-true}"

# Build the argent init flags from the feature options.
INIT_FLAGS="-y"
if [ "${TELEMETRY}" = "false" ]; then
    INIT_FLAGS="${INIT_FLAGS} --no-telemetry"
fi

echo "Running: npx --yes @swmansion/argent@${VERSION} init ${INIT_FLAGS}"
npx --yes "@swmansion/argent@${VERSION}" init ${INIT_FLAGS}
