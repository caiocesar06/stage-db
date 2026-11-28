-- =============================================================================
-- Stage DB - Etapa 3: DDL (Modelo de Dados Relacional - PostgreSQL 17)
-- Mapeamento integral do DER (StageDB_DER.dia) segundo Elmasri & Navathe (Cap. 9)
-- =============================================================================

-- Limpeza segura em ordem inversa de dependencias (opcional para recriacao)
DROP TABLE IF EXISTS certificado CASCADE;
DROP TABLE IF EXISTS participa CASCADE;
DROP TABLE IF EXISTS inscreve CASCADE;
DROP TABLE IF EXISTS participante CASCADE;
DROP TABLE IF EXISTS atividade CASCADE;
DROP TABLE IF EXISTS catalogo_atividade CASCADE;
DROP TABLE IF EXISTS evento_outros CASCADE;
DROP TABLE IF EXISTS evento_academico CASCADE;
DROP TABLE IF EXISTS evento_esportivo CASCADE;
DROP TABLE IF EXISTS evento_artistico CASCADE;
DROP TABLE IF EXISTS evento CASCADE;
DROP TABLE IF EXISTS local_evento CASCADE;
DROP TABLE IF EXISTS pessoa_juridica CASCADE;
DROP TABLE IF EXISTS pessoa_fisica CASCADE;
DROP TABLE IF EXISTS organizador CASCADE;

-- -----------------------------------------------------------------------------
-- 1. CATEGORIA / TIPO UNIAO: ORGANIZADOR = PESSOA_FISICA U PESSOA_JURIDICA
--    (Cap. 9, Etapa 9 - chave substituta id_organizador)
-- -----------------------------------------------------------------------------
CREATE TABLE organizador (
    id_organizador SERIAL PRIMARY KEY,
    email          VARCHAR(120) NOT NULL UNIQUE,
    telefone       VARCHAR(20)  NOT NULL
);

CREATE TABLE pessoa_fisica (
    cpf            CHAR(11)     PRIMARY KEY,
    nome           VARCHAR(120) NOT NULL,
    id_organizador INTEGER      NOT NULL UNIQUE,
    CONSTRAINT chk_pf_cpf CHECK (cpf ~ '^[0-9]{11}$'),
    CONSTRAINT fk_pf_organizador
        FOREIGN KEY (id_organizador)
        REFERENCES organizador(id_organizador)
        ON DELETE CASCADE
);

CREATE TABLE pessoa_juridica (
    cnpj           CHAR(14)     PRIMARY KEY,
    razao_social   VARCHAR(150) NOT NULL,
    id_organizador INTEGER      NOT NULL UNIQUE,
    CONSTRAINT chk_pj_cnpj CHECK (cnpj ~ '^[0-9]{14}$'),
    CONSTRAINT fk_pj_organizador
        FOREIGN KEY (id_organizador)
        REFERENCES organizador(id_organizador)
        ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- 2. ENTIDADE REGULAR: LOCAL_EVENTO (Etapa 1 - composto Endereco achatado)
-- -----------------------------------------------------------------------------
CREATE TABLE local_evento (
    cod_local      SERIAL       PRIMARY KEY,
    nome_local     VARCHAR(120) NOT NULL,
    capacidade_max INTEGER      NOT NULL,
    rua            VARCHAR(120) NOT NULL,
    numero         VARCHAR(15)  NOT NULL,
    bairro         VARCHAR(80)  NOT NULL,
    cidade         VARCHAR(80)  NOT NULL,
    CONSTRAINT chk_local_capacidade CHECK (capacidade_max > 0)
);

-- -----------------------------------------------------------------------------
-- 3. SUPERCLASSE: EVENTO (Etapas 1 e 5 - FKs de PROMOVE e SEDIA)
-- -----------------------------------------------------------------------------
CREATE TABLE evento (
    cod_evento      SERIAL        PRIMARY KEY,
    titulo          VARCHAR(150)  NOT NULL,
    data_inicio     DATE          NOT NULL,
    data_fim        DATE          NOT NULL,
    vagas_totais    INTEGER       NOT NULL,
    valor_inscricao NUMERIC(10,2) NOT NULL DEFAULT 0.00,
    tipo_evento     VARCHAR(15)   NOT NULL,
    total_inscritos INTEGER       NOT NULL DEFAULT 0,
    id_organizador  INTEGER       NOT NULL,
    cod_local       INTEGER       NOT NULL,
    CONSTRAINT chk_evento_datas           CHECK (data_fim >= data_inicio),
    CONSTRAINT chk_evento_vagas           CHECK (vagas_totais > 0),
    CONSTRAINT chk_evento_valor           CHECK (valor_inscricao >= 0),
    CONSTRAINT chk_evento_tipo            CHECK (tipo_evento IN ('ARTISTICO', 'ESPORTIVO', 'ACADEMICO', 'OUTROS')),
    CONSTRAINT chk_evento_total_inscritos CHECK (total_inscritos >= 0 AND total_inscritos <= vagas_totais),
    CONSTRAINT fk_evento_organizador
        FOREIGN KEY (id_organizador)
        REFERENCES organizador(id_organizador)
        ON DELETE RESTRICT,
    CONSTRAINT fk_evento_local
        FOREIGN KEY (cod_local)
        REFERENCES local_evento(cod_local)
        ON DELETE RESTRICT
);

-- -----------------------------------------------------------------------------
-- 4. SUBCLASSES DISJUNTAS E TOTAIS DE EVENTO (Etapa 8 - Opcao 1)
-- -----------------------------------------------------------------------------
CREATE TABLE evento_artistico (
    cod_evento           INTEGER     PRIMARY KEY,
    classificacao_etaria INTEGER     NOT NULL,
    genero_artistico     VARCHAR(60) NOT NULL,
    CONSTRAINT chk_art_classificacao CHECK (classificacao_etaria IN (0, 10, 12, 14, 16, 18)),
    CONSTRAINT fk_art_evento
        FOREIGN KEY (cod_evento)
        REFERENCES evento(cod_evento)
        ON DELETE CASCADE
);

CREATE TABLE evento_esportivo (
    cod_evento INTEGER     PRIMARY KEY,
    modalidade VARCHAR(60) NOT NULL,
    categoria  VARCHAR(60) NOT NULL,
    CONSTRAINT fk_esp_evento
        FOREIGN KEY (cod_evento)
        REFERENCES evento(cod_evento)
        ON DELETE CASCADE
);

CREATE TABLE evento_academico (
    cod_evento        INTEGER     PRIMARY KEY,
    area_conhecimento VARCHAR(80) NOT NULL,
    carga_horaria     INTEGER     NOT NULL,
    CONSTRAINT chk_aca_carga CHECK (carga_horaria > 0),
    CONSTRAINT fk_aca_evento
        FOREIGN KEY (cod_evento)
        REFERENCES evento(cod_evento)
        ON DELETE CASCADE
);

CREATE TABLE evento_outros (
    cod_evento     INTEGER      PRIMARY KEY,
    descricao_tipo VARCHAR(150) NOT NULL,
    CONSTRAINT fk_out_evento
        FOREIGN KEY (cod_evento)
        REFERENCES evento(cod_evento)
        ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- 5. CATALOGO DE ATIVIDADES E ENTIDADE FRACA ATIVIDADE (Etapas 1, 3 e 5)
-- -----------------------------------------------------------------------------
CREATE TABLE catalogo_atividade (
    cod_catalogo   SERIAL       PRIMARY KEY,
    nome_atividade VARCHAR(120) NOT NULL UNIQUE,
    descricao      VARCHAR(255) NOT NULL
);

CREATE TABLE atividade (
    cod_evento     INTEGER     NOT NULL,
    num_atividade  INTEGER     NOT NULL,
    data_atividade DATE        NOT NULL,
    sala_espaco    VARCHAR(80) NOT NULL,
    hora_inicio    TIME        NOT NULL,
    hora_fim       TIME        NOT NULL,
    cod_catalogo   INTEGER     NOT NULL,
    CONSTRAINT pk_atividade PRIMARY KEY (cod_evento, num_atividade),
    CONSTRAINT chk_ativ_num     CHECK (num_atividade > 0),
    CONSTRAINT chk_ativ_horario CHECK (hora_fim > hora_inicio),
    CONSTRAINT fk_ativ_evento
        FOREIGN KEY (cod_evento)
        REFERENCES evento(cod_evento)
        ON DELETE CASCADE,
    CONSTRAINT fk_ativ_catalogo
        FOREIGN KEY (cod_catalogo)
        REFERENCES catalogo_atividade(cod_catalogo)
        ON DELETE RESTRICT
);

-- -----------------------------------------------------------------------------
-- 6. PARTICIPANTE, INSCRICAO (N:M) E AGREGACAO PARTICIPA (N:M) (Etapas 1 e 6)
-- -----------------------------------------------------------------------------
CREATE TABLE participante (
    cpf             CHAR(11)     PRIMARY KEY,
    nome            VARCHAR(120) NOT NULL,
    email           VARCHAR(120) NOT NULL UNIQUE,
    data_nascimento DATE         NOT NULL,
    CONSTRAINT chk_part_cpf CHECK (cpf ~ '^[0-9]{11}$')
);

CREATE TABLE inscreve (
    cod_evento       INTEGER     NOT NULL,
    cpf_participante CHAR(11)    NOT NULL,
    data_inscricao   DATE        NOT NULL DEFAULT CURRENT_DATE,
    status_pagamento VARCHAR(15) NOT NULL,
    CONSTRAINT pk_inscreve PRIMARY KEY (cod_evento, cpf_participante),
    CONSTRAINT chk_inscreve_status
        CHECK (status_pagamento IN ('PENDENTE', 'PAGO', 'ISENTO', 'CANCELADO')),
    CONSTRAINT fk_inscreve_evento
        FOREIGN KEY (cod_evento)
        REFERENCES evento(cod_evento)
        ON DELETE CASCADE,
    CONSTRAINT fk_inscreve_participante
        FOREIGN KEY (cpf_participante)
        REFERENCES participante(cpf)
        ON DELETE CASCADE
);

CREATE TABLE participa (
    cod_evento       INTEGER     NOT NULL,
    num_atividade    INTEGER     NOT NULL,
    cpf_participante CHAR(11)    NOT NULL,
    papel            VARCHAR(20) NOT NULL,
    presenca         CHAR(1)     NOT NULL DEFAULT 'N',
    CONSTRAINT pk_participa PRIMARY KEY (cod_evento, num_atividade, cpf_participante),
    CONSTRAINT chk_part_papel
        CHECK (papel IN ('OUVINTE', 'PALESTRANTE', 'MEDIADOR', 'COMPETIDOR', 'ARTISTA')),
    CONSTRAINT chk_part_presenca CHECK (presenca IN ('S', 'N')),
    CONSTRAINT fk_participa_atividade
        FOREIGN KEY (cod_evento, num_atividade)
        REFERENCES atividade(cod_evento, num_atividade)
        ON DELETE CASCADE,
    CONSTRAINT fk_participa_participante
        FOREIGN KEY (cpf_participante)
        REFERENCES participante(cpf)
        ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- 7. ENTIDADE FRACA CERTIFICADO DEPENDENTE DA AGREGACAO PARTICIPA (Etapas 3 e 4)
--    PK = FK composta garante estruturalmente:
--    (a) so existe certificado se houver participacao previa em PARTICIPA;
--    (b) no maximo 1 certificado por participante na mesma atividade.
-- -----------------------------------------------------------------------------
CREATE TABLE certificado (
    cod_evento       INTEGER      NOT NULL,
    num_atividade    INTEGER      NOT NULL,
    cpf_participante CHAR(11)     NOT NULL,
    cod_validacao    VARCHAR(32)  NOT NULL UNIQUE,
    data_emissao     DATE         NOT NULL DEFAULT CURRENT_DATE,
    carga_horaria    NUMERIC(5,2) NOT NULL,
    CONSTRAINT pk_certificado PRIMARY KEY (cod_evento, num_atividade, cpf_participante),
    CONSTRAINT chk_cert_carga CHECK (carga_horaria > 0),
    CONSTRAINT fk_cert_participa
        FOREIGN KEY (cod_evento, num_atividade, cpf_participante)
        REFERENCES participa(cod_evento, num_atividade, cpf_participante)
        ON DELETE CASCADE
);
