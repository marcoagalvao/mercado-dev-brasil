# Painel no Looker Studio — passo a passo

## Status (2026-12-07)

### Versão atual: layout responsivo

Painel principal, privado, na conta do Marco:
"Mercado de trabalho dev no Brasil (Novo CAGED 2020-2026) - responsivo",
https://datastudio.google.com/reporting/ae381d09-905f-4c60-a5a4-c2bb4f675045
(só abre para quem tem acesso; nada foi compartilhado nem publicado).

Feito em layout **responsivo** (seções que se reorganizam na tela), com tema próprio, cartões brancos
com borda arredondada e títulos em negrito em todos os gráficos. Cada linha usa "Organização horizontal >
Expandir", então os gráficos ocupam a largura toda e nenhuma tabela fica cortada.

- **Salários** (fonte `dev_salario_anual`)
  - Cabeçalho com título e subtítulo explicando os cartões.
  - 4 cartões (salário mediano de admissão em 2025): SP R$ 7.500, PB R$ 3.562,
    nível superior R$ 7.398 e técnico R$ 4.000 (os dois últimos = Brasil).
  - Linha "Salário mediano de admissão por local (R$ nominais)".
  - Colunas "Superior x técnico no Brasil (R$)".
  - Tabela dinâmica com mapa de calor "Salário mediano de admissão por ano e local (R$)", sem centavos.
  - Notas "O que os dados mostram" e "Como ler".
  - Campos novos na fonte: `ocupacao` (rótulo do CBO) e salários em moeda BRL.
- **Contratações** (fonte `dev_mov_mensal_uf`, gráficos copiados do painel antigo, com os mesmos filtros)
  - Cabeçalho com título e subtítulo.
  - Mapa "Admissões por UF (jan/2020 a abr/2026)" e série "Admissões e desligamentos por mês".
  - Colunas "Saldo de vagas por ano (admissões − desligamentos)" e tabela
    "Admissões e saldo por UF" (colunas UF, Admissões, % das admissões, Saldo).
  - Notas "O que os dados mostram" e "Como ler", com os números do README.

Conferido no modo de leitura em tela de 1920 px: nenhuma tabela ou texto cortado, valores iguais aos do
README (cartões, tabela dinâmica, SP 354.469 / 51,25% / saldo 68.411).
**Não conferido:** visualização no celular. A janela do Chrome não redimensionou e a incorporação
(iframe) está desativada no relatório. Vale abrir o link no celular antes de divulgar.

**Acesso público (07/12/2026):** o Marco compartilhou o relatório como público. Num navegador sem login,
o relatório abriu com títulos e textos, mas todos os gráficos mostraram "Erro do sistema" e os cartões
ficaram vazios. No mesmo navegador, um relatório público da galeria do Data Studio carregou normal.
Falta conferir numa janela anônima ou no celular e, se o erro continuar, revisar o compartilhamento
e as fontes de dados (CSV enviado, credenciais do proprietário).

### Versão antiga (reserva)

O primeiro painel, em formato livre, continua salvo como reserva:
https://datastudio.google.com/reporting/4ba90608-4f82-4325-b019-a18124387e0e.
Apagar ou não é decisão do Marco.

O que foi montado nele (mais simples que o roteiro abaixo, em duas páginas):

- **Salários** (fonte `dev_salario_anual`)
  - Linha do salário mediano por ano para SP, Sudeste, Brasil, Nordeste e PB (filtro: grupo core).
  - Tabela dinâmica com mapa de calor: ano × local.
  - Colunas 212405 × 317110 por ano (filtro: local = Brasil).
  - Caixa de texto com os achados e as ressalvas.
- **Contratações** (fonte `dev_mov_mensal_uf`, filtro `core (212405 + 317110)` em cada gráfico, por regex `212405|317110`)
  - Mapa de admissões por UF (`uf_geo`, zoom no Brasil).
  - Série mensal de admissões e desligamentos (`data` em "Ano e mês").
  - Colunas de saldo por ano.
  - Tabela por UF: admissões, % das admissões (porcentagem do total) e saldo.
  - Caixa de texto com os achados e as ressalvas. Página com 1200 × 1150 px.

Diferenças em relação ao roteiro:

- O campo `data` usa `PARSE_DATE("%Y%m%d", CAST(ano * 10000 + mes * 100 + 1 AS TEXT))`.
  `DATE(ano, mes, 1)` dava "Tipo de argumento inválido".
- Mapa e tabela por UF somam jan/2020 a abr/2026. Por isso SP aparece com 51,25%,
  e não com os 51,4% de 2020–2025 do README.
- Os números conferidos com os CSVs foram:
  - SP 354.469 admissões e saldo de 68.411;
  - o saldo por ano;
  - as medianas de 2025.

Para publicar: **Compartilhar > Gerenciar acesso**. A decisão é do Marco.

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
