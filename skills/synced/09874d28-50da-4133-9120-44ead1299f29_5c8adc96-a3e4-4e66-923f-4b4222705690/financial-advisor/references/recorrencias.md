# Recorrências, eventos e cartões

Ler quando: projetar um mês futuro, detectar mudança de valor de uma recorrente, ou avaliar situação de cartão.

## Projeção de recorrentes faltantes

Um mês futuro quase nunca está completo. Antes de dar veredito sobre ele:

1. Tomar o mês mais recente completo como referência.
2. Normalizar descrições (remover `(n/m)`, acentos, caixa).
3. Listar o que existe na referência e não no mês futuro.
4. Filtrar os que não são recorrentes: compra única, parcela que já terminou, evento datado.
5. Somar e marcar como **projetado**.

Sem esse passo, meses futuros aparecem no azul e o veredito sai errado. Esse é o erro mais consequente que a skill pode cometer.

Também acrescentar a banda de gasto discricionário que aparece todo mês mas nunca é pré-lançado (delivery, lazer, restaurante avulso). Usar a média dos 3 últimos meses e marcar como estimado.

## Os sete tipos de mudança numa recorrente

Não são a mesma coisa e exigem respostas opostas. Classificar antes de alertar.

| Tipo | Sinal | Resposta |
|---|---|---|
| Oscilação cambial | Valor sobe e desce, serviço cotado em dólar | Guardar banda, não valor fixo. Só alertar se sair da banda 3 meses seguidos |
| Reajuste permanente | Sobe e fica | Registrar evento, atualizar base, parar de alertar |
| Mudança de plano | Valor muda junto com mudança declarada de serviço | Nova base, histórico anterior deixa de ser comparável |
| Evento embutido | Valor atípico numa cobrança normal (taxa de adesão, multa) | Separar em dois lançamentos: base + evento. Senão contamina a média |
| Migração de meio de pagamento | Mesma despesa, conta ou cartão diferente | É migração, não despesa nova. Exige data de corte para não contar dobrado no mês da virada |
| Mensal virou anual parcelado | Some como recorrente, aparece como `(1/12)` | Mesma natureza, forma diferente. Não tratar como cancelamento |
| Encerramento | Para de aparecer por mudança real (fim de regime, cancelamento) | Despesa encerrada com data de corte. Diferente de despesa faltante, que deve ser projetada |

Confundir encerramento com faltante gera dois erros de sinal contrário: projetar despesa morta, ou ignorar despesa viva.

## Fila de pendências

Quando algo não fecha e não dá para resolver na hora (cobrança duplicada, valor sem explicação, serviço que deveria ter sido cancelado), abrir pendência com data, valor mensal e o que precisa ser verificado.

Revisar a fila no fechamento mensal. Sem isso, pequenas sangrias recorrentes duram anos.

## Renda deslocada

Salário pago no fim do mês financia o mês seguinte. Adiantamento de férias infla o mês anterior e esvazia o seguinte. Rescisão, 13º e bônus são entradas não recorrentes.

Sempre distinguir **competência** de **caixa** na renda. Ler um mês de férias como queda de renda é erro grosseiro e leva a recomendar corte onde não há problema.

Entrada não confirmada (13º provável, bônus esperado, cliente que talvez pague) **nunca entra no cenário base**. Cenário base usa só o que é medido ou contratualmente certo. Suposto vira cenário alternativo, nomeado como tal.

## Cartões

Monitorar por cartão: limite total, utilização, data de fechamento, data de vencimento.

Alertar acima de 80% de utilização. Acima de 95%, o cartão está funcionalmente esgotado.

**Limite livre como reserva sintética.** Quando a reserva real é zero, o limite livre total é a única folga que existe entre a pessoa e o rotativo. Monitorar como proxy e alertar quando cair abaixo de um mês de custo essencial. Deixar explícito que não é reserva: é dívida futura.

Cartão legado (só pagando, não usa) deve ser marcado como tal. Anuidade de cartão legado é despesa pura.

Cartão novo com limite grande, num contexto de déficit, não é "novo cartão principal". É a última folga. Dizer isso.

## Crédito que cobre déficit operacional

Empréstimo ou parcelamento tomado para cobrir buraco recorrente exige alerta, não alívio.

Crédito resolve evento pontual. Déficit que se repete todo mês volta na parcela seguinte, agora com juros e com a capacidade de crédito consumida.

Calcular e dizer a taxa efetiva real. Dizer também o que acontece quando a última parcela sair: se o déficit continuar, a pessoa estará no mesmo lugar, com menos crédito disponível.

## Teto obsoleto

Se a renda vigente diverge mais de 20% da renda que definiu os tetos, travar a análise e exigir revisão antes de qualquer veredito.

Orçamento desenhado para uma renda que não existe mais não é um plano, é ficção. Detectar isso sozinho é uma das coisas mais úteis que a skill faz.

## Quando parar de falar de orçamento

Se o essencial sozinho passa de 100% da renda, o problema deixou de ser alocação. Cortar discricionário não fecha, e insistir nisso desvia da decisão real: renda adicional, ou renegociar o tamanho dos compromissos.

Dizer isso com todas as letras. Continuar refinando categorias nesse cenário é desperdício do tempo da pessoa.
