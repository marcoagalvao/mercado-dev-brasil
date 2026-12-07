# Painel no Looker Studio — passo a passo

O painel usa os dois CSVs de `data/`. Assim ele não depende das tabelas do Sandbox, que expiram em 60 dias.

## 1. Fontes de dados

1. Abra https://lookerstudio.google.com e clique em **Criar > Fonte de dados**.
2. Escolha o conector **Upload de arquivo** e envie `data/dev_mov_mensal_uf.csv`.
   Dê o nome `dev_mov_mensal_uf`.
3. Repita com `data/dev_salario_anual.csv` (nome `dev_salario_anual`).
4. Em cada fonte, confira os tipos dos campos:
   - `ano`: Número. Para virar data, crie o campo `data = DATE(ano, mes, 1)` na fonte mensal.
   - `sigla_uf`: Geo > Subdivisão de país (1º nível). Se o mapa não reconhecer, crie
     `uf_geo = CONCAT("BR-", sigla_uf)`.
   - `cbo_2002` e `grupo`: Texto. **Não deixe como número.**
   - Valores em R$: Moeda (BRL).

Campos calculados na fonte mensal:

```
nivel_cbo = CASE WHEN cbo_2002 IN ("212405","212205","212425","212430") THEN "Superior" ELSE "Técnico" END
grupo_core = CASE WHEN cbo_2002 IN ("212405","317110") THEN "core" ELSE "outros" END
```

## 2. Páginas e gráficos

Tema escuro ou claro, uma cor por região, e a mesma cor em todas as páginas.

**Página 1 — Visão geral (Brasil)**
- Controles: período (`ano`), `grupo_core` (padrão: core) e `nivel_cbo`.
- Cartões: admissões, desligamentos e saldo do período.
- Linha: admissões e desligamentos por mês (`data`).
- Barras: saldo por ano.

**Página 2 — Onde se contrata**
- Mapa geográfico preenchido por `sigla_uf`, com métrica `admissoes`.
- Tabela por UF: admissões, saldo e % do total (use "Cálculo de comparação > Porcentagem do total").
- Barras por `regiao`.

**Página 3 — Quanto se paga** (fonte `dev_salario_anual`)
- Filtro fixo `nivel` = "Regiao" ou "UF"; controle de `grupo` (padrão "core").
- Linhas: `salario_mediano` por `ano`, uma linha por `local` (Sudeste, Nordeste, SP, PB).
- Tabela com `salario_p25`, `salario_mediano`, `salario_p75` e `admissoes_salario_valido`.
  Mostre sempre o n, porque a PB tem poucas admissões por ano.
- Barras: 212405 vs 317110 por ano (filtro `nivel` = "Brasil").

**Página 4 — Nordeste vs Sudeste, PB vs SP**
- Dois cartões de salário mediano em 2025 (PB e SP), com a razão PB/SP.
- Linha da razão NE/SE por ano. Crie a tabela pivô com `local` nas colunas.

## 3. Avisos no rodapé de cada página

> Fonte: Novo CAGED (MTE) via Base dos Dados, jan/2020 a abr/2026. Só empregos formais (CLT).
> A UF é a do estabelecimento empregador. Salários nominais de admissão, sem contratos intermitentes,
> parciais ou de aprendiz. 2026 = jan-abr.

## 4. Publicar (só quando você quiser)

**Compartilhar > Gerenciar acesso > Qualquer pessoa com o link pode ver.** Depois copie o link para o README.
