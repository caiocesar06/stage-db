-- =============================================================================
-- Stage DB - Etapa 3: Gatilhos (Triggers PL/pgSQL - 7 regras de negocio)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- GATILHO 1: Vagas do evento nao podem ultrapassar capacidade maxima do local
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_vagas_capacidade()
RETURNS TRIGGER AS $$
DECLARE
    v_capacidade INTEGER;
BEGIN
    SELECT capacidade_max INTO v_capacidade
      FROM local_evento
     WHERE cod_local = NEW.cod_local;

    IF NEW.vagas_totais > v_capacidade THEN
        RAISE EXCEPTION 'Regra de negocio violada (RN01): vagas_totais (%) excede a capacidade maxima (%) do local escolhido.',
            NEW.vagas_totais, v_capacidade;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_vagas_capacidade ON evento;
CREATE TRIGGER trg_validar_vagas_capacidade
BEFORE INSERT OR UPDATE OF vagas_totais, cod_local ON evento
FOR EACH ROW EXECUTE FUNCTION fn_validar_vagas_capacidade();

-- -----------------------------------------------------------------------------
-- GATILHO 2: Disjuncao da categoria ORGANIZADOR (nao pode ser PF e PJ ao mesmo tempo)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_disjuncao_organizador()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_TABLE_NAME = 'pessoa_fisica' THEN
        IF EXISTS (SELECT 1 FROM pessoa_juridica WHERE id_organizador = NEW.id_organizador) THEN
            RAISE EXCEPTION 'Regra de negocio violada (RN02): id_organizador % ja esta vinculado a uma Pessoa Juridica.',
                NEW.id_organizador;
        END IF;
    ELSIF TG_TABLE_NAME = 'pessoa_juridica' THEN
        IF EXISTS (SELECT 1 FROM pessoa_fisica WHERE id_organizador = NEW.id_organizador) THEN
            RAISE EXCEPTION 'Regra de negocio violada (RN02): id_organizador % ja esta vinculado a uma Pessoa Fisica.',
                NEW.id_organizador;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_disjuncao_pf ON pessoa_fisica;
CREATE TRIGGER trg_disjuncao_pf
BEFORE INSERT OR UPDATE OF id_organizador ON pessoa_fisica
FOR EACH ROW EXECUTE FUNCTION fn_validar_disjuncao_organizador();

DROP TRIGGER IF EXISTS trg_disjuncao_pj ON pessoa_juridica;
CREATE TRIGGER trg_disjuncao_pj
BEFORE INSERT OR UPDATE OF id_organizador ON pessoa_juridica
FOR EACH ROW EXECUTE FUNCTION fn_validar_disjuncao_organizador();

-- -----------------------------------------------------------------------------
-- GATILHO 3: Consistencia da especializacao disjunta de EVENTO
--            (subclasse deve coincidir com evento.tipo_evento)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_subclasse_evento()
RETURNS TRIGGER AS $$
DECLARE
    v_tipo     VARCHAR(15);
    v_esperado VARCHAR(15) := TG_ARGV[0];
BEGIN
    SELECT tipo_evento INTO v_tipo
      FROM evento
     WHERE cod_evento = NEW.cod_evento;

    IF v_tipo IS DISTINCT FROM v_esperado THEN
        RAISE EXCEPTION 'Regra de negocio violada (RN03): evento % e do tipo %, nao pode ser inserido na subclasse %.',
            NEW.cod_evento, v_tipo, v_esperado;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_sub_artistico ON evento_artistico;
CREATE TRIGGER trg_sub_artistico
BEFORE INSERT OR UPDATE ON evento_artistico
FOR EACH ROW EXECUTE FUNCTION fn_validar_subclasse_evento('ARTISTICO');

DROP TRIGGER IF EXISTS trg_sub_esportivo ON evento_esportivo;
CREATE TRIGGER trg_sub_esportivo
BEFORE INSERT OR UPDATE ON evento_esportivo
FOR EACH ROW EXECUTE FUNCTION fn_validar_subclasse_evento('ESPORTIVO');

DROP TRIGGER IF EXISTS trg_sub_academico ON evento_academico;
CREATE TRIGGER trg_sub_academico
BEFORE INSERT OR UPDATE ON evento_academico
FOR EACH ROW EXECUTE FUNCTION fn_validar_subclasse_evento('ACADEMICO');

DROP TRIGGER IF EXISTS trg_sub_outros ON evento_outros;
CREATE TRIGGER trg_sub_outros
BEFORE INSERT OR UPDATE ON evento_outros
FOR EACH ROW EXECUTE FUNCTION fn_validar_subclasse_evento('OUTROS');

-- -----------------------------------------------------------------------------
-- GATILHO 4: Data da atividade deve estar dentro do periodo do evento pai
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_data_atividade()
RETURNS TRIGGER AS $$
DECLARE
    v_inicio DATE;
    v_fim    DATE;
BEGIN
    SELECT data_inicio, data_fim INTO v_inicio, v_fim
      FROM evento
     WHERE cod_evento = NEW.cod_evento;

    IF NEW.data_atividade < v_inicio OR NEW.data_atividade > v_fim THEN
        RAISE EXCEPTION 'Regra de negocio violada (RN04): data da atividade (%) fora do periodo do evento (% a %).',
            NEW.data_atividade, v_inicio, v_fim;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_data_atividade ON atividade;
CREATE TRIGGER trg_validar_data_atividade
BEFORE INSERT OR UPDATE OF data_atividade, cod_evento ON atividade
FOR EACH ROW EXECUTE FUNCTION fn_validar_data_atividade();

-- -----------------------------------------------------------------------------
-- GATILHO 5: Validacoes na inscricao (isencao em evento gratuito, limite de vagas
--            e classificacao etaria em eventos artisticos) + atualizacao automatica
--            do atributo derivado EVENTO.total_inscritos
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_inscricao()
RETURNS TRIGGER AS $$
DECLARE
    v_evento       RECORD;
    v_classif      INTEGER;
    v_dt_nasc      DATE;
    v_idade        INTEGER;
    v_ativos_atual INTEGER;
BEGIN
    SELECT cod_evento, data_inicio, vagas_totais, valor_inscricao, tipo_evento
      INTO v_evento
      FROM evento
     WHERE cod_evento = NEW.cod_evento;

    -- Evento gratuito define automaticamente status_pagamento = 'ISENTO' (exceto cancelamento)
    IF v_evento.valor_inscricao = 0 AND NEW.status_pagamento <> 'CANCELADO' THEN
        NEW.status_pagamento := 'ISENTO';
    END IF;

    -- Checagem de lotacao quando a inscricao esta ativa (nao cancelada)
    IF NEW.status_pagamento <> 'CANCELADO' THEN
        SELECT COUNT(*) INTO v_ativos_atual
          FROM inscreve
         WHERE cod_evento = NEW.cod_evento
           AND status_pagamento <> 'CANCELADO'
           AND NOT (TG_OP = 'UPDATE' AND cpf_participante = OLD.cpf_participante);

        IF v_ativos_atual >= v_evento.vagas_totais THEN
            RAISE EXCEPTION 'Regra de negocio violada (RN05): evento % atingiu o limite de % vagas.',
                NEW.cod_evento, v_evento.vagas_totais;
        END IF;

        -- Checagem de classificacao etaria para eventos artisticos
        IF v_evento.tipo_evento = 'ARTISTICO' THEN
            SELECT classificacao_etaria INTO v_classif
              FROM evento_artistico
             WHERE cod_evento = NEW.cod_evento;

            IF v_classif IS NOT NULL AND v_classif > 0 THEN
                SELECT data_nascimento INTO v_dt_nasc
                  FROM participante
                 WHERE cpf = NEW.cpf_participante;

                v_idade := EXTRACT(YEAR FROM AGE(v_evento.data_inicio, v_dt_nasc));
                IF v_idade < v_classif THEN
                    RAISE EXCEPTION 'Regra de negocio violada (RN06): participante com % anos nao atende a classificacao etaria minima de % anos do evento artistico %.',
                        v_idade, v_classif, NEW.cod_evento;
                END IF;
            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_inscricao ON inscreve;
CREATE TRIGGER trg_validar_inscricao
BEFORE INSERT OR UPDATE ON inscreve
FOR EACH ROW EXECUTE FUNCTION fn_validar_inscricao();

CREATE OR REPLACE FUNCTION fn_atualizar_total_inscritos()
RETURNS TRIGGER AS $$
DECLARE
    v_cod INTEGER;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_cod := OLD.cod_evento;
    ELSE
        v_cod := NEW.cod_evento;
    END IF;

    UPDATE evento
       SET total_inscritos = (
           SELECT COUNT(*)
             FROM inscreve
            WHERE cod_evento = v_cod
              AND status_pagamento <> 'CANCELADO'
       )
     WHERE cod_evento = v_cod;

    -- Se houve troca de evento em um UPDATE, recalcula o evento antigo tambem
    IF TG_OP = 'UPDATE' AND OLD.cod_evento <> NEW.cod_evento THEN
        UPDATE evento
           SET total_inscritos = (
               SELECT COUNT(*)
                 FROM inscreve
                WHERE cod_evento = OLD.cod_evento
                  AND status_pagamento <> 'CANCELADO'
           )
         WHERE cod_evento = OLD.cod_evento;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_atualizar_total_inscritos ON inscreve;
CREATE TRIGGER trg_atualizar_total_inscritos
AFTER INSERT OR UPDATE OR DELETE ON inscreve
FOR EACH ROW EXECUTE FUNCTION fn_atualizar_total_inscritos();

-- -----------------------------------------------------------------------------
-- GATILHO 6: Participacao em atividade exige inscricao previa confirmada no evento
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_participacao()
RETURNS TRIGGER AS $$
DECLARE
    v_status VARCHAR(15);
BEGIN
    SELECT status_pagamento INTO v_status
      FROM inscreve
     WHERE cod_evento = NEW.cod_evento
       AND cpf_participante = NEW.cpf_participante;

    IF v_status IS NULL THEN
        RAISE EXCEPTION 'Regra de negocio violada (RN07): participante % nao possui inscricao previa no evento %.',
            NEW.cpf_participante, NEW.cod_evento;
    END IF;

    IF v_status NOT IN ('PAGO', 'ISENTO') THEN
        RAISE EXCEPTION 'Regra de negocio violada (RN07): inscricao do participante % no evento % esta com status %, exigindo PAGO ou ISENTO para participar da atividade.',
            NEW.cpf_participante, NEW.cod_evento, v_status;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_participacao ON participa;
CREATE TRIGGER trg_validar_participacao
BEFORE INSERT OR UPDATE ON participa
FOR EACH ROW EXECUTE FUNCTION fn_validar_participacao();

-- -----------------------------------------------------------------------------
-- GATILHO 7: Emissao de certificado exige presenca confirmada ('S') em PARTICIPA
--            (a existencia da participacao e unicidade 1:1 ja sao garantidas pela PK/FK)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_certificado()
RETURNS TRIGGER AS $$
DECLARE
    v_presenca CHAR(1);
BEGIN
    SELECT presenca INTO v_presenca
      FROM participa
     WHERE cod_evento = NEW.cod_evento
       AND num_atividade = NEW.num_atividade
       AND cpf_participante = NEW.cpf_participante;

    IF v_presenca IS DISTINCT FROM 'S' THEN
        RAISE EXCEPTION 'Regra de negocio violada (RN08): certificado bloqueado - participante % nao possui presenca confirmada na atividade % do evento %.',
            NEW.cpf_participante, NEW.num_atividade, NEW.cod_evento;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_certificado ON certificado;
CREATE TRIGGER trg_validar_certificado
BEFORE INSERT OR UPDATE ON certificado
FOR EACH ROW EXECUTE FUNCTION fn_validar_certificado();
