# Stage DB — Sistema Web de Gerenciamento de Eventos

Sistema Web desenvolvido em **Node.js (Express + `pg`) + PostgreSQL 17 (Supabase) + HTML5/CSS3/JS** para o Trabalho Prático de Banco de Dados I e Laboratório de Banco de Dados I — Engenharia de Computação (CEFET-MG).

**Grupo 10:** Caio César Nascimento Silva, Gabriel Massensine do Nascimento e Vitor de Oliveira Silva.

## Estrutura do Repositório

- `sql/01_ddl_tabelas.sql` — DDL completo das 15 tabelas do Modelo Relacional (3FN)
- `sql/02_triggers.sql` — 7 gatilhos PL/pgSQL implementando as regras de negócio
- `sql/03_povoamento.sql` — Povoamento inicial ($\ge 5$ registros em cada tabela, 152 no total)
- `sql/04_teste_triggers.sql` — Bateria de testes de violação dos 7 gatilhos
- `sql/05_relatorios.sql` — Os 5 relatórios SQL obrigatórios (Etapa 5b)
- `server.js` — Backend Express com API REST (CRUD nas 15 tabelas + 5 relatórios SQL)
- `api/index.js` + `vercel.json` — Entrypoint pronto para deploy gratuito na Vercel
- `render.yaml` — Blueprint pronto para deploy gratuito no Render
- `public/` — Interface Web limpa (`index.html`, `styles.css`, `app.js`)
- `docs/TP_StageDB_Final.tex` — Documento fonte LaTeX do Trabalho Prático

## Como executar localmente

Pré-requisito: **Node.js 18+** (não é necessário instalar PostgreSQL localmente, pois o banco está hospedado no Supabase).

1. Clone o repositório e instale as dependências:
   ```bash
   git clone https://github.com/caiocesar06/stage-db.git
   cd stage-db
   npm install
   ```
2. Copie `.env.example` para `.env` e preencha `DATABASE_URL` com a URI do Session/Transaction Pooler do projeto no Supabase:
   ```bash
   cp .env.example .env
   ```
3. Inicie o servidor:
   ```bash
   npm start
   ```
4. Abra `http://localhost:3000` no navegador.

## Deploy em nuvem (Vercel ou Render)

- **Vercel:** importe este repositório em [vercel.com/new](https://vercel.com/new), adicione a variável de ambiente `DATABASE_URL` nas configurações do projeto e clique em **Deploy**.
- **Render:** importe este repositório como Web Service (`npm install` / `npm start`) e adicione a variável de ambiente `DATABASE_URL`.
