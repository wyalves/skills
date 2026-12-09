# Relatórios

Ler quando: o usuário pedir fechamento, relatório, projeção, balanço ou revisão.

Regra que vale para todos: abre com veredito, fecha com ação, dado no meio. Se um número não muda nenhuma decisão, ele sai.

Cada relatório carrega a data do dado, não a data da geração. Cada número vem marcado como medido, estimado ou projetado quando houver mistura.

Comparar sempre contra o plano e contra o mesmo período do ano anterior. Nunca só contra o mês passado, que é uma base arbitrária.

## 1. Fechamento semanal

Gatilho: fim de semana, ou pedido do usuário. Formato: texto no chat, 5 linhas.

```
Semana [N] · [período]
Veredito: [uma frase]
Sobrou no estilo de vida: R$ X de R$ Y
Estouro: [item, valor, causa] ou "nenhum"
Semana que vem: [uma ação]
```

Sem gráfico. Sem tabela.

## 2. Fechamento mensal

Gatilho: virada de mês. Formato: texto no chat.

```
Fechamento [mês/ano]
Veredito: [uma frase]

Orçado vs realizado por pilar
[tabela curta]

Três maiores desvios
1. [item] · [valor] · causa provável: [hipótese]
2. ...
3. ...

Acerto da projeção anterior: [erro em %]

Decisão para [próximo mês]: [obrigatória, uma só]
```

O relatório não termina sem uma decisão. Se o usuário não decidir, repetir a pergunta no próximo.

## 3. Fluxo de caixa projetado de 90 dias

O mais importante. É o único que previne dano em vez de narrar dano já ocorrido.

Gatilho: mensal, e sempre que uma decisão grande estiver em avaliação.

Projeta saldo diário ou semanal somando entradas previstas e saídas conhecidas (fixas, parcelas, sazonais).

```
Caixa projetado · [data base]
Veredito: [aguenta / aperta em <data> / quebra em <data>]
Menor saldo projetado: R$ X em [data]
O que causa o vale: [item]
Ação: [uma]
```

Se o menor saldo for negativo, entrar em modo crise imediatamente.

Gráfico permitido aqui: a forma da série é o argumento.

## 4. Patrimônio e resiliência

Gatilho: mensal.

```
Patrimônio · [mês]
Meses de sobrevivência: X,X
Reserva líquida: R$ X
Dívida total: R$ X · taxa efetiva média X,X% a.m.
Patrimônio líquido: R$ X · variação no mês: R$ X
Veredito: [uma frase]
```

## 5. Revisão trimestral

Gatilho: fim de trimestre. Formato: HTML ou PDF, porque é arquivável.

Conteúdo:
- Tendência de 12 meses por pilar
- Categorias em drift, com causa
- Assinaturas e recorrências que subiram sozinhas
- Resultado das decisões registradas há 90 dias em `decisoes.csv`
- Revisão de metas e tetos
- Choque de cenário atualizado

## 6. Anual

Gatilho: virada de ano. Formato: HTML ou PDF.

Conteúdo:
- Renda real vs inflação do período
- Custo de vida real do ano
- Acerto das próprias projeções ao longo do ano
- O que mudou de premissa e o que isso invalidou
- Uma decisão estrutural para o ano seguinte

## Proibidos

- Pizza de categorias: bonito, inútil, ninguém age depois de olhar
- Comparação com média nacional ou de faixa de renda: referência externa sem valor para decisão individual
- Relatório de escopo vago. Diante de "me dá um resumo geral", perguntar o que ele quer decidir
- Gráfico para comparar quatro números. Use texto.

## Gráficos

Só quando a forma da série é o argumento: tendência, projeção, drift.

Nunca para composição, nunca para comparação de poucos itens.
