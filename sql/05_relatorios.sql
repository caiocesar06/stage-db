-- =============================================================================
-- Stage DB - Etapa 5b: Os 5 Relatorios SQL Obrigatorios (encadeados conforme enunciado)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- RELATORIO 1: Juncao Interna (INNER JOIN) de no minimo duas tabelas
-- Programacao detalhada de atividades com evento, local e catalogo
-- -----------------------------------------------------------------------------
SELECT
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
ORDER BY e.data_inicio, a.data_atividade, a.hora_inicio;

-- -----------------------------------------------------------------------------
-- RELATORIO 2: Juncao Externa (LEFT OUTER JOIN) de no minimo duas tabelas
-- Todos os eventos cadastrados e suas respectivas inscricoes (incluindo eventos
-- que ainda nao possuem nenhum inscrito, demonstrando o efeito do LEFT JOIN)
-- -----------------------------------------------------------------------------
SELECT
    e.cod_evento,
    e.titulo            AS evento,
    e.tipo_evento,
    l.nome_local        AS local,
    e.vagas_totais,
    e.valor_inscricao,
    p.nome              AS participante,
    i.data_inscricao,
    i.status_pagamento
FROM evento e
INNER JOIN local_evento l      ON l.cod_local        = e.cod_local
LEFT OUTER JOIN inscreve i     ON i.cod_evento       = e.cod_evento
LEFT OUTER JOIN participante p ON p.cpf              = i.cpf_participante
ORDER BY e.cod_evento, i.data_inscricao NULLS LAST;

-- -----------------------------------------------------------------------------
-- RELATORIO 3: Sentenca de grupo (GROUP BY) envolvendo a juncao externa do item 2
-- Resumo consolidado por evento: total de inscricoes ativas, inscricoes pagas,
-- taxa de ocupacao (%) e receita confirmada (incluindo eventos com 0 inscritos)
-- -----------------------------------------------------------------------------
SELECT
    e.cod_evento,
    e.titulo                                                             AS evento,
    e.tipo_evento,
    l.nome_local                                                         AS local,
    e.vagas_totais,
    COUNT(i.cpf_participante) FILTER (WHERE i.status_pagamento <> 'CANCELADO') AS inscritos_ativos,
    COUNT(i.cpf_participante) FILTER (WHERE i.status_pagamento = 'PAGO')       AS inscritos_pagos,
    ROUND(
        100.0 * COUNT(i.cpf_participante) FILTER (WHERE i.status_pagamento <> 'CANCELADO')
        / e.vagas_totais, 2
    )                                                                    AS ocupacao_pct,
    COALESCE(
        SUM(CASE WHEN i.status_pagamento = 'PAGO' THEN e.valor_inscricao ELSE 0.00 END),
        0.00
    )                                                                    AS receita_confirmada
FROM evento e
INNER JOIN local_evento l  ON l.cod_local  = e.cod_local
LEFT OUTER JOIN inscreve i ON i.cod_evento = e.cod_evento
GROUP BY e.cod_evento, e.titulo, e.tipo_evento, l.nome_local, e.vagas_totais, e.valor_inscricao
ORDER BY inscritos_ativos DESC, receita_confirmada DESC, e.cod_evento;

-- -----------------------------------------------------------------------------
-- RELATORIO 4: Clausula HAVING a partir da consulta de grupo do item 3
-- Filtra apenas os eventos com pelo menos 2 inscricoes ativas (alta adesao)
-- -----------------------------------------------------------------------------
SELECT
    e.cod_evento,
    e.titulo                                                             AS evento,
    e.tipo_evento,
    l.nome_local                                                         AS local,
    COUNT(i.cpf_participante) FILTER (WHERE i.status_pagamento <> 'CANCELADO') AS inscritos_ativos,
    COALESCE(
        SUM(CASE WHEN i.status_pagamento = 'PAGO' THEN e.valor_inscricao ELSE 0.00 END),
        0.00
    )                                                                    AS receita_confirmada
FROM evento e
INNER JOIN local_evento l  ON l.cod_local  = e.cod_local
LEFT OUTER JOIN inscreve i ON i.cod_evento = e.cod_evento
GROUP BY e.cod_evento, e.titulo, e.tipo_evento, l.nome_local, e.valor_inscricao
HAVING COUNT(i.cpf_participante) FILTER (WHERE i.status_pagamento <> 'CANCELADO') >= 2
ORDER BY inscritos_ativos DESC, receita_confirmada DESC;

-- -----------------------------------------------------------------------------
-- RELATORIO 5: Sentenca envolvendo subconsulta a partir das consultas anteriores
-- Lista os eventos cuja quantidade de inscritos ativos supera a media geral
-- de inscritos ativos entre todos os eventos cadastrados (subconsulta sobre
-- a agregacao do item 3 + subconsulta correlacionada de certificados emitidos)
-- -----------------------------------------------------------------------------
SELECT
    e.cod_evento,
    e.titulo                                                             AS evento,
    e.tipo_evento,
    l.nome_local                                                         AS local,
    COUNT(i.cpf_participante) FILTER (WHERE i.status_pagamento <> 'CANCELADO') AS inscritos_ativos,
    (
        SELECT COUNT(*)
          FROM certificado cert
         WHERE cert.cod_evento = e.cod_evento
    )                                                                    AS certificados_emitidos,
    ROUND((
        SELECT AVG(sub.qtd_ativos)
          FROM (
              SELECT COUNT(i2.cpf_participante) FILTER (WHERE i2.status_pagamento <> 'CANCELADO') AS qtd_ativos
                FROM evento e2
                LEFT OUTER JOIN inscreve i2 ON i2.cod_evento = e2.cod_evento
               GROUP BY e2.cod_evento
          ) sub
    ), 2)                                                                AS media_geral_inscritos
FROM evento e
INNER JOIN local_evento l  ON l.cod_local  = e.cod_local
LEFT OUTER JOIN inscreve i ON i.cod_evento = e.cod_evento
GROUP BY e.cod_evento, e.titulo, e.tipo_evento, l.nome_local
HAVING COUNT(i.cpf_participante) FILTER (WHERE i.status_pagamento <> 'CANCELADO') > (
    SELECT AVG(sub.qtd_ativos)
      FROM (
          SELECT COUNT(i2.cpf_participante) FILTER (WHERE i2.status_pagamento <> 'CANCELADO') AS qtd_ativos
            FROM evento e2
            LEFT OUTER JOIN inscreve i2 ON i2.cod_evento = e2.cod_evento
           GROUP BY e2.cod_evento
      ) sub
)
ORDER BY inscritos_ativos DESC, certificados_emitidos DESC;
