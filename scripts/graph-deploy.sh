#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="$(mktemp)"
trap 'rm -f "$LOG_FILE"' EXIT

if [ "${GRAPH_DEPLOY_STUDIO}" = "true" ]; then
  graph deploy \
    --studio \
    --deploy-key "${GRAPH_DEPLOY_KEY}" \
    "${GRAPH_SUBGRAPH_NAME}" \
    "${GRAPH_CONFIG_FILE}" \
    --version-label "${GRAPH_VERSION_LABEL}" | tee "$LOG_FILE"
else
  graph deploy \
    --access-token "${GRAPH_ACCESS_TOKEN}" \
    "${GRAPH_ACCOUNT}/${GRAPH_SUBGRAPH_NAME}" \
    "${GRAPH_CONFIG_FILE}" \
    --ipfs https://api.thegraph.com/ipfs/ \
    --node https://api.thegraph.com/deploy/ | tee "$LOG_FILE"
fi

if [ "${GRAPH_DEPLOY_STUDIO}" = "true" ]; then
  studio_query_url="$(grep -Eo 'https://api\.studio\.thegraph\.com/query/[A-Za-z0-9_-]+/[A-Za-z0-9_-]+/[A-Za-z0-9._-]+' "$LOG_FILE" | tail -n 1 || true)"

  if [ -n "$studio_query_url" ]; then
    echo "studio_query_url=$studio_query_url" >> "$GITHUB_OUTPUT"
  else
    echo "Unable to parse Studio query URL from deploy output. Ensure you are using the latest graph-cli." >&2
  fi
fi
