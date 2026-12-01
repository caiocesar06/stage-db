-- =============================================================================
-- Stage DB - Etapa 5b: Os 5 Relatorios SQL Obrigatorios
-- =============================================================================

-- -----------------------------------------------------------------------------
-- RELATORIO 1: Juncao interna (INNER JOIN)
-- Programacao de atividades por evento e local
-- -----------------------------------------------------------------------------
SELECT
    e.cod_evento,
    e.titulo AS evento,
    e.tipo_evento,
    l.nome_local AS local,
    a.num_atividade,
    c.nome_atividade AS atividade_catalogo,
    a.data_atividade,
    a.sala_espaco,
    a.hora_inicio,
    a.hora_fim
FROM evento e
INNER JOIN local_evento l ON l.cod_local = e.cod_local
INNER JOIN atividade a ON a.cod_evento = e.cod_evento
INNER JOIN catalogo_atividade c ON c.cod_catalogo = a.cod_catalogo
ORDER BY e.data_inicio, a.data_atividade, a.hora_inicio;

-- -----------------------------------------------------------------------------
-- RELATORIO 2: Juncao externa (LEFT JOIN)
-- Lista eventos mesmo quando ainda nao possuem inscricoes
-- -----------------------------------------------------------------------------
SELECT
    e.cod_evento,
    e.titulo AS evento,
    e.tipo_evento,
    l.nome_local AS local,
    e.vagas_totais,
    e.valor_inscricao,
    p.nome AS participante,
    i.data_inscricao,
    i.status_pagamento
FROM evento e
INNER JOIN local_evento l ON l.cod_local = e.cod_local
LEFT JOIN inscreve i ON i.cod_evento = e.cod_evento
LEFT JOIN participante p ON p.cpf = i.cpf_participante
ORDER BY e.cod_evento, i.data_inscricao NULLS LAST;

-- -----------------------------------------------------------------------------
-- RELATORIO 3: GROUP BY com inscricoes ativas e ocupacao
-- -----------------------------------------------------------------------------
SELECT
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
ORDER BY inscritos_ativos DESC, e.cod_evento;

-- -----------------------------------------------------------------------------
-- RELATORIO 4: HAVING para eventos com pelo menos 2 inscricoes ativas
-- -----------------------------------------------------------------------------
SELECT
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
ORDER BY inscritos_ativos DESC, e.cod_evento;

-- -----------------------------------------------------------------------------
-- RELATORIO 5: Eventos acima da media de inscritos ativos
-- -----------------------------------------------------------------------------
SELECT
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
ORDER BY inscritos_ativos DESC;
