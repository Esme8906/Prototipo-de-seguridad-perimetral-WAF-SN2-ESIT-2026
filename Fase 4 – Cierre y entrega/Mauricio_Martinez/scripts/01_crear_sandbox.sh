#!/usr/bin/env bash
set -euo pipefail

SANDBOX_PROJECT="waf-shield-esit-sn2-2026"
REGION="us-central1"
SERVICE="waf-sandbox-webapp"
POLICY="waf-sandbox-policy-f4"

gcloud services enable run.googleapis.com cloudbuild.googleapis.com compute.googleapis.com logging.googleapis.com --project="$SANDBOX_PROJECT"

gcloud run deploy "$SERVICE" \
    --project="$SANDBOX_PROJECT" \
    --source="$HOME/fase4-sandbox/webapp" \
    --region="$REGION" \
    --port=8080 \
    --allow-unauthenticated \
    --ingress=all

gcloud compute network-endpoint-groups create neg-sandbox-waf \
    --project="$SANDBOX_PROJECT" --region="$REGION" \
    --network-endpoint-type=serverless --cloud-run-service="$SERVICE"

gcloud compute backend-services create bs-sandbox-waf \
    --project="$SANDBOX_PROJECT" --protocol=HTTP --global \
    --enable-logging --logging-sample-rate=1.0

gcloud compute backend-services add-backend bs-sandbox-waf \
    --project="$SANDBOX_PROJECT" --global \
    --network-endpoint-group=neg-sandbox-waf --network-endpoint-group-region="$REGION"

gcloud compute url-maps create um-sandbox-waf --project="$SANDBOX_PROJECT" --default-service=bs-sandbox-waf
gcloud compute target-http-proxies create proxy-sandbox-waf --project="$SANDBOX_PROJECT" --url-map=um-sandbox-waf
gcloud compute addresses create ip-sandbox-waf --project="$SANDBOX_PROJECT" --ip-version=IPV4 --global
gcloud compute forwarding-rules create fr-sandbox-waf --project="$SANDBOX_PROJECT" --address=ip-sandbox-waf --global --target-http-proxy=proxy-sandbox-waf --ports=80

gcloud compute security-policies create "$POLICY" --project="$SANDBOX_PROJECT" --description="Sandbox Fase 4 Cloud Run"

gcloud compute security-policies rules create 1000 \
    --project="$SANDBOX_PROJECT" --security-policy="$POLICY" --src-ip-ranges="*" \
    --action=throttle --rate-limit-threshold-count=5 --rate-limit-threshold-interval-sec=60 \
    --conform-action=allow --exceed-action=deny-429 --enforce-on-key=IP --description="P1000 Throttle 5 req/60s"

gcloud compute security-policies rules create 2000 \
    --project="$SANDBOX_PROJECT" --security-policy="$POLICY" \
    --expression="evaluatePreconfiguredWaf('sqli-v33-stable')" --action=deny-403 --description="P2000 SQLi"

gcloud compute security-policies rules create 3000 \
    --project="$SANDBOX_PROJECT" --security-policy="$POLICY" \
    --expression="evaluatePreconfiguredWaf('xss-v33-stable')" --action=deny-403 --description="P3000 XSS"

gcloud compute backend-services update bs-sandbox-waf --project="$SANDBOX_PROJECT" --security-policy="$POLICY" --global

SANDBOX_IP=$(gcloud compute addresses describe ip-sandbox-waf --project="$SANDBOX_PROJECT" --global --format="value(address)")
echo "SANDBOX LISTO EN IP: http://$SANDBOX_IP"
