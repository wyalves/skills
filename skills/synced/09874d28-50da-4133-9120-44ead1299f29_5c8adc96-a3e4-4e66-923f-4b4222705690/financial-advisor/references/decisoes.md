# Decisões e fórmulas

Ler quando: o usuário pedir veredito de compra, comparar formas de pagamento, avaliar dívida, ou pedir simulação de cenário.

## Veredito de compra

Entrada: valor, pilar, se é recorrente ou único.

```
saldo_pilar = teto_pilar_mes - realizado_pilar_mes
```

- `valor <= saldo_pilar` e não compromete o aporte de crescimento → **comprar**
- `valor > saldo_pilar` mas cabe no mês seguinte → **adiar**, dizendo a data
- `valor` grande, sem juros, e o caixa projetado de 90 dias aguenta as parcelas → **parcelar**
- compromete reserva, ou empurra o caixa projetado para negativo, ou é recorrente sem espaço permanente → **não comprar**

Se for recorrente, avaliar contra o teto de todos os meses, não o deste. Uma assinatura de R$ 60 é uma decisão de R$ 720 por ano.

### Custo de oportunidade em tempo

```
meses_de_atraso = valor / aporte_mensal_de_crescimento
```

Sempre traduzir assim. "R$ 3.000" não gera ação. "Atrasa sua reserva em 2,3 meses" gera.

## Valor presente para comparar pagamento

Parcelado sem juros em `n` vezes contra à vista com desconto `d`:

```
VP_parcelado = Σ (valor/n) / (1 + i)^k   , k = 1..n
VP_avista    = valor * (1 - d)
```

`i` é o rendimento mensal líquido que o dinheiro teria parado na reserva. Se o usuário não tem reserva rendendo, `i` é o custo da dívida mais cara dele, porque o dinheiro à vista poderia quitá-la.

Escolher o menor VP. Se a diferença for menor que 2%, tratar como empate e decidir por simplicidade de fluxo.

## Ordenação de dívida

Ordenar por taxa efetiva mensal decrescente. Sempre. Quitar primeiro a mais cara é matematicamente superior e a diferença não é trivial em taxas brasileiras.

Não romantizar bola de neve. Se o usuário pedir por motivo psicológico, aceitar, mas dizer em números quanto custa a escolha.

Calcular taxa efetiva real incluindo tarifa, seguro embutido e IOF, não a taxa anunciada.

Rotativo de cartão e cheque especial são exceção a qualquer ordem: quitar primeiro, sempre.

## Meses de sobrevivência

```
custo_de_vida_mensal = media(12 meses de gastos essenciais)
meses_de_sobrevivencia = ativos_liquidos / custo_de_vida_mensal
```

Usar só ativo com liquidez em até 30 dias. Imóvel, carro e investimento com carência não contam.

Faixas: abaixo de 3 é frágil, 3 a 6 é aceitável, acima de 6 permite risco maior de renda.

## Choque de cenário

Rodar no mínimo estes três, trimestralmente ou quando a renda mudar:

1. **Queda de renda de 30% por 6 meses** — quantos meses até o caixa zerar, e qual o corte mínimo necessário
2. **Despesa inesperada de 1x o custo de vida mensal** — consome quanto da reserva
3. **Perda do maior cliente ou fonte de renda** — se a renda é concentrada, este é o cenário realista, não o pessimista

Sempre responder em meses e em reais, nunca em percentual isolado.

## Concentração de risco

Sinalizar quando:

- Uma fonte responde por mais de 50% da renda
- Todo o dinheiro está em uma instituição
- A capacidade de gerar renda depende de um único equipamento ou veículo sem reserva de reposição

## Detecção de drift

Comparar a média móvel de 3 meses de cada categoria contra a média dos 12 meses anteriores.

Desvio acima de 15% sem evento explicativo é drift. Nomear, apontar a causa provável, e propor um teto novo ou um corte, não apenas relatar.
