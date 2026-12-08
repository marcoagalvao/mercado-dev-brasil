# Rascunho do post de LinkedIn

> Rascunho. Não foi publicado. Achado escolhido: diferença salarial PB x SP (o mais forte e o mais pessoal).

---

Um dev contratado com carteira em São Paulo começou ganhando, na mediana, R$ 7.500 em 2025.
Na Paraíba, R$ 3.562. Menos da metade.

Sou dev em João Pessoa e quis olhar isso nos dados oficiais, não em pesquisa de opinião.
Peguei os microdados do Novo CAGED (Ministério do Trabalho) no BigQuery, de 2020 a abril de 2026,
e filtrei os códigos de ocupação de desenvolvimento de sistemas.

O que apareceu:
📍 SP concentrou 51% das contratações de devs com carteira entre 2020 e 2025. A Paraíba, 0,5%.
📉 A distância entre Nordeste e Sudeste aumentou: o salário de admissão do Nordeste era 61% do Sudeste em 2020 e foi 52% em 2025.
🎓 Quem entra como analista de desenvolvimento (nível superior) ganha 1,85x quem entra como técnico. Em 2020 eram 1,59x.
🧊 O mercado esfriou: de janeiro a abril de 2026 o saldo de vagas de dev foi +487, o menor para esse período desde 2020.

Um cuidado importante: o CAGED registra o estado da empresa, não o do trabalhador, e não inclui PJ.
O dev da PB que trabalha remoto para uma empresa de SP aparece como SP.
Ou seja, o número mostra quanto as empresas daqui pagam, e é por isso que tanta gente do Nordeste busca vaga remota.

Fiz o estudo no formato do certificado Google Data Analytics, com SQL no BigQuery e painel no Looker Studio.
Código, consultas e decisões de limpeza estão no repositório: https://github.com/marcoagalvao/mercado-dev-brasil
Painel: https://datastudio.google.com/reporting/ae381d09-905f-4c60-a5a4-c2bb4f675045

#dados #sql #bigquery #mercadodetrabalho #desenvolvimento #nordeste
