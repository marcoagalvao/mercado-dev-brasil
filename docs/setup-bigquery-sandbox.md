# Setup: BigQuery Sandbox (sem cartão)

Passo a passo para rodar as consultas deste projeto com a sua própria conta Google.
Nada aqui pede cartão de crédito. Ninguém além de você digita senha.

## 1. Ativar o Sandbox e criar um projeto

1. Abra https://console.cloud.google.com/bigquery e entre com a sua conta Google.
2. Aceite os termos do Google Cloud, se for o primeiro acesso.
3. No topo, clique no seletor de projetos e depois em **Novo projeto**.
   Nome sugerido: `mercado-dev-brasil`. Anote o **ID do projeto** (ex.: `mercado-dev-brasil-123456`).
4. Volte para o BigQuery com o projeto novo selecionado. Deve aparecer o aviso
   **"Sandbox"** no topo. Se pedir para ativar faturamento, **não ative**: o Sandbox
   funciona sem isso (1 TB de consulta e 10 GB de armazenamento por mês; tabelas
   criadas expiram em 60 dias).

## 2. Teste rápido no console

No editor do BigQuery, cole e clique em **Executar**:

```sql
SELECT COUNT(*) FROM `basedosdados.br_me_caged.microdados_movimentacao` WHERE ano = 2024
```

Antes de executar, o canto direito do editor mostra quantos bytes a consulta vai ler
(é o "dry run" do console). Se rodar, o acesso à Base dos Dados está ok.

## 3. Rodar as consultas pelo script (opcional, mas é o que gera os CSVs)

No PowerShell, na pasta do projeto:

```powershell
.\.venv\Scripts\Activate.ps1
```

```powershell
$env:GCP_PROJECT = "SEU-ID-DO-PROJETO"
```

```powershell
python scripts/run_query.py sql/01_profile_table.sql --dry-run
```

Na primeira vez abre o navegador para você entrar com a conta Google e autorizar o
acesso ao BigQuery. O token fica salvo em `~/.pydata_google_auth` (fora do repositório).

## Boas práticas de custo usadas no projeto

- Selecionar só as colunas necessárias (o BigQuery cobra por coluna lida, não por linha).
- Filtrar por `ano` (coluna de partição) e por `cbo_2002`.
- Dry run antes de qualquer consulta nova (`--dry-run`).
- Teto de bytes por consulta (`maximum_bytes_billed`, 20 GB por padrão no script).
