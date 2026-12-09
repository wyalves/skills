# Entregáveis

Templates do playbook, com as adaptações que a prática já exigiu. Preencher só o que tem dado; campo sem dado vira pendência declarada, não estimativa inventada.

## Report semanal ao CTO

```
REPORT SEMANAL - ENGENHARIA
Sprint: [número] | Semana: [data]

ENTREGA
- Comprometido: [X] pts | Realizado: [Y] pts | Projeção: [Z] pts
- Status: [no ritmo / em risco / crítico]
- Entregas nomeadas: [nome da entrega, não só o número]

RISCOS E IMPEDIMENTOS
- [Risco - causa - ação tomada - dono - status]

QUALIDADE
- Recusas QA: [N] | Principais tipos: [...]
- Ação: [...]

PESSOAS
- [Só se houver: desmotivação, conflito, ausência, sobrecarga]

PRÓXIMA SEMANA
- [Foco principal]

DECISÃO NECESSÁRIA DO CTO
- [Item, opções, recomendação. Omitir a seção se não houver]
```

A última seção não está no playbook e deve existir: é o que transforma report em instrumento de decisão em vez de prestação de contas.

## Justificativa de sprint (obrigatória abaixo de 80%)

```
JUSTIFICATIVA - SPRINT [número]
Completion: [X]% tarefas | [Y]% pontos
Denominador: [comprometido na planning, com alterações de escopo declaradas]

CAUSAS
1. [Causa] - [N] tasks - [N] pts perdidos
   Tipo: [impedimento externo / subestimação / interrupção / bug / indefinição / competência]
   Recorrente: [sim desde a sprint N / não]
   Ação corretiva: [específica, dono, prazo]

AÇÕES PARA A PRÓXIMA SPRINT
- [Ação - dono - prazo]
```

Cirúrgico. Causa, impacto, ação. Nunca "foi uma sprint difícil", nunca culpar outra área sem evidência.

## Relatório de sprint (planejado x real)

```
RELATÓRIO - SPRINT [número]

RESUMO
- Tarefas: [previsto] / [realizado] / [%]
- Pontos: [previsto] / [realizado] / [%]
- Não planejadas que entraram: [N] ([%])

POR TASK
| Task | Estimado | Real | Desvio | Motivo |

RECUSAS QA
| Task | Motivo | Categoria | Ação |

AÇÕES DE MELHORIA
- [Ação - dono - sprint alvo]
```

## Roteiro de 1:1

```
1:1 - [dev] - [data]

PREPARAÇÃO
- Entregas na sprint: [N] | Recusas QA: [N e motivos] | Desvio médio de estimativa: [%]
- Pendência da 1:1 anterior: [...]

CONDUÇÃO
1. Como você está? (ouvir sem interromper)
2. O que está te travando? (destravar na hora se possível)
3. Feedback específico com exemplo concreto
4. O que posso fazer por você até a próxima?

REGISTRO
- Ponto principal: [...]
- Compromisso do gestor: [...]
- Compromisso do dev: [...]
- Próxima: [data]
```

Feedback genérico não serve. "Na task X você entregou sem testar o fluxo de erro, gerou recusa" serve.

## Escalonamento ao CTO

Nunca problema solto. Estrutura em quatro blocos, curta:

```
1. Fato: o que aconteceu, com dado e data
2. Causa: diagnóstico, com indicação se é recorrente
3. Impacto: no compromisso da sprint, no prazo, no cliente ou no risco
4. Proposta: opção recomendada, alternativa, e a decisão que cabe a ele
```

Escalar no dia em que o problema é conhecido. Esperar o prazo é o erro que já custou caro.

## Recapitulação de acordo (usar após toda conversa relevante)

```
Recapitulando o que ficou definido:
1. [Ponto acordado]
2. [Ponto acordado]
3. Se [condição objetiva] ocorrer, eu [ação], com registro.
Fechado assim?
```

Curta, sem tom de cobrança. O objetivo é transformar concordância verbal ambígua em algo verificável depois. Especialmente necessária quando a resposta recebida foi do tipo "pode apoiar também" ou "isso parte de você".

## Conversa de accountability com o time

Sequência proporcional, sem pular etapas: feedback visível, 1:1 registrada por escrito, perda de autonomia de estimativa, PDI formal, desligamento. A conversa trata do padrão e do compromisso assumido, não do caráter das pessoas. Erro de estimativa é aprendizado; descumprimento recorrente de compromisso é disciplinável.
