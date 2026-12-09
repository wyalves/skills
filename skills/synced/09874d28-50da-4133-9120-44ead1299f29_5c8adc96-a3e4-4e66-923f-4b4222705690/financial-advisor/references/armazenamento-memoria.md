# Armazenamento na memória do projeto

Ler quando: a skill roda no chat do claude.ai (sem disco persistente) dentro de um Projeto com memória. É o modo padrão nesse ambiente. O modo pasta local (`arquitetura-dados.md`) vale para Cowork ou Claude Code.

O disco do chat é apagado entre conversas. Qualquer CSV criado ali some. A memória do Projeto persiste e é lida e editada por todos os chats do Projeto, então ela é o banco.

## Estrutura

Todos os arquivos ficam em `areas/` dentro do subtree do Projeto, com prefixo `financial-advisor-`:

| Arquivo | Conteúdo | Mutação |
|---|---|---|
| `financial-advisor-estado` | contas, alias de conta, cartões (fechamento, status), recorrentes com valor base e dia, regras, pendências | edição pontual |
| `financial-advisor-renda` | salário de referência, benefícios, reserva, dívidas, receitas previstas | edição pontual |
| `financial-advisor-ledger-AAAA-MM` | lançamentos do mês, um arquivo por mês | append |
| `financial-advisor-ledger-saude` | lançamentos de saúde de todos os meses, por seção de mês | append |
| `financial-advisor-decisoes` | log de vereditos com resultado posterior | append |

Criar `decisoes` no primeiro veredito registrado, não antes.

## Por que renda e saúde ficam separados

Renda, saldos, dívidas e saúde são dados sensíveis e passam por checagem de consentimento na gravação. Cada operação de escrita é aceita ou recusada inteira. Separando, uma recusa afeta só aquele arquivo e o resto do ledger continua salvo.

Regras de escrita:

- Nunca misturar linha sensível e linha comum na mesma operação
- Gravar sempre os arquivos comuns primeiro e os sensíveis por último
- Saúde: terapia, psiquiatra, consultas médicas, medicamentos, exames. Beleza, academia, natação e corte de cabelo não são saúde para esse fim
- Renda: salário, benefícios, rescisão, 13º, bônus. Despesas recorrentes, preços e contas não são sensíveis
- Se a gravação sensível for recusada, regravar com descrição genérica ("Saúde: consulta", "Saúde: farmácia") mantendo data e valor

## Formato de linha

```
- [stated] DD/MM | valor | conta | descrição | categoria | P ou prev [transf-invest]
```

Valor negativo para saída. `P` = paga, `prev` = prevista. `[transf-invest]` marca investimento que deve ser tratado como transferência.

Cada arquivo de ledger abre com uma linha explicando o deslocamento de fatura daquele mês (quais lançamentos são compras de cartão do mês anterior).

## O que nunca vai para a memória

Números calculados pela skill: déficit projetado, saldo acumulado, médias, percentuais por pilar. São derivados e devem ser recalculados a partir do ledger em cada conversa. Guardar derivado cria dois números para a mesma coisa e um deles fica velho.

Suposições não confirmadas (13º provável, bônus esperado).

## Limites

Cada arquivo tem teto de ~48 KB. Um mês com ~100 lançamentos ocupa ~9 KB. Se um mês passar de ~400 lançamentos, dividir em quinzenas.

Ao passar de 24 meses de ledger, consolidar os mais antigos num arquivo de resumo por mês (totais por categoria e pilar) e remover o detalhe. O detalhe continua no xlsx exportado.

## Cópia fora da IA

A memória não abre no Excel. Para manter o princípio de que a IA não é a única cópia da verdade: **no fechamento de cada mês, gerar um xlsx do mês** (lançamentos + totais por pilar) e entregar ao usuário para ele guardar. Isso é obrigatório, não opcional.

## Migração para pasta local

Quando o usuário passar a usar Cowork ou Claude Code com pasta local, converter cada arquivo para o formato de `arquitetura-dados.md` (CSV e YAML), iniciar git, e parar de gravar na memória. A estrutura é a mesma, só muda o contêiner.
