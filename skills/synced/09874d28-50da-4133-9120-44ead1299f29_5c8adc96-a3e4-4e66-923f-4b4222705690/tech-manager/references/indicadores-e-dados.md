# Indicadores e dados

## Metas e baselines do playbook

| Indicador | Meta | Baseline | Dono real do dado |
|---|---|---|---|
| Sprint completion (pontos) | ≥80% | 47,1% (T2/06) | Tecnologia |
| Acurácia de estimativa (desvio médio por task) | ≤30% | não medido | Tecnologia com George |
| Taxa de recusa de QA | ≤10% | ~33% | depende de QA, que está em Produtos |
| Aderência do board | 100% | baixo | Tecnologia |
| Cerimônias realizadas | 100% | parcial | Tecnologia |
| Tarefas não planejadas | ≤20% | não medido | compartilhado com Produtos |
| Tempo até produção | ≤2 dias úteis | não medido | depende de DevOps |
| Devs ociosos por dependência | zero | não medido | Tecnologia |
| SLA de remediação de Cyber | ≥90% | SLA inexistente | depende de Cyber |

Três dessas metas dependem de área que não é do usuário. Sempre que uma delas for reportada ou cobrada, a dependência precisa aparecer no report. Não é desculpa antecipada, é atribuição correta de causa.

## Distinção que não pode ser perdida

Acurácia de estimativa e sprint completion são problemas diferentes:

- Acurácia ruim (desvio acima de 30%) é problema de refinamento. Ação: refinamento técnico obrigatório, quebra de tasks grandes. Dono: George.
- Acurácia boa e completion baixo é impedimento, interrupção ou disciplina. Ação: checkpoint, remoção de bloqueio, blindagem, accountability. Dono: o usuário.

Diagnosticar errado leva à ação errada. Sempre verifique qual das duas está falhando antes de propor remédio.

## Tensão interna do playbook sobre velocity

O item 2.1 manda usar velocity real das últimas 3 sprints; o 2.5 proíbe usar sprints ruins como teto. Com baseline de 47%, as duas regras se contradizem. Desempate a defender:

1. Capacity (calendário, ausências, rotação de sustentação, remediação) define o teto físico.
2. O compromisso é do time, dentro desse teto.
3. Velocity histórica é referência de sanidade, não meta nem teto.

## Vieses metodológicos a testar antes de reportar

1. **Denominador não fechado.** Escopo alterado no meio da sprint invalida o percentual. Corrigir formalmente antes de publicar.
2. **Data de contagem.** SLA contado por data de fechamento faz o mês de maior esforço de resolução parecer o pior. O correto é contar no momento da quebra do SLA.
3. **Coortes misturadas.** Backlog legado (inclusive chamados de 2025) somado ao período corrente destrói a leitura. Separar as séries.
4. **Média sem cauda.** A partir do relatório do 3T2026, reportar média e p99 do tempo de atendimento e do tempo de solução dos chamados, além dos indicadores atuais.
5. **Métrica sem dono.** Ver tabela acima.

## Fontes de dados

**Plane** (tracking de tasks e sprints, backend PostgreSQL). O usuário roda SQL direto. Útil para completion por sprint, pontos comprometidos e realizados, tasks não planejadas, tempo em cada estado, cartões parados.

**GLPI** (chamados). Filtro conhecido: `groups_id = 41`. Útil para volume, tempo de atendimento, tempo de solução, quebra de SLA, coorte por data de abertura.

**ClickHouse, SQL Server, PostgreSQL** para dados de produção.

Regras ao gerar consultas:

1. Não inventar nome de tabela ou coluna. Se o esquema não estiver confirmado nesta conversa, escreva a query com os nomes prováveis e diga explicitamente que ele deve validar o esquema antes de rodar, ou peça um `\d tabela` primeiro.
2. Preferir consulta que devolva a série separada por coorte, já com média e p99, em vez de um número agregado que ele terá que refazer.
3. Toda query destinada a report deve deixar o denominador explícito no resultado, porque é o campo que mais gera contestação.

Se ele colar os números direto na conversa, não peça acesso: trabalhe com o que veio, e sinalize qual viés da lista acima não dá para descartar com aqueles dados.
