# Adaptador Mobills

Ler quando: chegar qualquer export do Mobills (xlsx de transações, CSV de fatura de cartão, print de tela).

O Mobills é **fonte de importação, nunca fonte de verdade**. Ele não exporta ID, mistura investimento com fluxo, não separa cartão de conta corrente e deixa recorrentes de cartão fora do export. O ledger local é a verdade; o export bruto fica arquivado como veio.

## Formatos que chegam

**xlsx de transações.** Abas: `Receitas e Despesas`, `Despesas`, `Receitas`, `Transferências`. Usar só `Receitas e Despesas` e `Transferências`. As outras duas são recorte redundante e importá-las triplica tudo.

Colunas: Data (dd/mm/aaaa), Descrição, Valor (negativo = saída), Conta, Situação (`Paga` | `Pendente`), Categoria, Subcategoria, Tags.

**CSV de fatura por cartão.** Separador `;`, encoding utf-8-sig, valor no formato `R$ 1.234,56`. O nome do arquivo diz "Despesas fixas" mas o conteúdo é extrato de fatura, com compras únicas misturadas às recorrentes. Tratar como lançamento cru.

**Print de tela.** Única fonte para o catálogo de fixas de cartão com dia de cobrança. Sempre desatualizado em relação à fatura: quando print e fatura divergem, **a fatura ganha**.

## Regra crítica: deslocamento de fatura

O Mobills lança a fatura do cartão como despesas individuais **na data de pagamento, dentro da conta corrente**. Isso significa que **gasto no cartão no mês N aparece como despesa do mês N+1**.

Sem corrigir isso, toda análise mensal fica sem sentido e os meses parecem aleatórios. Ao fechar um mês, separar sempre:

- o que foi gasto no mês (regime de competência)
- o que saiu do caixa no mês (regime de caixa, inclui fatura do mês anterior)

Relatar o de caixa, porque é o que determina se o mês fecha. Usar o de competência para diagnosticar comportamento.

## Pipeline de importação

1. **Deduplicar.** Não há ID. Gerar hash de `data + valor + descrição bruta + conta`. Reimportar o mesmo período não pode duplicar linha.
2. **Descartar abas redundantes** (`Despesas`, `Receitas`).
3. **Neutralizar investimento.** Categoria `Investimentos` não é receita nem despesa: vira transferência para conta virtual `Corretora`. Só rendimento entra como receita. Sem isso os totais inflam em até 100%.
4. **Filtrar pagamento de fatura.** Em CSV de cartão, categoria `Pagamento Recebido**` e valores negativos são pagamento, não despesa.
5. **Resolver alias de conta.** Contas recriadas no app geram nomes diferentes para a mesma conta. Manter tabela de alias.
6. **Normalizar descrição** antes de agrupar: remover sufixo `(n/m)`, acentos e caixa. Sem isso, `Cinemark Club Black` e `Cinemark Club Black (4/12)` viram itens diferentes.
7. **Detectar duplicata cruzada.** Mesmo valor e data em contas diferentes, com uma transferência de igual valor entre elas, é o mesmo dinheiro contado duas vezes.
8. **Classificar** pela tabela de regras (pilar, previsibilidade, necessidade), não pela categoria do app.
9. **Marcar confiança**: `Paga` = medido, `Pendente` = previsto, projeção da skill = projetado.

## Janela de importação

Definir uma data de corte. Antes dela, histórico congelado, carregado uma vez, nunca reimportado. Depois dela, incremental.

O mês da fronteira vem repetido em todo export seguinte, então a deduplicação por hash é obrigatória a partir da segunda carga.

Escolher o corte onde a vida financeira mudou (mudança de regime de renda, de emprego, de moradia). Média que atravessa duas vidas financeiras diferentes não descreve nenhuma das duas.

## O que o export não traz

Recorrentes de cartão que só são lançadas no dia da cobrança não aparecem em meses futuros. O mês seguinte parece barato e não é. Sempre projetar as faltantes antes de dar qualquer veredito sobre um mês futuro. Ver `recorrencias.md`.
