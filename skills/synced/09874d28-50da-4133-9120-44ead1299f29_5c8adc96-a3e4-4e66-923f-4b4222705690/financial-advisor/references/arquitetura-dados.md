# Arquitetura de dados

Ler quando: for criar o diretório do usuário pela primeira vez, for escrever em qualquer arquivo, ou o usuário perguntar onde os dados moram.

## Onboarding (primeira vez)

Perguntar ao usuário onde quer o diretório de dados. Sugerir `~/financas/`. Então:

```
financas/
├── estado.yaml
├── ledger.csv
├── decisoes.csv
└── relatorios/
```

Copiar os templates de `assets/templates/`. Rodar `git init` no diretório e fazer o primeiro commit.

Depois, na conversa, levantar o mínimo para o estado inicial:

- Renda líquida mensal e sua previsibilidade (fixa, variável, mista)
- Compromissos fixos com teto definido
- Dívidas com saldo e taxa
- Saldo em reserva hoje
- Como ele quer chamar os grupos de gasto (respeitar o vocabulário dele; se não tiver preferência, propor: essencial, estilo de vida, aquisições, crescimento)

Não perguntar tudo de uma vez. Três perguntas por vez, no máximo.

## Separação por padrão de mutação

A divisão dos arquivos não é por assunto, é por como cada coisa muda.

| Arquivo | Mutação | Regra |
|---|---|---|
| `ledger.csv` | append-only | Nunca editar linha existente. Corrigir com estorno. |
| `estado.yaml` | sobrescrita versionada | Pequeno, legível, cada mudança vira commit. |
| `decisoes.csv` | append-only | Uma linha por veredito. Resultado preenchido depois. |
| `relatorios/` | descartável | Sempre regenerável do ledger. |

## Esquemas

### ledger.csv

```
id,data,descricao,valor,tipo,categoria,pilar,origem,confianca,estorno_de
```

- `id` — estável, determinístico. Sugestão: hash curto de data + valor + descrição bruta. É o que garante idempotência na reimportação.
- `valor` — negativo para saída, positivo para entrada. Nunca usar coluna separada de débito e crédito.
- `tipo` — `real`, `previsto`, `estorno`
- `origem` — nome do arquivo ou "manual"
- `confianca` — `medido`, `estimado`, `suposto`
- `estorno_de` — id da linha corrigida, quando aplicável

### estado.yaml

```yaml
versao: 1
atualizado_em: 2026-09-20
renda:
  liquida_mensal: 0
  previsibilidade: fixa      # fixa | variavel | mista
  prazo_medio_recebimento_dias: 0
fase: 1
pilares:
  - nome: essencial
    teto_percentual: 0
  - nome: estilo_de_vida
    teto_percentual: 0
  - nome: aquisicoes
    teto_percentual: 0
  - nome: crescimento
    teto_percentual: 0
metas:
  reserva_meses_alvo: 6
  definidas_em: 2026-09-20
premissas:
  moradia_custo_all_in: 0
  composicao_familiar: ""
  ultima_mudanca_relevante: 2026-09-20
dividas:
  - nome: ""
    saldo: 0
    taxa_mensal: 0
    parcelas_restantes: 0
```

Se `premissas.ultima_mudanca_relevante` for mais recente que `metas.definidas_em`, as metas estão vencidas. Avisar antes de analisar.

### decisoes.csv

```
id,data,situacao,veredito,valor,premissa,revisar_em,resultado
```

`veredito` é uma de: `comprar`, `adiar`, `parcelar`, `nao_comprar`.
`premissa` guarda o número que sustentou a decisão, para depois saber se o erro foi de julgamento ou de dado.
`resultado` fica vazio até a revisão de 90 dias.

## Contrato de escrita

A skill lê tudo, mas só escreve por operações nomeadas:

- `lancar` — nova linha no ledger
- `estornar` — nova linha de estorno referenciando um id
- `reclassificar` — só muda `categoria` e `pilar`, e registra a mudança no commit
- `ajustar_teto` — muda estado.yaml
- `registrar_decisao` — nova linha em decisoes.csv
- `importar` — lote de lançamentos, idempotente por id

Escrita livre em arquivo de estado é como a base apodrece em três meses.

Toda escrita carrega id e timestamp. Toda escrita é anunciada na resposta ao usuário.

## Versionamento

Git no diretório inteiro. Cada operação de escrita vira um commit com mensagem do que mudou e por quê.

Isso responde "por que meu teto mudou em maio" sem depender da memória de ninguém, e permite rollback.

## Escala

Começar com diretório local, git, CSV e YAML.

Migrar o ledger para SQLite só quando passar de ~20 mil linhas ou quando consultas cruzadas ficarem lentas.

Banco remoto só quando houver mais de um dispositivo escrevendo ao mesmo tempo, e não antes.

Excel, se o usuário gostar, entra como camada de visualização e entrada manual. Nunca como banco: planilha mistura dado, fórmula e formatação no mesmo lugar, o que a torna péssima fonte de verdade.

### pendencias.csv

```
id,aberta_em,descricao,valor_mensal,cartao_ou_conta,status,fechada_em,conclusao
```

`status` é `aberta` ou `fechada`. Revisar no fechamento mensal. Pequenas sangrias recorrentes só somem quando alguém as anota.

## Tabela de regras de classificação

Além dos quatro arquivos, manter `regras.yaml` com a classificação por item: pilar, previsibilidade (fixo/variável), necessidade (essencial/não essencial), valor base e, quando o preço oscila por câmbio, a banda.

É o que permite classificar automaticamente o que vem do importador. Uma planilha de orçamento antiga costuma ser a melhor fonte inicial dessa tabela: os valores estão vencidos, mas a classificação por item vale.
