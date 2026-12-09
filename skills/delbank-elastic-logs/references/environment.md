# Delbank Elastic environment notes

Non-secret facts about the Delbank Elastic/Kibana setup. Update this file when you confirm a fact against the live system, with the date. Never add credentials or log contents here.

| Item | Value | Status |
| --- | --- | --- |
| Kibana | `http://elasticsearch.internal.delbank.com.br:5601` (plain http; https fails with "wrong version number") | Confirmed 2026-11-30 |
| Elasticsearch | `https://elasticsearch.internal.delbank.com.br:9200`, cluster `delbank-elk`. Certificate is not trusted by the system CA store, so curl needs `-k` | Confirmed 2026-11-30 |
| Version | Kibana and Elasticsearch 9.2.3 | Confirmed 2026-11-30 |
| Account | `read_only` (Basic auth, credentials in `~/.kiro/secrets/delbank/elastic-kibana.curl`), role `ro_full_role` | Confirmed 2026-11-30 |
| Kibana Console proxy | Disabled: `POST /api/console/proxy` returns HTTP 400 "not available with the current configuration". The helper's `es` command does not work | Confirmed 2026-11-30 |
| Allowed on ES | `_search`, `_count`, `_field_caps`, `_resolve/index`, `GET /` work. `_cat/indices` is denied (needs `monitor`) | Confirmed 2026-11-30 |
| Main log indices | Rollover indices behind write aliases: `bank-accounts-prd-0000NN` (BankAccounts.API, HTTP request logs) and `core-banking-consumers-prd-0000NN` (QueueConsumers.API: Pix cash-out, anti-fraud, status updates). Search with `bank-accounts-prd-*,core-banking-consumers-prd-*`. There is no `core-consumers-prd`. Other: `core-pic-api-prd`, `kyc-consumer-prd`, `debezium-consumer-prd`, `pic-cdc-consumer-prd`, and `-stg` variants | Confirmed 2026-11-30 |
| Fields | `@timestamp` (UTC), `level` (`info`/`warn`/`error`), `logger`, `message`, `exception.*`, `application.name`, `container_name`, `business.*` (e.g. `business.endToEndId`, `business.idempotencyKey`, `business.errCode`, `business.bankAccount`, `business.externalId`, `business.responseContent`), `request.correlationId`. Use `.keyword` subfields for term filters/aggregations | Confirmed 2026-11-30 |
| Account fields (bank-accounts) | Plain account number in `loggedUser.bankAccount`, `business.bankAccount`, `business.bankAccountNumber`, `business.accountNumber` and in `request.path` (e.g. `/api/v1/bank-accounts/<n>`). `security.accountNumber` is the uppercase SHA-256 hex of the account number. `security.clientIp` holds real client IPs; `security.clientASN` is almost always 13335 (Cloudflare) | Confirmed 2026-12-04 |
| Retention (bank-accounts) | Oldest doc on 2026-12-04 was 2026-10-02, so about 60 days are searchable | Confirmed 2026-12-04 |
| Pix tracing | E2E id appears only on the status-update log; follow `business.idempotencyKey` (`DELBANKPIX-<n>`) to get the full flow (HTTP request, anti-fraud result, status change, errors) | Confirmed 2026-11-30 |
| PiC indices | `core-pic-api-prd-*` / `-stg-*` (alias `core-pic-api-prd-write`), `pic-anti-fraud-prd-*`, `pic-kyc-api-prd-write`. core-pic-api docs: `message`, `level`, `hostname`, `trace` (stack) and the raw JSON line in `event.original`; `kubernetes.pod_name`. Long log lines (e.g. routine execution summaries `[DICT-CHECK] {...}`) are split into several docs of ~16 KB, so phrase matches can miss text cut at a boundary | Confirmed 2026-12-02 |
| Network | Needs Delbank VPN (tun0/tun1). Fails when the Kiro command sandbox is on with network blocked | Confirmed 2026-11-30 |
