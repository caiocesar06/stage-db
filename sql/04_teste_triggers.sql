-- =============================================================================
-- Stage DB - Etapa 3/4: Bateria de Testes dos 7 Gatilhos e Restricoes DDL
-- Executa cada violacao controlada dentro de bloco DO..EXCEPTION para capturar
-- as mensagens reais dos gatilhos sem corromper o banco povoado.
-- =============================================================================

SELECT '=== CONTAGEM DE REGISTROS NAS 15 TABELAS ===' AS secao;

SELECT tabela, total FROM (
    SELECT 'organizador'        AS tabela, COUNT(*) AS total FROM organizador
    UNION ALL SELECT 'pessoa_fisica',      COUNT(*) FROM pessoa_fisica
    UNION ALL SELECT 'pessoa_juridica',    COUNT(*) FROM pessoa_juridica
    UNION ALL SELECT 'local_evento',       COUNT(*) FROM local_evento
    UNION ALL SELECT 'evento',             COUNT(*) FROM evento
    UNION ALL SELECT 'evento_artistico',   COUNT(*) FROM evento_artistico
    UNION ALL SELECT 'evento_esportivo',   COUNT(*) FROM evento_esportivo
    UNION ALL SELECT 'evento_academico',   COUNT(*) FROM evento_academico
    UNION ALL SELECT 'evento_outros',      COUNT(*) FROM evento_outros
    UNION ALL SELECT 'catalogo_atividade', COUNT(*) FROM catalogo_atividade
    UNION ALL SELECT 'atividade',          COUNT(*) FROM atividade
    UNION ALL SELECT 'participante',       COUNT(*) FROM participante
    UNION ALL SELECT 'inscreve',           COUNT(*) FROM inscreve
    UNION ALL SELECT 'participa',          COUNT(*) FROM participa
    UNION ALL SELECT 'certificado',        COUNT(*) FROM certificado
) t ORDER BY tabela;

-- Testes dos 7 gatilhos (todos devem ser BLOQUEADOS com mensagem clara):
DO $$
DECLARE
    v_msg TEXT;
BEGIN
    -- Teste 1 (Gatilho 1): vagas_totais > capacidade_max do local 5 (300)
    BEGIN
        INSERT INTO evento (titulo, data_inicio, data_fim, vagas_totais, valor_inscricao, tipo_evento, id_organizador, cod_local)
        VALUES ('Evento Lotacao Invalida', '2026-11-20', '2026-11-21', 999, 50.00, 'OUTROS', 1, 5);
        RAISE NOTICE '[FALHA] Teste 1 deveria ter bloqueado!';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE '[OK - Gatilho 1] %', v_msg;
    END;

    -- Teste 2 (Gatilho 2): mesmo id_organizador=1 (ja e PF) em pessoa_juridica
    BEGIN
        INSERT INTO pessoa_juridica (cnpj, razao_social, id_organizador)
        VALUES ('99887766000199', 'Empresa Duplicada Ltda', 1);
        RAISE NOTICE '[FALHA] Teste 2 deveria ter bloqueado!';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE '[OK - Gatilho 2] %', v_msg;
    END;

    -- Teste 3 (Gatilho 3): evento 11 (ACADEMICO) inserido em evento_esportivo
    BEGIN
        INSERT INTO evento_esportivo (cod_evento, modalidade, categoria)
        VALUES (11, 'Basquete', 'Amador');
        RAISE NOTICE '[FALHA] Teste 3 deveria ter bloqueado!';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE '[OK - Gatilho 3] %', v_msg;
    END;

    -- Teste 4 (Gatilho 4): atividade com data fora do periodo do evento 11 (10/08 a 12/08)
    BEGIN
        INSERT INTO atividade (cod_evento, num_atividade, data_atividade, sala_espaco, hora_inicio, hora_fim, cod_catalogo)
        VALUES (11, 99, '2026-08-25', 'Auditorio A', '10:00', '12:00', 1);
        RAISE NOTICE '[FALHA] Teste 4 deveria ter bloqueado!';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE '[OK - Gatilho 4] %', v_msg;
    END;

    -- Teste 5 (Gatilho 5): menor de 18 anos (Sofia, nasc. 2010) em evento artistico 18+ (evento 3)
    BEGIN
        INSERT INTO inscreve (cod_evento, cpf_participante, status_pagamento)
        VALUES (3, '10020030010', 'PAGO');
        RAISE NOTICE '[FALHA] Teste 5 deveria ter bloqueado!';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE '[OK - Gatilho 5] %', v_msg;
    END;

    -- Teste 6 (Gatilho 6): participante com pagamento PENDENTE (10020030007 no evento 11) tentando entrar em atividade
    BEGIN
        INSERT INTO participa (cod_evento, num_atividade, cpf_participante, papel, presenca)
        VALUES (11, 1, '10020030007', 'OUVINTE', 'S');
        RAISE NOTICE '[FALHA] Teste 6 deveria ter bloqueado!';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE '[OK - Gatilho 6] %', v_msg;
    END;

    -- Teste 7 (Gatilho 7): certificado para participante com presenca = 'N' (10020030003 na atividade 2 do evento 11)
    BEGIN
        INSERT INTO certificado (cod_evento, num_atividade, cpf_participante, cod_validacao, carga_horaria)
        VALUES (11, 2, '10020030003', 'STG-2026-9999-FAIL', 4.00);
        RAISE NOTICE '[FALHA] Teste 7 deveria ter bloqueado!';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
        RAISE NOTICE '[OK - Gatilho 7] %', v_msg;
    END;
END $$;
