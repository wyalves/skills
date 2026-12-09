---
name: aws-parameter-store-ops
description: Inspect, retrieve, create, or update AWS Systems Manager Parameter Store parameters with awscli, preserving secret confidentiality and the user's requested scope.
---

# AWS Parameter Store operations

Use AWS CLI `ssm` commands to inspect and manage Systems Manager Parameter Store. Work against the live account and region: before an operation, confirm the active identity with `aws sts get-caller-identity` and the effective region/profile (`aws configure list` or explicit `--profile`/`--region`). Never assume the account, profile, or region from earlier work. If credentials or network access fail, report the exact boundary; do not switch identities silently.

## Naming convention

The current convention is hierarchical PascalCase:

`/<environment>/<Service>/<SettingName>`

Use `/prd`, `/stg`, or `/hml` for production, staging, or homologation. `/hml` is legacy but still in use. Preserve the exact existing service capitalization and path when operating on an existing parameter. For new names, follow this convention and inspect nearby parameters for the service/environment before proposing a name. Historical parameters may use other prefixes or casing; treat those as exceptions, not the pattern to extend unless the user explicitly requests it.

## Read and inventory

- Run AWS CLI requests sequentially; do not launch parallel calls against SSM or other AWS APIs for the same task.
- Avoid bursts of calls. Request only the names/metadata or values needed, and pause briefly between calls when a workflow requires several reads or writes.
- On `TooManyRequestsException`, throttling, or equivalent rate-limit responses, stop issuing requests, wait with exponential backoff (and jitter when available), then retry only the failed request. Do not rapidly repeat describe/list calls.
- List names and metadata with `aws ssm describe-parameters`; paginate fully when the user asks for all parameters. Use a larger `--page-size` where useful and handle throttling by backing off rather than rapidly repeating requests.
- Prefer projections such as `Name`, `Type`, `Tier`, `Version`, `LastModifiedDate`, and `Description`. `describe-parameters` does not return parameter values.
- Read a value only when requested. `get-parameter` without `--with-decryption` returns a SecureString encrypted. Use `--with-decryption` only when the user expressly needs the plaintext for the task; do not expose the value in tool output, logs, summaries, or final responses unless explicitly asked and necessary.
- For metadata-only verification, use a JMESPath query that excludes `Value`. Be especially careful with `get-parameters-by-path` and `get-parameter-history`, which can return values.
- Parameter names and descriptions can themselves reveal sensitive system details. Return only the requested scope; summarize or redact names when a full inventory is unnecessary.

## Create and update

Before writing, establish the exact parameter name, environment, type, and intended value/source. Check whether the name already exists and inspect only metadata first. If the requested create collides with an existing parameter, stop and clarify instead of overwriting. For an update, use `--overwrite` only when the user clearly requested updating that exact parameter. Preserve the existing type unless a type change was explicitly requested and its impact is understood.

Use `aws ssm put-parameter` with an explicit `--region` and `--type` (`String`, `StringList`, or `SecureString` as appropriate). For `SecureString`, retain the current KMS key when updating unless the user requested a key change; for a new secret, use the account's intended key and do not assume a customer-managed key is interchangeable with `alias/aws/ssm`. Do not place secret literals in command text, shell history, or echoed output. Use an approved secure input mechanism, restrict any temporary secret-bearing file to the current user, and remove only that exact temporary file after the operation.

After a successful write, verify with a metadata-only `get-parameter` query (name/type/version; omit `Value`). If the user needs value verification, compare it without printing it. Report the resulting version and whether it was created or updated, not secret contents.

## Deletion and test parameters

Do not delete or clean up real parameters unless the user explicitly asked to delete the exact parameter. For a temporary test, use a unique clearly marked name in a non-production namespace, confirm it is absent before creation, and delete only that exact test parameter after validating the read/write path. Never test writes against `/prd` or an existing application parameter. Report cleanup status; if cleanup fails, identify the exact remaining test name and stop.

## Reporting

State the account/region checked, exact parameter name when appropriate, operation/result, and validation boundary. Do not claim a change succeeded without the CLI success response and readback. Do not reveal decrypted values, credentials, access keys, or secret-bearing command arguments in progress updates or final responses.
