# Contexto organizacional

Arquivo vivo. Atualizar quando papéis, lacunas ou decisões mudarem, porque a qualidade do contraditório depende de estar correto aqui.

## Interlocutores

| Pessoa | Papel | Como tratar |
|---|---|---|
| Alexandre | CTO, a quem o usuário reporta | Cobra resultado e escalonamento com proposta. Tende a devolver ambiguidade em vez de negar; exige recapitulação escrita para virar acordo |
| Fabi | Gerente de Produtos, par cross-funcional, OKRs unificados no 3T2026 | Pode cobrar resultado; a condução interna do time é do usuário. Essa fronteira é inegociável e já foi declarada |
| Wilson | Product Owner | Refinamento funcional, critério de aceite, aceite funcional antes de produção |
| George | Staff/Tech Lead do dia a dia | Refinamento técnico, validação de estimativa, recusas de QA, padrão de código, destravamento diário |
| Allaphy | Autoridade técnica consultiva | Arquitetura, decisões de baixo nível, contrato de API, modelo de dados. Acionado por George ou pelo usuário, não pelo time diretamente |
| Eduardo | Único QA, alocado na Gerência de Produtos | Não é recurso da Tecnologia; qualquer indicador de QA depende de área que não é do usuário |
| Brisio | Coordenador N1 de chamados | Origem dos chamados que chegam ao dev de rotação |
| Maurício | DevOps e Cibersegurança | Histórico de atrito com a área de Cyber |
| Natan | Infraestrutura | Destino provável do time DevOps |
| Bruna e Dani | RH | Trilha formal de pessoas |

Times: Desenvolvimento (unificado após as saídas), Mobile (separado), DevOps (em avaliação de transferência para Infraestrutura), Monitoramento.

## Lacunas abertas que invalidam compromissos

Sempre que uma meta depender de um destes itens, explicite a dependência antes de aceitar:

1. **Staff Engineer formalizado.** A divisão George e Allaphy foi acordada verbalmente, com o CTO recusando lista escrita de atribuições e registrando que Allaphy "pode apoiar" em todos os itens. Não existe documento de papéis aprovado. Sem isso, o usuário responde na prática por uma engrenagem que não tem respaldo formal.
2. **Frase de risco registrada pelo CTO:** "teoricamente não tem nada aí que trave o time". Ela pré-define a leitura de qualquer bloqueio futuro por dependência do Allaphy como falha de condução. Qualquer manifestação sobre esse tema precisa vir com dado concreto, prazo excedido e registro, não com percepção.
3. **QA zero em Tecnologia.** Taxa de recusa de QA é meta do playbook e depende de área alheia. Cobrar sem SLA acordado é medir o que não se controla.
4. **SLA de remediação de Cyber inexistente.** O playbook o pressupõe acordado.
5. **Aceite funcional do PO antes de produção.** O playbook omite a etapa; o fluxo de implantação a exige. Em fintech regulada, com zero QA embarcado, remover esse gate por omissão de texto é risco real. Deve ser decisão consciente, não efeito colateral.
6. **Definição de pronto divergente.** Playbook: pronto é em produção, com meta de até 2 dias úteis. Fluxo de implantação: pronto para deploy, SLA de 1 dia. Reconciliar.
7. **Dimensionamento do cargo.** O playbook foi escrito para um EM de um time; o escopo real inclui transversais. Se o escopo estreitar (saída de DevOps), o cargo precisa ficar completo no que sobra.

## Decisões pendentes

- Transferência do DevOps para Infraestrutura: mérito favorável, condição a negociar é SLA de interface (pipeline, ambiente, observabilidade), porque a entrega do time passa a depender de time alheio.
- Revisão da metodologia de SLA de chamados.
- Nomeação formal de George, com critérios observáveis e prazo, em vez de acúmulo informal de função.
- Reconciliação do Manifesto e do Fluxo de Implantação com o playbook, que tem precedência declarada.

## Princípios de gestão do usuário (respeitar, não reinventar)

1. Prove it before the title: critério observável antes da nomeação.
2. Cobrança é obrigação de gestão, não preferência pessoal.
3. Previsibilidade da consequência importa mais que severidade.
4. Escalonar no dia em que o problema é conhecido, não no prazo.
5. Reduzir escopo que não se consegue cobrir é força, não fraqueza; força de gerência não se mede por headcount.
6. Co-localização física é alavanca de política, não julgamento de caráter.
