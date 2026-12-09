---
name: aws-api-gateway-ops
description: Inspect, explain, diagnose, or change AWS API Gateway REST and HTTP/WebSocket APIs with awscli, including routes, integrations, stages, variables, deployments, custom domains, and CloudTrail history.
---

# AWS API Gateway operations

Use this skill when the user asks to inspect, list, analyze, troubleshoot, or modify API Gateway resources through AWS CLI. It guides the workflow; it does not grant AWS access or permission to make changes.

## Context for this workspace

For the five priority REST APIs, read [`references/aws-api-gateway-context.md`](references/aws-api-gateway-context.md) when relevant. It is a snapshot from 2026-10-07, not live truth. Re-query AWS before reporting current state or proposing a change. For any other API, discover it from the active account and region rather than assuming it is in the context file.

The context covers:

- `8tuekh42oe` — `[OFICIAL] API Externa`
- `dkkgh40sr0` — `Backoffice API PROD`
- `kzm1quappi` — `Backoffice API HML`
- `n4502y39g7` — `Internet Banking`
- `7p1jfsv7e7` — `[OFICIAL] Mobile API`

## Workflow

1. **Establish the AWS context.** Check the active profile and region with `aws configure list`; use `aws sts get-caller-identity` to confirm the account/principal when needed. Never print or copy access keys, secret keys, session tokens, or credential files. Do not assume the account, profile, or `us-east-1`; verify them for the task.
2. **Read live state first.** Use `aws apigateway` for REST APIs and `aws apigatewayv2` for HTTP/WebSocket APIs. Let AWS CLI paginate by default. Avoid `--no-paginate`; summarize fields instead of emitting huge nested integration payloads. For a target route, retrieve its resource ID, verb, method authorization/API-key flags, and integration details specifically.
3. **Resolve the public path to the backend.** Check custom-domain base-path mappings when the user-facing URL includes a prefix. Trace: domain/base path → API stage → resource path and HTTP method → integration URI → VPC Link/connection → expanded stage-variable values. A URL prefix may be supplied by the custom-domain mapping and therefore not appear in the API resource tree.
4. **Inspect all relevant security and behavior.** Check method `authorizationType`, `apiKeyRequired`, authorizers, resource policy, request/path parameter mappings, integration type/URI/HTTP method, connection type/ID, timeout, response mappings, CORS/`OPTIONS`, and stage settings. `apiKeySource=HEADER` alone does not mean an API key is required. A generic `ANY` on `{proxy+}` may already route a requested endpoint; inspect its path mapping and do not create duplicate methods unnecessarily.
5. **Separate API definition from deployed behavior.** Read stage `deploymentId`, deployment creation time/description, stage variables/settings, and base-path mapping. A route present in the current API configuration is not proof it is present in the deployment serving a stage. If the question is whether a route is live, verify the deployed stage (for example, by inspecting its export or safely checking the deployed endpoint); otherwise state the verification boundary.
6. **Attribute deployments with CloudTrail.** Search `CreateDeployment` events and match `requestParameters.restApiId`, `stageName`, and `responseElements.id`. Report the recorded IAM username/principal, time, description, and stage. CloudTrail identifies the AWS principal, which may not prove the real-world person behind a shared or assumed identity. Never expose access-key IDs or other credentials; do not include source IP unless asked.
7. **Make only requested changes.** Read-only requests authorize inspection only. For mutations, confirm the exact API, route, verb, region, and stage from the request/current state. Do not infer production from an API name or from the public path. Keep the chosen authorization, API-key, CORS, request/response, and integration behavior consistent with the nearest relevant route unless the user specifies otherwise; surface material differences before applying them.
8. **Treat deployment as a separate release action.** Adding or changing a method/integration alters the API configuration; `create-deployment` publishes that configuration to a stage. Do not publish merely because a route was added. If the user has not made clear whether to publish, or which stage to publish to, ask before deployment. A production deployment requires explicit authorization for the production stage. Do not delete/recreate a stage or change a custom-domain mapping as a substitute for deployment.
9. **Verify proportionally and report evidence.** After an authorized change, read back the specific method/integration/stage/deployment and report what changed, where it was published, and what was verified. Do not claim an end-to-end backend test unless one was actually run and requested. Distinguish API configuration from published stage state.

## AWS throttling

- Run AWS CLI requests sequentially; do not launch parallel calls against API Gateway or other AWS APIs for the same task.
- Avoid bursts of calls. Request only the resources and fields needed, and pause briefly between calls when a workflow requires several reads or writes.
- On `TooManyRequestsException`, throttling, or equivalent rate-limit responses, stop issuing requests, wait with exponential backoff (and jitter when available), then retry only the failed request. Do not immediately retry in a tight loop.
- Keep pagination enabled for complete inventories, but avoid repeating a full inventory when a targeted read is sufficient.

## Safe execution

- Follow the active Kiro environment and approval rules. If AWS network access is blocked, use the approved escalation path for the specific read or write; do not route around the sandbox with another tool.
- Treat stage variables and integration URIs as operational configuration. They may reveal internal endpoints; avoid copying them into public artifacts. Never treat stage variables as a secret store.
- Do not change API Gateway settings, invoke business operations, deploy stages, or alter CloudTrail-related infrastructure for a diagnostic request.
- Prefer a concise table for inventories and route mappings. Include IDs, methods, stages, region/account context, and the evidence boundary when useful.
