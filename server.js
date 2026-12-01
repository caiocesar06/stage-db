require('dotenv').config();
const express = require('express');
const path = require('path');
const { Pool } = require('pg');

const app = express();
const PORT = process.env.PORT || 3000;

if (!process.env.DATABASE_URL) {
  console.warn('[AVISO] Variavel DATABASE_URL nao definida no .env. Configure .env antes de operar o banco.');
}

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  max: 3,
  idleTimeoutMillis: 10000,
  connectionTimeoutMillis: 10000,
  ssl: process.env.DATABASE_URL && !process.env.DATABASE_URL.includes('localhost')
    ? { rejectUnauthorized: false }
    : false,
});

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// =============================================================================
// METADADOS DAS 15 TABELAS
// =============================================================================
const TABLES = {
  organizador: {
    label: 'Organizadores (Categoria)',
    group: 'Organizadores',
    pk: ['id_organizador'],
    autoPk: 'id_organizador',
    orderBy: 'id_organizador',
    columns: [
      { name: 'id_organizador', label: 'ID Organizador', type: 'number', pk: true, auto: true },
      { name: 'email',          label: 'E-mail',         type: 'email',  required: true },
      { name: 'telefone',       label: 'Telefone',       type: 'text',   required: true, placeholder: '(31) 99999-0000' },
    ],
  },
  pessoa_fisica: {
    label: 'Pessoa Física',
    group: 'Organizadores',
    pk: ['cpf'],
    orderBy: 'id_organizador',
    columns: [
      { name: 'cpf',            label: 'CPF (11 dígitos)', type: 'text',   pk: true, required: true, placeholder: '11122233301' },
      { name: 'nome',           label: 'Nome Completo',    type: 'text',   required: true },
      { name: 'id_organizador', label: 'Organizador',      type: 'select', required: true, fk: { table: 'organizador', valueCol: 'id_organizador', labelExpr: "id_organizador || ' - ' || email" } },
    ],
  },
  pessoa_juridica: {
    label: 'Pessoa Jurídica',
    group: 'Organizadores',
    pk: ['cnpj'],
    orderBy: 'id_organizador',
    columns: [
      { name: 'cnpj',           label: 'CNPJ (14 dígitos)', type: 'text',   pk: true, required: true, placeholder: '12345678000101' },
      { name: 'razao_social',   label: 'Razão Social',      type: 'text',   required: true },
      { name: 'id_organizador', label: 'Organizador',       type: 'select', required: true, fk: { table: 'organizador', valueCol: 'id_organizador', labelExpr: "id_organizador || ' - ' || email" } },
    ],
  },
  local_evento: {
    label: 'Locais de Evento',
    group: 'Infraestrutura',
    pk: ['cod_local'],
    autoPk: 'cod_local',
    orderBy: 'cod_local',
    columns: [
      { name: 'cod_local',      label: 'Cód. Local',       type: 'number', pk: true, auto: true },
      { name: 'nome_local',     label: 'Nome do Local',    type: 'text',   required: true },
      { name: 'capacidade_max', label: 'Capacidade Máx.',  type: 'number', required: true },
      { name: 'rua',            label: 'Rua',              type: 'text',   required: true },
      { name: 'numero',         label: 'Número',           type: 'text',   required: true },
      { name: 'bairro',         label: 'Bairro',           type: 'text',   required: true },
      { name: 'cidade',         label: 'Cidade',           type: 'text',   required: true },
    ],
  },
  evento: {
    label: 'Eventos (Superclasse)',
    group: 'Eventos',
    pk: ['cod_evento'],
    autoPk: 'cod_evento',
    orderBy: 'cod_evento',
    columns: [
      { name: 'cod_evento',      label: 'Cód. Evento',       type: 'number', pk: true, auto: true },
      { name: 'titulo',          label: 'Título',            type: 'text',   required: true },
      { name: 'data_inicio',     label: 'Data Início',       type: 'date',   required: true },
      { name: 'data_fim',        label: 'Data Fim',          type: 'date',   required: true },
      { name: 'vagas_totais',    label: 'Vagas Totais',      type: 'number', required: true },
      { name: 'valor_inscricao', label: 'Taxa (R$)',         type: 'decimal',required: true },
      { name: 'tipo_evento',     label: 'Tipo',              type: 'enum',   required: true, options: ['ARTISTICO', 'ESPORTIVO', 'ACADEMICO', 'OUTROS'] },
      { name: 'total_inscritos', label: 'Inscritos (Deriv.)',type: 'number', readonly: true },
      { name: 'id_organizador',  label: 'Organizador',       type: 'select', required: true, fk: { table: 'organizador', valueCol: 'id_organizador', labelExpr: "id_organizador || ' - ' || email" } },
      { name: 'cod_local',       label: 'Local',             type: 'select', required: true, fk: { table: 'local_evento', valueCol: 'cod_local', labelExpr: "cod_local || ' - ' || nome_local || ' (cap: ' || capacidade_max || ')'" } },
    ],
  },
  evento_artistico: {
    label: 'Eventos Artísticos',
    group: 'Eventos',
    pk: ['cod_evento'],
    orderBy: 'cod_evento',
    columns: [
      { name: 'cod_evento',           label: 'Evento',               type: 'select', pk: true, required: true, fk: { table: 'evento', valueCol: 'cod_evento', labelExpr: "cod_evento || ' - ' || titulo || ' [' || tipo_evento || ']'" } },
      { name: 'classificacao_etaria', label: 'Classificação Etária', type: 'enum_num', required: true, options: [0, 10, 12, 14, 16, 18] },
      { name: 'genero_artistico',     label: 'Gênero Artístico',     type: 'text',   required: true },
    ],
  },
  evento_esportivo: {
    label: 'Eventos Esportivos',
    group: 'Eventos',
    pk: ['cod_evento'],
    orderBy: 'cod_evento',
    columns: [
      { name: 'cod_evento', label: 'Evento',     type: 'select', pk: true, required: true, fk: { table: 'evento', valueCol: 'cod_evento', labelExpr: "cod_evento || ' - ' || titulo || ' [' || tipo_evento || ']'" } },
      { name: 'modalidade', label: 'Modalidade', type: 'text',   required: true },
      { name: 'categoria',  label: 'Categoria',  type: 'text',   required: true },
    ],
  },
  evento_academico: {
    label: 'Eventos Acadêmicos',
    group: 'Eventos',
    pk: ['cod_evento'],
    orderBy: 'cod_evento',
    columns: [
      { name: 'cod_evento',        label: 'Evento',               type: 'select', pk: true, required: true, fk: { table: 'evento', valueCol: 'cod_evento', labelExpr: "cod_evento || ' - ' || titulo || ' [' || tipo_evento || ']'" } },
      { name: 'area_conhecimento', label: 'Área do Conhecimento', type: 'text',   required: true },
      { name: 'carga_horaria',     label: 'Carga Horária (h)',    type: 'number', required: true },
    ],
  },
  evento_outros: {
    label: 'Eventos Outros',
    group: 'Eventos',
    pk: ['cod_evento'],
    orderBy: 'cod_evento',
    columns: [
      { name: 'cod_evento',     label: 'Evento',            type: 'select', pk: true, required: true, fk: { table: 'evento', valueCol: 'cod_evento', labelExpr: "cod_evento || ' - ' || titulo || ' [' || tipo_evento || ']'" } },
      { name: 'descricao_tipo', label: 'Descrição do Tipo', type: 'text',   required: true },
    ],
  },
  catalogo_atividade: {
    label: 'Catálogo de Atividades',
    group: 'Programação',
    pk: ['cod_catalogo'],
    autoPk: 'cod_catalogo',
    orderBy: 'cod_catalogo',
    columns: [
      { name: 'cod_catalogo',   label: 'Cód. Catálogo',    type: 'number', pk: true, auto: true },
      { name: 'nome_atividade', label: 'Nome da Atividade',type: 'text',   required: true },
      { name: 'descricao',      label: 'Descrição',        type: 'text',   required: true },
    ],
  },
  atividade: {
    label: 'Atividades (Instâncias)',
    group: 'Programação',
    pk: ['cod_evento', 'num_atividade'],
    orderBy: 'cod_evento, num_atividade',
    columns: [
      { name: 'cod_evento',     label: 'Evento',           type: 'select', pk: true, required: true, fk: { table: 'evento', valueCol: 'cod_evento', labelExpr: "cod_evento || ' - ' || titulo || ' (' || data_inicio || ' a ' || data_fim || ')'" } },
      { name: 'num_atividade',  label: 'Nº Sequencial',    type: 'number', pk: true, required: true },
      { name: 'cod_catalogo',   label: 'Catálogo',         type: 'select', required: true, fk: { table: 'catalogo_atividade', valueCol: 'cod_catalogo', labelExpr: "cod_catalogo || ' - ' || nome_atividade" } },
      { name: 'data_atividade', label: 'Data',             type: 'date',   required: true },
      { name: 'sala_espaco',    label: 'Sala / Espaço',    type: 'text',   required: true },
      { name: 'hora_inicio',    label: 'Hora Início',      type: 'time',   required: true },
      { name: 'hora_fim',       label: 'Hora Fim',         type: 'time',   required: true },
    ],
  },
  participante: {
    label: 'Participantes',
    group: 'Público & Certificados',
    pk: ['cpf'],
    orderBy: 'nome',
    columns: [
      { name: 'cpf',             label: 'CPF (11 dígitos)', type: 'text',  pk: true, required: true, placeholder: '10020030099' },
      { name: 'nome',            label: 'Nome Completo',    type: 'text',  required: true },
      { name: 'email',           label: 'E-mail',           type: 'email', required: true },
      { name: 'data_nascimento', label: 'Data Nascimento',  type: 'date',  required: true },
    ],
  },
  inscreve: {
    label: 'Inscrições em Eventos',
    group: 'Público & Certificados',
    pk: ['cod_evento', 'cpf_participante'],
    orderBy: 'cod_evento, data_inscricao',
    columns: [
      { name: 'cod_evento',       label: 'Evento',          type: 'select', pk: true, required: true, fk: { table: 'evento', valueCol: 'cod_evento', labelExpr: "cod_evento || ' - ' || titulo || ' (R$ ' || valor_inscricao || ')'" } },
      { name: 'cpf_participante', label: 'Participante',    type: 'select', pk: true, required: true, fk: { table: 'participante', valueCol: 'cpf', labelExpr: "cpf || ' - ' || nome" } },
      { name: 'data_inscricao',   label: 'Data Inscrição',  type: 'date',   required: true },
      { name: 'status_pagamento', label: 'Status Pagamento',type: 'enum',   required: true, options: ['PENDENTE', 'PAGO', 'ISENTO', 'CANCELADO'] },
    ],
  },
  participa: {
    label: 'Participação em Atividades',
    group: 'Público & Certificados',
    pk: ['cod_evento', 'num_atividade', 'cpf_participante'],
    orderBy: 'cod_evento, num_atividade, cpf_participante',
    columns: [
      { name: 'cod_evento',       label: 'Evento',          type: 'select', pk: true, required: true, fk: { table: 'evento', valueCol: 'cod_evento', labelExpr: "cod_evento || ' - ' || titulo" } },
      { name: 'num_atividade',    label: 'Nº Atividade',    type: 'number', pk: true, required: true },
      { name: 'cpf_participante', label: 'Participante',    type: 'select', pk: true, required: true, fk: { table: 'participante', valueCol: 'cpf', labelExpr: "cpf || ' - ' || nome" } },
      { name: 'papel',            label: 'Papel',           type: 'enum',   required: true, options: ['OUVINTE', 'PALESTRANTE', 'MEDIADOR', 'COMPETIDOR', 'ARTISTA'] },
      { name: 'presenca',         label: 'Presença',        type: 'enum',   required: true, options: ['S', 'N'] },
    ],
  },
  certificado: {
    label: 'Certificados (Ent. Fraca)',
    group: 'Público & Certificados',
    pk: ['cod_evento', 'num_atividade', 'cpf_participante'],
    orderBy: 'data_emissao DESC, cod_validacao',
    columns: [
      { name: 'cod_evento',       label: 'Evento',            type: 'select', pk: true, required: true, fk: { table: 'evento', valueCol: 'cod_evento', labelExpr: "cod_evento || ' - ' || titulo" } },
      { name: 'num_atividade',    label: 'Nº Atividade',      type: 'number', pk: true, required: true },
      { name: 'cpf_participante', label: 'Participante',      type: 'select', pk: true, required: true, fk: { table: 'participante', valueCol: 'cpf', labelExpr: "cpf || ' - ' || nome" } },
      { name: 'cod_validacao',    label: 'Código Validação',  type: 'text',   required: true, placeholder: 'STG-2026-0009-XXXX' },
      { name: 'data_emissao',     label: 'Data Emissão',      type: 'date',   required: true },
      { name: 'carga_horaria',    label: 'Carga Horária (h)', type: 'decimal',required: true },
    ],
  },
};

// =============================================================================
// OS 5 RELATORIOS SQL OBRIGATORIOS
// =============================================================================
const CONSULTAS_RELATORIOS = {
  1: `SELECT
    e.cod_evento,
    e.titulo            AS evento,
    e.tipo_evento,
    l.nome_local        AS local,
    a.num_atividade,
    c.nome_atividade    AS atividade_catalogo,
    a.data_atividade,
    a.sala_espaco,
    a.hora_inicio,
    a.hora_fim
FROM evento e
INNER JOIN local_evento l       ON l.cod_local    = e.cod_local
INNER JOIN atividade a          ON a.cod_evento   = e.cod_evento
INNER JOIN catalogo_atividade c ON c.cod_catalogo = a.cod_catalogo
ORDER BY e.data_inicio, a.data_atividade, a.hora_inicio;`,
  2: `SELECT
    e.cod_evento,
    e.titulo            AS evento,
    e.tipo_evento,
    l.nome_local        AS local,
    e.vagas_totais,
    e.valor_inscricao,
    p.nome AS participante,
    i.data_inscricao,
    i.status_pagamento
FROM evento e
INNER JOIN local_evento l      ON l.cod_local  = e.cod_local
LEFT OUTER JOIN inscreve i     ON i.cod_evento = e.cod_evento
LEFT OUTER JOIN participante p ON p.cpf        = i.cpf_participante
ORDER BY e.cod_evento, i.data_inscricao NULLS LAST;`,
  3: `SELECT
    e.cod_evento,
    e.titulo AS evento,
    e.tipo_evento,
    l.nome_local AS local,
    e.vagas_totais,
    COUNT(i.cpf_participante) AS inscritos_ativos,
    ROUND(100.0 * COUNT(i.cpf_participante) / e.vagas_totais, 2) AS ocupacao_pct
FROM evento e
INNER JOIN local_evento l ON l.cod_local = e.cod_local
LEFT JOIN inscreve i
    ON i.cod_evento = e.cod_evento
    AND i.status_pagamento <> 'CANCELADO'
GROUP BY e.cod_evento, e.titulo, e.tipo_evento, l.nome_local, e.vagas_totais
ORDER BY inscritos_ativos DESC, e.cod_evento;`,
  4: `SELECT
    e.cod_evento,
    e.titulo AS evento,
    e.tipo_evento,
    l.nome_local AS local,
    COUNT(i.cpf_participante) AS inscritos_ativos
FROM evento e
INNER JOIN local_evento l ON l.cod_local = e.cod_local
LEFT JOIN inscreve i
    ON i.cod_evento = e.cod_evento
    AND i.status_pagamento <> 'CANCELADO'
GROUP BY e.cod_evento, e.titulo, e.tipo_evento, l.nome_local
HAVING COUNT(i.cpf_participante) >= 2
ORDER BY inscritos_ativos DESC, e.cod_evento;`,
  5: `SELECT
    e.cod_evento,
    e.titulo AS evento,
    e.tipo_evento,
    l.nome_local AS local,
    COUNT(i.cpf_participante) AS inscritos_ativos,
    media.media_geral
FROM evento e
INNER JOIN local_evento l ON l.cod_local = e.cod_local
LEFT JOIN inscreve i
    ON i.cod_evento = e.cod_evento
    AND i.status_pagamento <> 'CANCELADO'
CROSS JOIN (
    SELECT ROUND(AVG(contagem.qtd_inscritos), 2) AS media_geral
    FROM (
        SELECT e2.cod_evento, COUNT(i2.cpf_participante) AS qtd_inscritos
        FROM evento e2
        LEFT JOIN inscreve i2
            ON i2.cod_evento = e2.cod_evento
            AND i2.status_pagamento <> 'CANCELADO'
        GROUP BY e2.cod_evento
    ) contagem
) media
GROUP BY e.cod_evento, e.titulo, e.tipo_evento, l.nome_local, media.media_geral
HAVING COUNT(i.cpf_participante) > media.media_geral
ORDER BY inscritos_ativos DESC;`,
};

const RELATORIOS = {
  1: {
    id: 1,
    titulo: 'Relatório 1 — Programação Detalhada de Atividades',
    requisito: 'Junção interna de Eventos, Local, Atividades e Catálogo de Atividades',
    descricao: 'Cruza EVENTO, LOCAL_EVENTO, ATIVIDADE e CATALOGO_ATIVIDADE via INNER JOIN para exibir a agenda completa de atividades instanciadas.',
  },
  2: {
    id: 2,
    titulo: 'Relatório 2 — Eventos e Inscrições',
    requisito: 'Junção externa entre EVENTO, INSCREVE e PARTICIPANTE para preservar eventos sem inscrições',
    descricao: 'Utiliza LEFT OUTER JOIN entre EVENTO, INSCREVE e PARTICIPANTE para listar todos os eventos cadastrados, preservando inclusive aqueles sem inscrições.',
  },
  3: {
    id: 3,
    titulo: 'Relatório 3 — Inscrições Ativas e Ocupação',
    requisito: 'Sentença de grupo envolvendo a junção externa anterior',
    descricao: 'Agrupa as inscrições ativas por evento e calcula a taxa de ocupação.',
  },
  4: {
    id: 4,
    titulo: 'Relatório 4 — Eventos com Alta Adesão',
    requisito: 'Sentença com cláusula HAVING a partir da consulta de grupo anterior',
    descricao: 'Mostra os eventos que possuem pelo menos duas inscrições ativas.',
  },
  5: {
    id: 5,
    titulo: 'Relatório 5 — Eventos Acima da Média Geral de Inscritos',
    requisito: 'Sentença envolvendo subconsulta a partir das consultas anteriores',
    descricao: 'Compara a quantidade de inscrições ativas de cada evento com a média geral, calculada em uma subconsulta.',
  },
};

function formatPgValue(val) {
  if (val instanceof Date) {
    return val.toISOString().slice(0, 10);
  }
  return val;
}

function formatRows(rows) {
  return rows.map((r) => {
    const out = {};
    for (const [k, v] of Object.entries(r)) {
      out[k] = formatPgValue(v);
    }
    return out;
  });
}

function coerceValue(col, raw) {
  if (raw === '' || raw === null || raw === undefined) return null;
  if (col.type === 'number' || col.type === 'enum_num') return parseInt(raw, 10);
  if (col.type === 'decimal') return parseFloat(raw);
  return String(raw).trim();
}

// =============================================================================
// ROTAS DA API
// =============================================================================
app.get('/api/meta', (req, res) => {
  res.json({
    tables: TABLES,
    relatorios: Object.values(RELATORIOS).map(({ id, titulo, requisito, descricao }) => ({
      id, titulo, requisito, descricao,
    })),
  });
});

app.get('/api/dashboard', async (req, res) => {
  try {
    const countsSql = Object.keys(TABLES)
      .map((t) => `SELECT '${t}' AS tabela, COUNT(*)::int AS total FROM ${t}`)
      .join(' UNION ALL ');
    const { rows: counts } = await pool.query(countsSql);
    const { rows: ver } = await pool.query('SELECT version() AS version, current_database() AS db');
    const { rows: resumoEventos } = await pool.query(`
      SELECT tipo_evento, COUNT(*)::int AS qtd_eventos, SUM(total_inscritos)::int AS total_inscritos
        FROM evento
       GROUP BY tipo_evento
       ORDER BY tipo_evento
    `);
    res.json({
      ok: true,
      db: ver[0],
      counts,
      resumoEventos,
    });
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

// Catálogo público apresentado na página inicial
app.get('/api/eventos-publicos', async (req, res) => {
  try {
    const { rows } = await pool.query(`
      SELECT
        e.cod_evento,
        e.titulo,
        e.data_inicio,
        e.data_fim,
        e.vagas_totais,
        e.valor_inscricao,
        e.tipo_evento,
        e.total_inscritos,
        l.nome_local,
        l.cidade
      FROM evento e
      JOIN local_evento l ON l.cod_local = e.cod_local
      ORDER BY e.data_inicio, e.cod_evento
    `);
    res.json({ eventos: formatRows(rows) });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/api/eventos/:codEvento/inscricoes', async (req, res) => {
  const codEvento = Number(req.params.codEvento);
  const { nome, email, data_nascimento: dataNascimento } = req.body || {};
  const cpfInput = String(req.body?.cpf || '').trim();
  const cpf = cpfInput.replace(/\D/g, '');

  if (!Number.isInteger(codEvento) || codEvento < 1) {
    return res.status(400).json({ error: 'Código de evento inválido.' });
  }
  if (!/^(\d{11}|\d{3}\.\d{3}\.\d{3}-\d{2})$/.test(cpfInput)
      || !nome?.trim() || !email?.trim() || !dataNascimento) {
    return res.status(400).json({ error: 'Informe CPF, nome, e-mail e data de nascimento válidos.' });
  }

  let client;
  try {
    client = await pool.connect();
    await client.query('BEGIN');

    const evento = await client.query(
      'SELECT cod_evento FROM evento WHERE cod_evento = $1',
      [codEvento]
    );
    if (evento.rowCount === 0) {
      await client.query('ROLLBACK');
      return res.status(404).json({ error: 'Evento não encontrado.' });
    }

    await client.query(
      `INSERT INTO participante (cpf, nome, email, data_nascimento)
       VALUES ($1, $2, $3, $4)
       ON CONFLICT (cpf) DO NOTHING`,
      [cpf, nome.trim(), email.trim(), dataNascimento]
    );

    const inscricao = await client.query(
      `INSERT INTO inscreve (cod_evento, cpf_participante, status_pagamento)
       VALUES ($1, $2, 'PENDENTE')
       RETURNING status_pagamento`,
      [codEvento, cpf]
    );

    await client.query('COMMIT');
    res.status(201).json({
      ok: true,
      status_pagamento: inscricao.rows[0].status_pagamento,
      message: 'Inscrição registrada com sucesso.',
    });
  } catch (err) {
    if (client) await client.query('ROLLBACK');
    const status = err.code === '23505' ? 409
      : err.code?.startsWith('23') || err.code === 'P0001' ? 400
      : 500;
    res.status(status).json({
      error: err.code === '23505'
        ? 'Este participante já está inscrito ou o e-mail pertence a outro CPF.'
        : err.message,
      detail: err.detail || null,
    });
  } finally {
    if (client) client.release();
  }
});

// Opcoes de FK para formularios
app.get('/api/tabelas/:tabela/options', async (req, res) => {
  const cfg = TABLES[req.params.tabela];
  if (!cfg) return res.status(404).json({ error: 'Tabela inválida.' });
  try {
    const fkOptions = {};
    for (const col of cfg.columns) {
      if (col.fk) {
        const sql = `SELECT ${col.fk.valueCol} AS value, (${col.fk.labelExpr}) AS label FROM ${col.fk.table} ORDER BY ${col.fk.valueCol}`;
        const { rows } = await pool.query(sql);
        fkOptions[col.name] = rows;
      }
    }
    res.json({ fkOptions });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// LISTAR
app.get('/api/tabelas/:tabela', async (req, res) => {
  const tabela = req.params.tabela;
  const cfg = TABLES[tabela];
  if (!cfg) return res.status(404).json({ error: 'Tabela inválida.' });
  try {
    const sql = `SELECT * FROM ${tabela} ORDER BY ${cfg.orderBy};`;
    const { rows } = await pool.query(sql);
    res.json({ tabela, sql, rows: formatRows(rows) });
  } catch (err) {
    res.status(500).json({ error: err.message, detail: err.detail || null });
  }
});

// INSERIR
app.post('/api/tabelas/:tabela', async (req, res) => {
  const tabela = req.params.tabela;
  const cfg = TABLES[tabela];
  if (!cfg) return res.status(404).json({ error: 'Tabela inválida.' });

  const cols = [];
  const vals = [];
  const placeholders = [];
  for (const col of cfg.columns) {
    if (col.readonly) continue;
    const raw = req.body[col.name];
    if (col.auto && (raw === '' || raw === null || raw === undefined)) continue;
    const val = coerceValue(col, raw);
    cols.push(col.name);
    vals.push(val);
    placeholders.push(`$${vals.length}`);
  }

  const sql = `INSERT INTO ${tabela} (${cols.join(', ')}) VALUES (${placeholders.join(', ')}) RETURNING *;`;
  try {
    const { rows } = await pool.query(sql, vals);
    res.status(201).json({ ok: true, sql, params: vals, row: formatRows(rows)[0] });
  } catch (err) {
    res.status(400).json({
      ok: false,
      sql,
      error: err.message,
      detail: err.detail || null,
      code: err.code || null,
    });
  }
});

// ATUALIZAR (suporta PK simples e composta)
app.put('/api/tabelas/:tabela', async (req, res) => {
  const tabela = req.params.tabela;
  const cfg = TABLES[tabela];
  if (!cfg) return res.status(404).json({ error: 'Tabela inválida.' });

  const { keys, data } = req.body || {};
  if (!keys || !data) return res.status(400).json({ error: 'Payload inválido (esperado { keys, data }).' });

  const setParts = [];
  const vals = [];
  for (const col of cfg.columns) {
    if (col.readonly || col.pk) continue;
    if (Object.prototype.hasOwnProperty.call(data, col.name)) {
      vals.push(coerceValue(col, data[col.name]));
      setParts.push(`${col.name} = $${vals.length}`);
    }
  }
  if (setParts.length === 0) {
    return res.status(400).json({ error: 'Nenhum campo editável informado.' });
  }

  const whereParts = [];
  for (const pkColName of cfg.pk) {
    const pkCol = cfg.columns.find((c) => c.name === pkColName);
    vals.push(coerceValue(pkCol, keys[pkColName]));
    whereParts.push(`${pkColName} = $${vals.length}`);
  }

  const sql = `UPDATE ${tabela} SET ${setParts.join(', ')} WHERE ${whereParts.join(' AND ')} RETURNING *;`;
  try {
    const { rows } = await pool.query(sql, vals);
    if (rows.length === 0) return res.status(404).json({ ok: false, error: 'Registro não encontrado.' });
    res.json({ ok: true, sql, params: vals, row: formatRows(rows)[0] });
  } catch (err) {
    res.status(400).json({
      ok: false,
      sql,
      error: err.message,
      detail: err.detail || null,
      code: err.code || null,
    });
  }
});

// REMOVER (suporta PK simples e composta)
app.delete('/api/tabelas/:tabela', async (req, res) => {
  const tabela = req.params.tabela;
  const cfg = TABLES[tabela];
  if (!cfg) return res.status(404).json({ error: 'Tabela inválida.' });

  const { keys } = req.body || {};
  if (!keys) return res.status(400).json({ error: 'Chaves primárias não informadas.' });

  const whereParts = [];
  const vals = [];
  for (const pkColName of cfg.pk) {
    const pkCol = cfg.columns.find((c) => c.name === pkColName);
    vals.push(coerceValue(pkCol, keys[pkColName]));
    whereParts.push(`${pkColName} = $${vals.length}`);
  }

  const sql = `DELETE FROM ${tabela} WHERE ${whereParts.join(' AND ')} RETURNING *;`;
  try {
    const { rows } = await pool.query(sql, vals);
    if (rows.length === 0) return res.status(404).json({ ok: false, error: 'Registro não encontrado.' });
    res.json({ ok: true, sql, params: vals, deleted: formatRows(rows)[0] });
  } catch (err) {
    res.status(400).json({
      ok: false,
      sql,
      error: err.message,
      detail: err.detail || null,
      code: err.code || null,
    });
  }
});

// RELATORIOS SQL (1 a 5)
app.get('/api/relatorios/:id', async (req, res) => {
  const rel = RELATORIOS[req.params.id];
  const consulta = CONSULTAS_RELATORIOS[req.params.id];
  if (!rel || !consulta) return res.status(404).json({ error: 'Relatório inválido.' });
  try {
    const { rows, fields } = await pool.query(consulta);
    res.json({
      ...rel,
      columns: fields.map((f) => f.name),
      rows: formatRows(rows),
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Stage DB Web rodando em http://localhost:${PORT}`);
  });
}

module.exports = app;
