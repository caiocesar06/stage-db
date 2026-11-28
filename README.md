# Stage DB — Sistema Web de Gerenciamento de Eventos

Sistema Web desenvolvido para o Trabalho Prático de **Banco de Dados I** e **Laboratório de Banco de Dados I** (Engenharia de Computação — CEFET-MG, 2º Semestre de 2026).

- **Sistema publicado (uso imediato, sem instalar nada):** https://stage-db.vercel.app/
- **Grupo 10:** Caio César Nascimento Silva, Gabriel Massensine do Nascimento e Vitor de Oliveira Silva
- **Professor:** Prof. Evandrino Gomes Barros

---

## Visão Geral Técnica

- **SGBD:** PostgreSQL 17 em nuvem (Supabase)
- **Backend:** Node.js + Express + driver `pg` (SQL puro parametrizado)
- **Frontend:** HTML5 + CSS3 + JavaScript (SPA leve, sem build obrigatório)
- **Modelagem:** 15 tabelas em 3FN/FNBC (categoria `U` para `ORGANIZADOR`, especialização total e disjunta `d` de `EVENTO` em 4 subclasses, catálogo reutilizável `CATALOGO_ATIVIDADE`, entidade fraca `ATIVIDADE`, agregação `PARTICIPA` e entidade fraca `CERTIFICADO`)
- **Regras de Negócio no Banco:** 7 gatilhos PL/pgSQL (`02_triggers.sql`) + restrições estruturais DDL (`PK`, `FK` composta, `UNIQUE`, `CHECK`)
- **Povoamento:** 152 registros iniciais ($\ge 5$ registros em cada uma das 15 tabelas)
- **Consultas Analíticas:** 5 relatórios SQL encadeados (`INNER JOIN`, `LEFT OUTER JOIN`, `GROUP BY`, `HAVING` e `Subconsulta`)

### Diagrama Entidade-Relacionamento Estendido (DER/EER — Dia)

![DER do Stage DB](docs/StageDB_DER.png)

---

## Como Usar

### Opção 1 — Acessar online (sem instalar nada)

Basta abrir no navegador: **https://stage-db.vercel.app/**

Todas as operações de CRUD nas 15 tabelas, validações dos 7 gatilhos PL/pgSQL e os 5 relatórios SQL funcionam diretamente pela interface Web.

---

### Opção 2 — Rodar localmente no seu computador

#### Pré-requisitos

- **Node.js 18 ou superior** (inclui `npm`) — download em https://nodejs.org/
- **Git** (ou baixar o `.zip` pelo GitHub)
- **Não é necessário instalar PostgreSQL localmente** caso você utilize a `DATABASE_URL` do banco na nuvem (Cenário A). Caso queira rodar com um banco PostgreSQL próprio, basta ter PostgreSQL 15+ local ou um projeto gratuito no Supabase (Cenário B).

#### Cenário A — Conectando ao banco `stage-db` da equipe (Supabase)

1. Clone o repositório e instale as dependências:
   ```bash
   git clone https://github.com/caiocesar06/stage-db.git
   cd stage-db
   npm install
   ```
2. Crie o arquivo `.env` na raiz do projeto copiando o modelo `.env.example`:
   - **Windows (PowerShell):**
     ```powershell
     Copy-Item .env.example .env
     ```
   - **Linux / macOS / Git Bash:**
     ```bash
     cp .env.example .env
     ```
3. Abra o arquivo `.env` e preencha `DATABASE_URL` com a string de conexão do projeto no Supabase (compartilhada em privado entre os integrantes da equipe):
   ```env
   DATABASE_URL=postgresql://postgres.SEU_PROJECT_REF:SUA_SENHA@aws-0-sa-east-1.pooler.supabase.com:5432/postgres
   PORT=3000
   ```
4. Inicie o servidor:
   ```bash
   npm start
   ```
5. Acesse **http://localhost:3000** no navegador.

#### Cenário B — Rodando com um banco PostgreSQL próprio (local ou novo projeto Supabase)

Se quiser subir uma instância totalmente independente do banco (sem precisar da `DATABASE_URL` da equipe):

1. Crie um banco PostgreSQL vazio (localmente ou em um novo projeto no [Supabase](https://supabase.com/)).
2. Execute os scripts da pasta `sql/` nesta ordem exata:
   1. `sql/01_ddl_tabelas.sql` — cria as 15 tabelas e restrições DDL
   2. `sql/02_triggers.sql` — cria as funções e os 7 gatilhos PL/pgSQL
   3. `sql/03_povoamento.sql` — insere os 152 registros iniciais ($\ge 5$ por tabela)
   4. *(Opcional)* `sql/04_teste_triggers.sql` — executa a bateria de validação dos 7 gatilhos
   5. *(Opcional)* `sql/05_relatorios.sql` — executa os 5 relatórios SQL diretamente no SGBD
3. Configure o arquivo `.env` com a `DATABASE_URL` do **seu** banco (ex.: `postgresql://postgres:suasenha@localhost:5432/stagedb`).
4. Rode `npm install` e `npm start`, acessando **http://localhost:3000**.

---

## Estrutura do Repositório

```text
stage-db/
├── api/
│   └── index.js                # Entrypoint serverless para Vercel
├── docs/
│   ├── StageDB_DER.dia         # Arquivo nativo do Dia Diagram Editor
│   ├── StageDB_DER.png         # Exportação em alta resolução do DER
│   └── TP_StageDB_Final.tex    # Fonte LaTeX da documentação do Trabalho Prático
├── public/
│   ├── index.html              # Interface Web principal
│   ├── styles.css              # Estilos da aplicação
│   └── app.js                  # Lógica de CRUD, alertas de triggers e relatórios
├── sql/
│   ├── 01_ddl_tabelas.sql      # DDL das 15 tabelas
│   ├── 02_triggers.sql         # 7 gatilhos PL/pgSQL
│   ├── 03_povoamento.sql       # Povoamento (>= 5 registros/tabela)
│   ├── 04_teste_triggers.sql   # Testes automatizados de bloqueio dos gatilhos
│   └── 05_relatorios.sql       # 5 relatórios SQL obrigatórios
├── .env.example                # Modelo de variáveis de ambiente (sem credenciais)
├── package.json                # Dependências Node.js (express, pg, dotenv)
├── render.yaml                 # Blueprint para deploy no Render
├── server.js                   # Backend Express + API REST
└── vercel.json                 # Regras de roteamento para Vercel
```

---

## Tabelas, Gatilhos e Relatórios Implementados

- **15 Tabelas (CRUD completo na interface Web):**
  `organizador`, `pessoa_fisica`, `pessoa_juridica`, `local_evento`, `evento`, `evento_artistico`, `evento_esportivo`, `evento_academico`, `evento_outros`, `catalogo_atividade`, `atividade`, `participante`, `inscreve`, `participa` e `certificado`.
- **7 Gatilhos PL/pgSQL:**
  1. `trg_validar_vagas_capacidade` — impede `vagas_totais > local_evento.capacidade_max`
  2. `trg_disjuncao_pf` / `trg_disjuncao_pj` — impede o mesmo `id_organizador` em PF e PJ simultaneamente
  3. `trg_sub_*` — garante coerência entre `evento.tipo_evento` e as 4 subclasses
  4. `trg_validar_data_atividade` — exige `data_atividade` dentro de `[data_inicio, data_fim]` do evento
  5. `trg_validar_inscricao` + `trg_atualizar_total_inscritos` — isenção automática em evento gratuito, limite de vagas, classificação etária em eventos artísticos e cálculo automático do atributo derivado `total_inscritos`
  6. `trg_validar_participacao` — exige inscrição prévia `PAGO` ou `ISENTO` no evento para participar de atividade
  7. `trg_validar_certificado` — exige presença confirmada (`presenca = 'S'`) em `participa` para emissão de certificado
- **5 Relatórios SQL (Etapa 5b):**
  1. Programação detalhada de atividades (`INNER JOIN` entre 4 tabelas)
  2. Eventos e inscrições incluindo eventos sem inscritos (`LEFT OUTER JOIN`)
  3. Ocupação e receita consolidada por evento (`GROUP BY` sobre o `LEFT OUTER JOIN`)
  4. Eventos com alta adesão — mínimo 2 inscritos ativos (`HAVING`)
  5. Eventos acima da média geral de inscritos com contagem de certificados (`Subconsulta`)

---

## Deploy em Nuvem (Vercel / Render)

- **Vercel:** importe o repositório em https://vercel.com/new, configure a variável de ambiente `DATABASE_URL` e clique em **Deploy**.
- **Render:** importe o repositório como Web Service Node.js (`npm install` / `npm start`) e adicione a variável `DATABASE_URL`.
