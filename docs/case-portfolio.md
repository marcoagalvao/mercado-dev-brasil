# Rascunho do case para o portfólio (PT e EN)

> Rascunho para LinkedIn/portfólio. Ainda não foi publicado.

---

## PT — Quanto ganha um dev contratado no Brasil, e onde?

**Contexto.** Sou desenvolvedor full stack em João Pessoa e queria responder com dados uma pergunta que
todo dev do Nordeste faz: quanto o mercado local paga em comparação com São Paulo? Fiz um estudo de caso
no formato do certificado Google Data Analytics, com os microdados oficiais do Novo CAGED.

**Dados e ferramentas.**
- Novo CAGED (MTE) via Base dos Dados no BigQuery: 297 milhões de registros, de jan/2020 a abr/2026.
- SQL no BigQuery Sandbox, com teto de bytes por consulta.
- Python para rodar as consultas e gerar as tabelas.
- Looker Studio para o painel.
- Ocupações: CBO 2124-05 (analista de desenvolvimento de sistemas) e 3171-10 (desenvolvedor de sistemas, técnico).

**O que eu fiz.**
- Confirmei os códigos de CBO na tabela oficial e perfilei a base antes de limpar.
- Defini regras de limpeza documentadas: só admissões, sem contratos intermitentes, parciais ou de aprendiz,
  e salário entre 0,5 e 40 salários mínimos. Ficaram 98,4% das admissões.
- Calculei medianas exatas a partir dos microdados, nunca média de medianas.
- Gerei um extrato pequeno em CSV para o painel não depender do Sandbox.

**Achados.**
- SP concentrou **51,4%** das contratações de devs com carteira entre 2020 e 2025. O Nordeste ficou com 6,8% e a Paraíba com 0,48%.
- Em 2025, o salário mediano de admissão foi **R$ 7.500 em SP e R$ 3.562 na PB**.
  A razão Nordeste/Sudeste caiu de 0,61 (2020) para 0,52 (2025).
- A diferença entre nível superior e técnico subiu de 1,59x para **1,85x** (R$ 7.398 contra R$ 4.000 em 2025).
- Depois do pico de 2021 (+44,5 mil vagas líquidas), o saldo esfriou. Jan–abr/2026 teve saldo de só +487, o menor do período na série.

**Limitações que eu deixei explícitas.** O CAGED cobre só CLT, sem PJ, e registra a UF da empresa, não a do
trabalhador. Por isso o dev remoto da PB contratado por empresa de SP conta como SP. A amostra da PB é pequena (318 a 840 admissões por ano).

**Links.** Painel: https://datastudio.google.com/reporting/ae381d09-905f-4c60-a5a4-c2bb4f675045 · Código e SQL: https://github.com/marcoagalvao/mercado-dev-brasil

---

## EN — What does a developer hired in Brazil earn, and where?

**Context.** I'm a full stack developer based in João Pessoa, in Brazil's Northeast, and I wanted data on a question
every developer here asks: how does local pay compare with São Paulo? I built a case study in the Google Data
Analytics capstone format using official Novo CAGED microdata.

**Data and tools.**
- Novo CAGED (Ministry of Labour) via Base dos Dados on BigQuery: 297M records, Jan 2020 to Apr 2026.
- SQL in the BigQuery Sandbox, with a byte cap on every query.
- Python to run the queries and build the tables.
- Looker Studio for the dashboard.
- Occupations: CBO 2124-05 (systems development analyst) and 3171-10 (technical-level systems developer).

**What I did.**
- Confirmed the occupation codes in the official CBO table and profiled the data before cleaning it.
- Wrote down every cleaning rule: hires only, no intermittent, part-time or apprentice contracts, and salaries
  between 0.5x and 40x the minimum wage. This kept 98.4% of hires.
- Computed exact medians from row-level data, never a median of medians.
- Exported a small CSV so the dashboard does not depend on the Sandbox.

**Findings.**
- São Paulo accounted for **51.4%** of formal developer hires in 2020–2025. The Northeast accounted for 6.8% and Paraíba for 0.48%.
- In 2025 the median hiring salary was **R$ 7,500 in SP and R$ 3,562 in Paraíba**.
  The Northeast/Southeast ratio fell from 0.61 (2020) to 0.52 (2025).
- The pay premium of the higher-education code over the technical code grew from 1.59x to **1.85x**.
- After the 2021 peak (+44.5k net jobs), hiring cooled. January–April 2026 had a net balance of only +487, the lowest for that period in the series.

**Limitations I made explicit.** CAGED covers formal (CLT) jobs only, with no contractors, and records the employer's
state, not the worker's. A remote developer in Paraíba hired by a São Paulo company counts as SP.
The Paraíba sample is small (318 to 840 hires per year).

**Links.** Dashboard: https://datastudio.google.com/reporting/ae381d09-905f-4c60-a5a4-c2bb4f675045 · Code and SQL: https://github.com/marcoagalvao/mercado-dev-brasil
