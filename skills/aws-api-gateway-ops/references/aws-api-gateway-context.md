# Contexto dos API Gateways prioritários

> Referência operacional para futuras alterações. Levantamento somente leitura via AWS CLI em `us-east-1`, realizado em 2026-10-07. Estado da conta pode mudar; reconsultar antes de qualquer alteração. Valores de credenciais não foram consultados nem registrados.

## Escopo e visão comum

| ID | Nome | Tipo | Stages observados |
|---|---|---|---|
| `8tuekh42oe` | `[OFICIAL] API Externa` | REST, EDGE | `hml`, `prd` |
| `dkkgh40sr0` | `Backoffice API PROD` | REST, PRIVATE | `prod` |
| `kzm1quappi` | `Backoffice API HML` | REST, PRIVATE | `hml` |
| `n4502y39g7` | `Internet Banking` | REST, EDGE | `hml`, `prd` |
| `7p1jfsv7e7` | `[OFICIAL] Mobile API` | REST, EDGE | `hml`, `pprd`, `prd` |

Os cinco são REST APIs na região `us-east-1`; não foi encontrado authorizer configurado em nenhum. As integrações inspecionadas usam majoritariamente `HTTP_PROXY` para serviços atrás de `VPC_LINK`, com URI montada usando `${stageVariables.<nome>}`. `OPTIONS`/CORS aparece com frequência, às vezes como `MOCK`; rotas de domínio podem usar `ANY` e `{proxy+}`, convivendo com operações explícitas (`GET`, `POST`, `PATCH`, etc.). Não presumir que toda rota segue o mesmo padrão: revisar método e integração exatos antes de replicar.

Padrões transversais observados:

- Prefixos versionados `/api/v1`, `/api/v2`, `/v1` e `/v2`; subdomínios funcionais como `pix`, `backoffice`, `transactions`, `charges`, `cards`, `bank-accounts` e `regulatory`.
- Recursos parametrizados usam `{id}`, `{accountNumber}`, `{proxy+}` etc. O método de integração mapeia parâmetros de path quando necessário.
- Integrações privadas apontam para DNS interno de NLB com porta e, em geral, prefixo de serviço. Os valores são sem esquema `http://`; o próprio URI da integração acrescenta `http://`.
- Limite de throttling de stage observado: `10.000` req/s e burst `5.000`, quando há configuração explícita. Cache de método/cluster desativado nos stages inspecionados. X-Ray (`tracingEnabled`) desativado.
- `apiKeySource=HEADER` nos cinco, mas isso não significa que as rotas exijam API key: os métodos observados normalmente têm `apiKeyRequired=false`. Confirmar por método.
- As APIs PRIVATE têm resource policy permitindo `execute-api:Invoke` para `*`; a acessibilidade efetiva ainda depende do endpoint privado, VPC endpoint, rede e demais políticas. Não interpretar a policy isoladamente como exposição pública.

## 1. `[OFICIAL] API Externa` — `8tuekh42oe`

**Papel e endpoint.** API externa para parceiros/BaaS; REST EDGE, criada em 2023-02-17. `apiKeySource=HEADER`, endpoint `execute-api` habilitado. Resource policy permite `execute-api:Invoke` ao principal `*` no ARN da API. Não há authorizer configurado. A amostra de métodos inspecionada mostra `authorizationType=NONE` e `apiKeyRequired=false`; verificar cada método antes de qualquer conclusão de autenticação.

**Organização.** Maior superfície funcional entre as examinadas: rotas `/api/v1` e `/api/v2`, com grupos Pix/DICT/QR Code, transferências, TED, comprovantes, saldos, cobranças, webhooks, formalizações, customers e biller. Usa tanto operações concretas quanto proxies (`ANY`, `{proxy+}`), além de CORS `OPTIONS`. Exemplo observado: `GET /api/v2/transfers/pix/{proxy+}` segue por `HTTP_PROXY` ao backend e encaminha o path `proxy`. Outro exemplo, `POST /api/v1/pix/qrcode/immediate-payment`, encaminha para o serviço de QR Code.

**Integração típica.** `HTTP_PROXY` + `VPC_LINK`; `connectionId` vem de `${stageVariables.vpcLinkId}`; URI aponta para NLB e backend específico; timeout comum de `29.000 ms` (há exceções em outras APIs). Várias rotas usam respostas `200` e modelo `Empty`, compatível com proxy pass-through; confirmar resposta real e mapeamentos para cada método.

**Stages e variáveis.** Valores abaixo são hosts internos/endpoints, não credenciais. HML usa `nlb-hml-private-dd441860c6c5292a.elb.us-east-1.amazonaws.com`; PRD usa `nlb-prod-private-3f0e64f8b20e9491.elb.us-east-1.amazonaws.com`.

| Stage | Perfil e variáveis principais |
|---|---|
| `hml` | `vpcLinkId=ktnu7t`; `automaticUrlApiV1`, `backofficeApiUrl`, `bankstatementUrlV1/V2`, `billPaymentsApiUrlV2`, `chargeWebhooksApiUrlV1`, `chargesApiUrlV1/V2`, `coreBankingApiUrlV1`, `coreBankingExternalApiUrlV1/V2`, `env=stg`, `integrationEngineApiUrl`/`V1`, `medApiUrlV1`, `onboardingApiUrlV1`, `pixApiCustomerFinalV1/V2`, `pixApiExternalV1`, `pixApiUrlBase`, `pixApiUrlV2`, `qrCodeApiUrlV1External`, `qrcodeApiUrlBase`, `transactionReceipt`, `transactionReceiptUrlApiV1`, `transfersApiUrlV1/V2`, `webhooksApiUrl`/`V1`. Exemplo: Pix Customer Final aponta ao serviço na porta `1084`; QR Code externo à `1102`; `vpcLinkId=ktnu7t`.
| `prd` | `vpcLinkId=2idgzy`; conjunto quase igual ao HML: `bankstatementUrlV1/V2`, `billPaymentsApiUrlV2`, `chargeWebhooksApiUrlV1`, `chargesApiUrlV1/V2`, `coreBankingApiUrlV1`, `coreBankingExternalApiUrlV1/V2`, `env=prd`, `integrationEngineApiUrl`/`V1`, `medApiUrlV1`, `onboardingApiUrlV1`, `pixApiCustomerFinalV1/V2`, `pixApiExternalV1`, `pixApiUrlBase`, `pixApiUrlV2`, `qrCodeApiUrlV1External`, `qrcodeApiUrlBase`, `transactionReceipt`, `transactionReceiptUrlApiV1`, `transfersApiUrlV1/V2`, `webhooksApiUrl`/`V1`. Os endpoints são em geral equivalentes ao HML com host de produção e porta de Pix `1086` (HML usa `1084`). `automaticUrlApiV1` e `backofficeApiUrl` aparecem no HML, mas não no PRD consultado. |

**Configuração dos stages.** Ambos sem cache, cluster e tracing. HML: logging `ERROR`, data trace ligado, métricas desligadas, throttle 10.000/5.000, sem WAF associado. PRD: logging `INFO`, data trace ligado, métricas ligadas, mesmo throttle, WAF `WebAclBaaSApi` associado. `dataTraceEnabled=true` pode incluir dados de request/response nos logs; revisar privacidade antes de habilitar ou manter em produção.

**Ponto de atenção para alteração.** No PRD, `transfersApiUrlV1` e `transfersApiUrlV2` aparecem ambos apontando para `/api/v2/external/transfers`, enquanto no HML V1 termina em `/api/v1/external/transfers` e V2 em `/api/v2/external/transfers`. Pode ser intencional ou divergência; confirmar com responsável pelo backend antes de corrigir.

## 2. `Backoffice API PROD` — `dkkgh40sr0`

**Papel e endpoint.** Backoffice de produção; REST PRIVATE, criada em 2022-01-11. Versão declarada `1.0`; `apiKeySource=HEADER`; sem authorizer. Resource policy com `Principal AWS:*` para invocação. Stage observado `prod`.

**Organização.** Prefixos `/api/v1` a `/api/v4`, forte uso de `/api/vN/backoffice/{proxy+}` e domínios irmãos (`cards`, `regulatory`, `dict`, `bank-accounts`, `bancarization`, `ccs`, `oj`, `transaction-receipt`, `checks`, `charges`). Há rotas explícitas para consultas e operações de backoffice e proxies por domínio. CORS `OPTIONS` frequentemente acompanha GET/POST. Exemplos lidos: `/api/v1/backoffice/bank-accounts/{bankAccountNumber}/transactions`, `/api/v1/regulatory/ccs-requests/{ccsNumber}`, `/api/v2/backoffice/{proxy+}`, `/api/v3/backoffice/{proxy+}` e `/api/v4/backoffice/{proxy+}`.

**Stage `prod`.** Variáveis (todas apontam ao NLB de produção `nlb-prod-private-3f0e64f8b20e9491.elb.us-east-1.amazonaws.com`): `bankStatementApiUrl` (porta 1120), `baseUrl` (porta 1105, stream de comprovantes), `ccsManagerUrl` (1128) e `ojApiUrl` (1129). Cache/tracing desligados; logging `INFO`, data trace ligado, métricas desligadas, throttle 10.000/5.000. Sem WAF associado no stage consultado.

## 3. `Backoffice API HML` — `kzm1quappi`

**Papel e endpoint.** Contraparte de homologação do Backoffice; REST PRIVATE, criada em 2021-12-28. Versão declarada `1.0`; `apiKeySource=HEADER`; sem authorizer. Resource policy equivalente à API PROD. Stage observado `hml`.

**Organização.** Grande sobreposição de estrutura com `dkkgh40sr0`, incluindo `/api/v1`–`/api/v4`, `/api/vN/backoffice/{proxy+}`, `/api/v1/cards`, `regulatory`, `dict`, `bank-accounts`, `accountancy`, `bancarization`, `ccs`, `oj`, `transaction-receipt`, `checks` e `charges`. A HML também contém rotas específicas observadas para operações MED (`/api/v1/med/...`) e endpoints auxiliares. Não presumir igualdade perfeita entre HML e PROD: o inventário tem diferenças de rotas.

**Stage `hml`.** Variáveis apontam ao NLB HML `nlb-hml-private-dd441860c6c5292a.elb.us-east-1.amazonaws.com`: `bankStatementApiUrl` (1120), `baseUrl` (1105, stream de comprovantes), `ccsManagerUrl` (1128), `medUrl` (1095) e `ojApiUrl` (1129). Cache desligado; logging `INFO`, data trace ligado, métricas desligadas, throttle 10.000/5.000; WAF `WEB_ACL_GeoLocalization_HML_ELB`; tracing desligado.

## 4. `Internet Banking` — `n4502y39g7`

**Papel e endpoint.** API de canais Internet Banking; REST EDGE, criada em 2023-02-13; versão declarada `2026-06-25T00:00:00Z`. `apiKeySource=HEADER`; sem authorizer; endpoint habilitado. Resource policy permite invocação pelo principal AWS `*`.

**Organização.** Prefixos `/v1` e `/v2` (sem `/api` em boa parte da árvore), com domínios de contas, customers, autenticação/login, payments, transactions/bank-statement, balances, QR Code/Pix, charges, bill-payments, transferências, whitelabel e onboarding. Padrão de operações explícitas com `OPTIONS` para CORS e versões de rota coexistindo. O levantamento de resources sofreu `TooManyRequestsException` em algumas tentativas; os exemplos de rotas são amostrais, não inventário integral validado.

**Stages e variáveis.** HML usa o NLB `nlb-hml-private-dd441860c6c5292a.elb.us-east-1.amazonaws.com`; PRD usa `nlb-prod-private-3f0e64f8b20e9491.elb.us-east-1.amazonaws.com`.

| Stage | Variáveis observadas |
|---|---|
| `hml` | `approverAccessUsersApiUrlV1`, `automaticPixUrlApiV2`, `automaticUrlApiV1`, `backofficeApiUrlV1`, `bankslipsApiUrlV1`, `bankstatementUrl`, `bankstatementUrlV1/V2`, `billPaymentsApiUrlV1`, `chargesApiUrlV1/V2`, `checksApiUrl`/`V1`, `coreUrlApiV1/V2`, `externalPixApiUrlV1`, `integrationEngineApiUrlV1`, `integrationEngineIBApiUrlV1`, `internalPixApiUrlV1`, `operatorAccessUsersApiUrlV1`, `pixApiUrlRawV2`, `pixApiUrlV1/V2`, `qrCodeApiFinalCustomer`, `qrCodeApiUrlV1External`, `transactionReceipt`, `vpcLinkId=ktnu7t`, `whitelabelUrlApiV1`. |
| `prd` | `approverAccessUsersApiUrlV1`, `automaticUrlApiV1`, `backofficeApiUrlV1`, `bankslipsApiUrlV1`, `bankstatementUrl`, `billPaymentsApiUrlV1`, `chargesApiUrlV1/V2`, `checksApiUrl`/`V1`, `coreUrlApiV1/V2`, `integrationEngineApiUrlV1`, `integrationEngineIBApiUrlV1`, `operatorAccessUsersApiUrlV1`, `pixApiUrlRawV2`, `pixApiUrlV1/V2`, `qrCodeApiFinalCustomer`, `qrCodeApiUrlV1External`, `transactionReceipt`, `vpcLinkId=2idgzy`, `whitelabelUrlApiV1`. |

As URLs seguem padrão de host NLB por ambiente, porta por serviço e sufixos `/api/v1` ou `/api/v2`. HML contém algumas variáveis ausentes no PRD (por exemplo `automaticPixUrlApiV2`, `externalPixApiUrlV1`, `internalPixApiUrlV1`); PRD contém outras que não aparecem em HML (`automaticUrlApiV1` existe nos dois, mas as superfícies exatas diferem). Conferir variável referenciada pela integração e stage antes de alterar.

**Configuração dos stages.** HML: logging `OFF`, data trace ligado, métricas desligadas. PRD: logging `INFO`, data trace desligado, métricas desligadas; WAF `WebAclDigitalChannels` associado. Ambos sem cache/tracing e com throttle 10.000/5.000.

## 5. `[OFICIAL] Mobile API` — `7p1jfsv7e7`

**Papel e endpoint.** API oficial para canal Mobile; REST EDGE, criada em 2023-02-03. `apiKeySource=HEADER`; endpoint `execute-api` desabilitado; sem resource policy configurada e sem authorizer. A API pode continuar acessível pelo domínio customizado/stages publicados; endpoint `execute-api` desabilitado não significa API inativa.

**Organização.** Rotas organizadas por `/v1` e `/v2`, com subdomínios Pix/QR Code, pagamentos, transferências, cobranças, core banking, contas, cartões, MED, comprovantes e whitelabel. Recursos concretos junto a proxies por domínio e rotas `OPTIONS` de CORS. O endpoint padrão está desabilitado; confirmar custom domains/base path mappings antes de mudanças de publicação/endpoint.

**Stages e variáveis.** HML usa `nlb-hml-private-dd441860c6c5292a.elb.us-east-1.amazonaws.com`; produção usa `nlb-prod-private-3f0e64f8b20e9491.elb.us-east-1.amazonaws.com`.

| Stage | Variáveis observadas |
|---|---|
| `hml` | `authUrlApiV1`, `automaticUrlApiV2`, `bankStatementUrlApiV1`, `bankslipCipApiV1`, `cardsUrlApiV1`, `chargesUrlApiV1`, `coreBankingUrlApiV1/V2`, `delcardApiV1`, `medApiUrlV1External`, `openFinanceUrlApiV1`, `paymentUrlApiV1/V2`, `pixApiCustomerFinalV2/V3`, `pixDictClaimsUrlApiV2`, `pixDictKeysUrlApiV2`, `pixPaymentInitializationUrlApi`, `pixQrCodeApiUrlV2`, `pixUrlApiV2`, `qrCodeApiUrlV1External`, `recurrentUrlApiV1`, `transactionReceipt`, `transfersUrlApi`, `transfersUrlApiV1/V2`, `vpcLinkId=ktnu7t`, `whitelabelUrlApiV1`. |
| `pprd` | Subconjunto de produção: `authUrlApiV1`, `bankslipCipApiV1`, `coreBankingUrlApiV1`, `paymentUrlApiV1`, `pixDictClaimsUrlApiV2`, `pixDictKeysUrlApiV2`, `pixPaymentInitializationUrlApi`, `pixQrCodeApiUrlV2`, `transfersUrlApiV1`, `vpcLinkId=2idgzy`. Usa NLB de produção; algumas rotas usam portas `2085`/`2088`. Method settings não definidos (retornam vazios). |
| `prd` | `authUrlApiV1`, `automaticUrlApiV2`, `bankStatementUrlApiV1`, `bankslipCipApiV1`, `cardsUrlApiV1`, `chargesUrlApiV1`, `coreBankingUrlApiV1/V2`, `delcardApiV1`, `medApiUrlV1External`, `openFinanceUrlApiV1`, `paymentUrlApiV1/V2`, `pixApiCustomerFinalV2/V3`, `pixDictClaimsUrlApiV2`, `pixDictKeysUrlApiV2`, `pixPaymentInitializationUrlApi`, `pixQrCodeApiUrlV2`, `pixUrlApiV2`, `qrCodeApiUrlV1External`, `recurrentUrlApiV1`, `transactionReceipt`, `transfersUrlApi`, `transfersUrlApiV1/V2`, `vpcLinkId=2idgzy`, `whitelabelUrlApiV1`. |

**Configuração dos stages.** HML: logging `INFO`, data trace ligado. `pprd`: method settings vazios, então não inferir logging/throttle efetivo a partir da ausência. PRD: logging `ERROR`, data trace ligado, métricas ligadas. Os três stages sem cache/tracing e com throttle 10.000/5.000 nos stages que especificam `*/*`; sem WAF associado nos resultados consultados. Data trace ligado em HML e PRD merece atenção para dados pessoais/financeiros em logs.

## Procedimento recomendado antes de alterar

1. Reconsultar `get-rest-api`, `get-resources --embed methods`, `get-stages`, `get-authorizers`, `get-domain-names` e `get-base-path-mappings` para o ID alvo; este documento é referência, não estado garantido.
2. Para uma rota, identificar `resourceId`, `httpMethod`, `authorizationType`, `apiKeyRequired`, request parameters/models e `methodIntegration` (tipo, URI, VPC Link, timeout, request/response mappings).
3. Confirmar que cada `${stageVariables.nome}` usado pela integração existe em todos os stages de destino e aponta ao ambiente/versão certos. Comparar HML/PRD e identificar divergências intencionais.
4. Em mudanças de método/integração, publicar deployment no stage adequado. Em APIs private, conferir VPC endpoint e resource policy; em APIs EDGE, conferir custom domain/base path mapping, WAF e endpoint padrão.
5. Não copiar automaticamente `dataTraceEnabled=true`, throttling, autorização, CORS ou mapeamentos entre APIs: os cinco têm diferenças por método e stage.

## Limitações do levantamento

- Consulta observada em `us-east-1` e conta AWS ativa na sessão; não foram enumeradas outras regiões/contas.
- Alguns inventários completos de resources excederam o limite de saída e dois gateways retornaram `TooManyRequestsException` durante tentativa de leitura detalhada. Para `n4502y39g7`, as rotas listadas acima são apenas padrões e exemplos. A árvore resumida e os stages foram consultados; confirmar o recurso individual diretamente na AWS antes de editar.
- Não foram exportados OpenAPI, custom domains, base path mappings, deployments, models, validators, gateway responses, client certificates, VPC endpoint associations ou configurações completas de todas as integrações.
- Valores de endpoints internos refletem a leitura de 2026-10-07. Reconsultar antes de usar; variáveis são configuração operacional visível no API Gateway e não devem ser tratadas como armazenamento de segredos.
