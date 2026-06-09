-- ============================================================
-- AGROSAT - PROJETO COMPLETO
-- FIAP GLOBAL SOLUTION 2026/1
-- ============================================================
-- CONTEUDO:
--   01. DROPS (tabelas, sequences, procedures, functions,
--              triggers, packages)
--   02. SEQUENCES
--   03. TABELAS (DDL)
--   04. INDICES
--   05. INSERTS (DML) - 80+ registros
--   06. BLOCOS ANONIMOS (6 blocos com excecoes)
--   07. CURSORES EXPLICITOS (4 cursores)
--   08. PROCEDURES E FUNCTIONS
--   09. TRIGGERS
--   10. PACKAGE
--   11. RELATORIOS SQL COM JOIN (5 relatorios)
-- ============================================================

SET SERVEROUTPUT ON;
SET FEEDBACK ON;

PROMPT ===================================================
PROMPT INICIANDO INSTALACAO DO AGROSAT
PROMPT ===================================================

-- ============================================================
-- 01. DROPS
-- ============================================================

PROMPT >>> Removendo objetos existentes...

BEGIN
    BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER TRG_ALERTA_AUDIT';        EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER TRG_LEITURA_ALERTA_AUTO'; EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER TRG_USUARIO_UPPER';       EXCEPTION WHEN OTHERS THEN NULL; END;
END;
/

BEGIN
    BEGIN EXECUTE IMMEDIATE 'DROP PACKAGE PKG_AGROSAT';             EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP PACKAGE BODY PKG_AGROSAT';        EXCEPTION WHEN OTHERS THEN NULL; END;
END;
/

BEGIN
    BEGIN EXECUTE IMMEDIATE 'DROP PROCEDURE PRC_GERAR_RECOMENDACAO';  EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP PROCEDURE PRC_RESOLVER_ALERTAS';    EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP FUNCTION  FNC_CLASSIFICAR_NDVI';    EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP FUNCTION  FNC_TOTAL_AREA_PRODUTOR'; EXCEPTION WHEN OTHERS THEN NULL; END;
END;
/

BEGIN
    BEGIN EXECUTE IMMEDIATE 'DROP TABLE TB_LEITURA_SENSOR      CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP TABLE TB_RECOMENDACAO        CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP TABLE TB_ALERTA              CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP TABLE TB_LEITURA_SATELITAL   CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP TABLE TB_PROPRIEDADE         CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP TABLE TB_PRODUTOR            CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP TABLE TB_COOPERATIVA         CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP TABLE TB_USUARIO             CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
END;
/

BEGIN
    BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SQ_USUARIO';           EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SQ_PRODUTOR';          EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SQ_COOPERATIVA';       EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SQ_PROPRIEDADE';       EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SQ_LEITURA_SATELITAL'; EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SQ_ALERTA';            EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SQ_RECOMENDACAO';      EXCEPTION WHEN OTHERS THEN NULL; END;
    BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SQ_LEITURA_SENSOR';    EXCEPTION WHEN OTHERS THEN NULL; END;
END;
/

-- ============================================================
-- 02. SEQUENCES
-- ============================================================

PROMPT >>> Criando sequences...

CREATE SEQUENCE SQ_USUARIO           START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SQ_PRODUTOR          START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SQ_COOPERATIVA       START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SQ_PROPRIEDADE       START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SQ_LEITURA_SATELITAL START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SQ_ALERTA            START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SQ_RECOMENDACAO      START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SQ_LEITURA_SENSOR    START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

-- ============================================================
-- 03. TABELAS (DDL)
-- ============================================================

PROMPT >>> Criando tabelas...

CREATE TABLE TB_USUARIO (
    id_usuario     NUMBER          PRIMARY KEY,
    nm_usuario     VARCHAR2(100)   NOT NULL,
    ds_email       VARCHAR2(150)   NOT NULL UNIQUE,
    ds_senha       VARCHAR2(255)   NOT NULL,
    nr_telefone    VARCHAR2(20),
    tp_perfil      VARCHAR2(20)    NOT NULL,
    dt_cadastro    DATE            DEFAULT SYSDATE,
    CONSTRAINT CK_USUARIO_PERFIL CHECK (tp_perfil IN ('ADMIN', 'PRODUTOR', 'AGRONOMO', 'COOPERATIVA'))
);

CREATE TABLE TB_COOPERATIVA (
    id_cooperativa NUMBER          PRIMARY KEY,
    nm_cooperativa VARCHAR2(150)   NOT NULL,
    nr_cnpj        VARCHAR2(18)    NOT NULL UNIQUE,
    ds_regiao      VARCHAR2(100),
    ds_estado      VARCHAR2(2),
    nr_telefone    VARCHAR2(20),
    ds_email       VARCHAR2(150),
    dt_cadastro    DATE            DEFAULT SYSDATE
);

CREATE TABLE TB_PRODUTOR (
    id_produtor    NUMBER          PRIMARY KEY,
    id_usuario     NUMBER          NOT NULL UNIQUE,
    nr_cpf         VARCHAR2(14)    NOT NULL UNIQUE,
    dt_nascimento  DATE,
    ds_logradouro  VARCHAR2(200),
    nr_numero      VARCHAR2(10),
    ds_bairro      VARCHAR2(100),
    ds_cidade      VARCHAR2(100),
    ds_estado      VARCHAR2(2),
    nr_cep         VARCHAR2(9),
    CONSTRAINT FK_PRODUTOR_USUARIO FOREIGN KEY (id_usuario) REFERENCES TB_USUARIO(id_usuario)
);

CREATE TABLE TB_PROPRIEDADE (
    id_propriedade  NUMBER          PRIMARY KEY,
    nm_propriedade  VARCHAR2(150)   NOT NULL,
    nr_area_ha      NUMBER(10,2)    NOT NULL,
    tp_cultura      VARCHAR2(20)    NOT NULL,
    nr_latitude     NUMBER(10,6)    NOT NULL,
    nr_longitude    NUMBER(10,6)    NOT NULL,
    tp_status       VARCHAR2(10)    DEFAULT 'ATIVA',
    id_produtor     NUMBER          NOT NULL,
    id_cooperativa  NUMBER,
    dt_cadastro     DATE            DEFAULT SYSDATE,
    CONSTRAINT FK_PROP_PRODUTOR     FOREIGN KEY (id_produtor)    REFERENCES TB_PRODUTOR(id_produtor),
    CONSTRAINT FK_PROP_COOPERATIVA  FOREIGN KEY (id_cooperativa) REFERENCES TB_COOPERATIVA(id_cooperativa),
    CONSTRAINT CK_PROP_CULTURA CHECK (tp_cultura IN ('SOJA','MILHO','CAFE','CANA','ALGODAO','TRIGO','OUTROS')),
    CONSTRAINT CK_PROP_STATUS  CHECK (tp_status  IN ('ATIVA','INATIVA'))
);

CREATE TABLE TB_LEITURA_SATELITAL (
    id_leitura       NUMBER          PRIMARY KEY,
    id_propriedade   NUMBER          NOT NULL,
    dt_leitura       DATE            NOT NULL,
    nr_ndvi          NUMBER(5,4),
    nr_umidade_solo  NUMBER(5,2),
    nr_precipitacao  NUMBER(8,2),
    nr_temp_max      NUMBER(5,2),
    nr_temp_min      NUMBER(5,2),
    tp_fonte         VARCHAR2(20),
    dt_criacao       DATE            DEFAULT SYSDATE,
    CONSTRAINT FK_LEITURA_PROP  FOREIGN KEY (id_propriedade) REFERENCES TB_PROPRIEDADE(id_propriedade),
    CONSTRAINT CK_LEITURA_FONTE CHECK (tp_fonte IN ('NASA_POWER','SENTINEL','OPEN_METEO')),
    CONSTRAINT CK_LEITURA_NDVI  CHECK (nr_ndvi BETWEEN -1 AND 1)
);

CREATE TABLE TB_ALERTA (
    id_alerta        NUMBER          PRIMARY KEY,
    id_propriedade   NUMBER          NOT NULL,
    id_leitura       NUMBER,
    tp_alerta        VARCHAR2(20)    NOT NULL,
    tp_nivel         VARCHAR2(10)    NOT NULL,
    ds_alerta        VARCHAR2(500)   NOT NULL,
    dt_alerta        DATE            DEFAULT SYSDATE,
    fl_resolvido     NUMBER(1)       DEFAULT 0,
    dt_resolucao     DATE,
    CONSTRAINT FK_ALERTA_PROP    FOREIGN KEY (id_propriedade) REFERENCES TB_PROPRIEDADE(id_propriedade),
    CONSTRAINT FK_ALERTA_LEITURA FOREIGN KEY (id_leitura)     REFERENCES TB_LEITURA_SATELITAL(id_leitura),
    CONSTRAINT CK_ALERTA_TIPO      CHECK (tp_alerta    IN ('STRESS_HIDRICO','RISCO_SECA','RISCO_GEADA','RISCO_PRAGA','NDVI_BAIXO')),
    CONSTRAINT CK_ALERTA_NIVEL     CHECK (tp_nivel     IN ('ATENCAO','CRITICO')),
    CONSTRAINT CK_ALERTA_RESOLVIDO CHECK (fl_resolvido IN (0,1))
);

CREATE TABLE TB_RECOMENDACAO (
    id_recomendacao  NUMBER          PRIMARY KEY,
    id_propriedade   NUMBER          NOT NULL,
    id_alerta        NUMBER,
    ds_recomendacao  VARCHAR2(500)   NOT NULL,
    ds_acao          VARCHAR2(300)   NOT NULL,
    dt_gerada        DATE            DEFAULT SYSDATE,
    dt_lida          DATE,
    fl_lida          NUMBER(1)       DEFAULT 0,
    CONSTRAINT FK_RECOM_PROP   FOREIGN KEY (id_propriedade) REFERENCES TB_PROPRIEDADE(id_propriedade),
    CONSTRAINT FK_RECOM_ALERTA FOREIGN KEY (id_alerta)      REFERENCES TB_ALERTA(id_alerta),
    CONSTRAINT CK_RECOM_LIDA   CHECK (fl_lida IN (0,1))
);

CREATE TABLE TB_LEITURA_SENSOR (
    id_sensor        NUMBER          PRIMARY KEY,
    id_propriedade   NUMBER          NOT NULL,
    dt_leitura       DATE            DEFAULT SYSDATE,
    nr_temp_ar       NUMBER(5,2),
    nr_umidade_ar    NUMBER(5,2),
    nr_umidade_solo  NUMBER(5,2),
    nr_luminosidade  NUMBER(8,2),
    ds_fonte         VARCHAR2(50),
    CONSTRAINT FK_SENSOR_PROP FOREIGN KEY (id_propriedade) REFERENCES TB_PROPRIEDADE(id_propriedade)
);

-- ============================================================
-- 04. INDICES
-- ============================================================

PROMPT >>> Criando indices...

CREATE INDEX idx_propriedade_produtor    ON TB_PROPRIEDADE       (id_produtor);
CREATE INDEX idx_leitura_propriedade     ON TB_LEITURA_SATELITAL (id_propriedade);
CREATE INDEX idx_alerta_propriedade      ON TB_ALERTA            (id_propriedade);
CREATE INDEX idx_leitura_data            ON TB_LEITURA_SATELITAL (dt_leitura);
CREATE INDEX idx_alerta_resolvido        ON TB_ALERTA            (fl_resolvido);
CREATE INDEX idx_recomendacao_prop_lida  ON TB_RECOMENDACAO      (id_propriedade, fl_lida);
CREATE INDEX idx_sensor_propriedade      ON TB_LEITURA_SENSOR    (id_propriedade);
CREATE INDEX idx_alerta_tipo_nivel       ON TB_ALERTA            (tp_alerta, tp_nivel);

-- ============================================================
-- 05. INSERTS (DML) - 80+ registros
-- ============================================================

PROMPT >>> Inserindo dados de teste...

-- TB_USUARIO (10 registros)
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Joao Silva',         'joao.silva@email.com',         'senha123', '(66) 99999-0001', 'PRODUTOR',    SYSDATE);
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Maria Santos',       'maria.santos@email.com',       'senha123', '(66) 99999-0002', 'PRODUTOR',    SYSDATE);
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Carlos Oliveira',    'carlos.oliveira@email.com',    'senha123', '(67) 99999-0003', 'PRODUTOR',    SYSDATE);
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Ana Pereira',        'ana.pereira@email.com',        'senha123', '(62) 99999-0004', 'PRODUTOR',    SYSDATE);
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Roberto Almeida',    'roberto.almeida@email.com',    'senha123', '(14) 99999-0005', 'PRODUTOR',    SYSDATE);
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Fernanda Lima',      'fernanda.lima@email.com',      'senha123', '(11) 99999-0006', 'PRODUTOR',    SYSDATE);
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Ricardo Souza',      'ricardo.souza@email.com',      'senha123', '(31) 99999-0007', 'PRODUTOR',    SYSDATE);
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Patricia Costa',     'patricia.costa@email.com',     'senha123', '(71) 99999-0008', 'PRODUTOR',    SYSDATE);
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Admin Sistema',      'admin@agrosat.com',            'admin123', '(11) 99999-0009', 'ADMIN',       SYSDATE);
INSERT INTO TB_USUARIO VALUES (SQ_USUARIO.NEXTVAL, 'Cooperativa Central','contato@coopcentral.com',      'senha123', '(65) 99999-0010', 'COOPERATIVA', SYSDATE);

-- TB_COOPERATIVA (3 registros)
INSERT INTO TB_COOPERATIVA VALUES (SQ_COOPERATIVA.NEXTVAL, 'Coopercana',  '12.345.678/0001-90', 'Centro-Oeste', 'MT', '(65) 3333-1111', 'contato@coopercana.com.br',  SYSDATE);
INSERT INTO TB_COOPERATIVA VALUES (SQ_COOPERATIVA.NEXTVAL, 'Coopermilho', '23.456.789/0001-81', 'Sul',          'PR', '(42) 3333-2222', 'contato@coopermilho.com.br', SYSDATE);
INSERT INTO TB_COOPERATIVA VALUES (SQ_COOPERATIVA.NEXTVAL, 'Coopercafe',  '34.567.890/0001-72', 'Sudeste',      'MG', '(35) 3333-3333', 'contato@coopercafe.com.br',  SYSDATE);

-- TB_PRODUTOR (8 registros)
INSERT INTO TB_PRODUTOR VALUES (SQ_PRODUTOR.NEXTVAL, 1, '111.222.333-44', TO_DATE('15/03/1975','DD/MM/YYYY'), 'Fazenda Boa Esperanca', 'S/N', 'Zona Rural', 'Lucas do Rio Verde', 'MT', '78455-000');
INSERT INTO TB_PRODUTOR VALUES (SQ_PRODUTOR.NEXTVAL, 2, '222.333.444-55', TO_DATE('22/07/1980','DD/MM/YYYY'), 'Fazenda Santa Luzia',   '100', 'Zona Rural', 'Sorriso',            'MT', '78890-000');
INSERT INTO TB_PRODUTOR VALUES (SQ_PRODUTOR.NEXTVAL, 3, '333.444.555-66', TO_DATE('10/11/1972','DD/MM/YYYY'), 'Fazenda Sao Joao',      '50',  'Zona Rural', 'Dourados',           'MS', '79840-000');
INSERT INTO TB_PRODUTOR VALUES (SQ_PRODUTOR.NEXTVAL, 4, '444.555.666-77', TO_DATE('05/02/1985','DD/MM/YYYY'), 'Fazenda Boa Sorte',     'S/N', 'Zona Rural', 'Rio Verde',          'GO', '75901-000');
INSERT INTO TB_PRODUTOR VALUES (SQ_PRODUTOR.NEXTVAL, 5, '555.666.777-88', TO_DATE('30/09/1968','DD/MM/YYYY'), 'Fazenda Esperanca',     '200', 'Zona Rural', 'Cascavel',           'PR', '85816-000');
INSERT INTO TB_PRODUTOR VALUES (SQ_PRODUTOR.NEXTVAL, 6, '666.777.888-99', TO_DATE('18/12/1979','DD/MM/YYYY'), 'Fazenda Uniao',         '75',  'Zona Rural', 'Uberlandia',         'MG', '38400-000');
INSERT INTO TB_PRODUTOR VALUES (SQ_PRODUTOR.NEXTVAL, 7, '777.888.999-00', TO_DATE('25/06/1983','DD/MM/YYYY'), 'Fazenda Progresso',     'S/N', 'Zona Rural', 'Barreiras',          'BA', '47800-000');
INSERT INTO TB_PRODUTOR VALUES (SQ_PRODUTOR.NEXTVAL, 8, '888.999.000-11', TO_DATE('08/04/1977','DD/MM/YYYY'), 'Fazenda Boa Vista',     '120', 'Zona Rural', 'Passo Fundo',        'RS', '99070-000');

-- TB_PROPRIEDADE (15 registros)
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Boa Esperanca', 250.50, 'SOJA',    -12.123456, -55.654321, 'ATIVA',   1, 1,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Santa Luzia',   180.00, 'MILHO',   -12.543210, -54.123456, 'ATIVA',   2, 1,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Sao Joao',      320.75, 'CANA',    -22.123456, -54.987654, 'ATIVA',   3, NULL, SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Boa Sorte',      95.30, 'SOJA',    -17.654321, -50.123456, 'ATIVA',   4, 2,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Esperanca',     150.00, 'TRIGO',   -24.987654, -53.456789, 'ATIVA',   5, 2,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Uniao',         400.00, 'CAFE',    -18.123456, -48.123456, 'ATIVA',   6, 3,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Progresso',     210.25, 'ALGODAO', -12.111111, -45.555555, 'ATIVA',   7, NULL, SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Boa Vista',     130.00, 'SOJA',    -28.123456, -52.123456, 'ATIVA',   8, 2,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Rio Verde',     500.00, 'SOJA',    -15.000000, -52.000000, 'ATIVA',   1, 1,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Serra Azul',     85.00, 'MILHO',   -23.555555, -46.666666, 'ATIVA',   2, NULL, SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Cachoeira',     300.00, 'CAFE',    -22.000000, -47.000000, 'ATIVA',   6, 3,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Alvorada',      175.50, 'CANA',    -21.123456, -48.987654, 'ATIVA',   3, NULL, SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Monte Verde',   220.00, 'TRIGO',   -26.123456, -51.123456, 'INATIVA', 5, 2,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Vale do Sol',   310.00, 'SOJA',    -16.543210, -49.654321, 'ATIVA',   4, 1,    SYSDATE);
INSERT INTO TB_PROPRIEDADE VALUES (SQ_PROPRIEDADE.NEXTVAL, 'Fazenda Campo Belo',    190.00, 'MILHO',   -27.765432, -50.876543, 'ATIVA',   8, NULL, SYSDATE);

-- TB_LEITURA_SATELITAL (26 registros)
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  1, SYSDATE-30, 0.7500, 65.00, 45.00, 32.50, 18.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  1, SYSDATE-15, 0.7200, 58.00, 32.00, 34.00, 20.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  1, SYSDATE-7,  0.6800, 45.00, 12.00, 35.50, 22.00, 'SENTINEL',   SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  2, SYSDATE-25, 0.5500, 50.00, 25.00, 33.00, 19.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  2, SYSDATE-10, 0.5200, 42.00,  8.00, 36.00, 21.00, 'SENTINEL',   SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  2, SYSDATE-3,  0.4800, 35.00,  2.00, 37.50, 23.00, 'OPEN_METEO', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  3, SYSDATE-28, 0.7000, 60.00, 40.00, 31.00, 17.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  3, SYSDATE-14, 0.6800, 55.00, 28.00, 33.00, 19.00, 'SENTINEL',   SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  4, SYSDATE-20, 0.3500, 25.00,  3.00, 36.00, 22.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  4, SYSDATE-5,  0.2800, 18.00,  0.00, 38.00, 24.00, 'SENTINEL',   SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  5, SYSDATE-22, 0.8000, 70.00, 55.00, 28.00, 14.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  5, SYSDATE-8,  0.7800, 62.00, 35.00, 30.00, 16.00, 'OPEN_METEO', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  6, SYSDATE-18, 0.8500, 75.00, 60.00, 27.00, 15.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  6, SYSDATE-4,  0.8200, 68.00, 42.00, 29.00, 17.00, 'SENTINEL',   SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  7, SYSDATE-12, 0.4000, 28.00,  0.00, 39.00, 25.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  7, SYSDATE-2,  0.3800, 22.00,  0.00, 40.00, 26.00, 'SENTINEL',   SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  8, SYSDATE-16, 0.6200, 52.00, 30.00, 32.00, 18.00, 'OPEN_METEO', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  8, SYSDATE-1,  0.6000, 48.00, 25.00, 34.00, 20.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL,  9, SYSDATE-10, 0.7300, 62.00, 38.00, 33.00, 19.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL, 10, SYSDATE-6,  0.5800, 44.00, 15.00, 35.00, 21.00, 'SENTINEL',   SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL, 11, SYSDATE-9,  0.8800, 78.00, 65.00, 26.00, 14.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL, 12, SYSDATE-11, 0.6500, 56.00, 35.00, 32.00, 18.00, 'OPEN_METEO', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL, 13, SYSDATE-45, 0.5000, 40.00, 20.00, 28.00, 12.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL, 14, SYSDATE-7,  0.3200, 22.00,  1.00, 37.00, 23.00, 'SENTINEL',   SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL, 14, SYSDATE-1,  0.3000, 19.00,  0.00, 39.00, 25.00, 'NASA_POWER', SYSDATE);
INSERT INTO TB_LEITURA_SATELITAL VALUES (SQ_LEITURA_SATELITAL.NEXTVAL, 15, SYSDATE-5,  0.5600, 46.00, 18.00, 34.00, 20.00, 'NASA_POWER', SYSDATE);

-- TB_ALERTA (14 registros)
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  4, 10, 'NDVI_BAIXO',    'CRITICO',  'NDVI em 0.28 - Lavoura em stress severo',       SYSDATE-5,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  4,  9, 'STRESS_HIDRICO','ATENCAO',  'Umidade do solo em 18%',                        SYSDATE-5,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  7, 15, 'RISCO_SECA',    'CRITICO',  'Sem precipitacao nos ultimos dias',             SYSDATE-2,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  7, 16, 'STRESS_HIDRICO','ATENCAO',  'Umidade do solo em 22%',                        SYSDATE-1,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL, 14, 24, 'NDVI_BAIXO',    'ATENCAO',  'NDVI em 0.32 - Lavoura em stress leve',         SYSDATE-7,  1, SYSDATE-3);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL, 14, 25, 'NDVI_BAIXO',    'CRITICO',  'NDVI em 0.30 - Lavoura em stress severo',       SYSDATE-1,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL, 14, 25, 'RISCO_SECA',    'CRITICO',  'Precipitacao zero nos ultimos dias',            SYSDATE-1,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  2,  6, 'NDVI_BAIXO',    'ATENCAO',  'NDVI em 0.48 - Proximo do limite',              SYSDATE-3,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  2,  6, 'RISCO_SECA',    'ATENCAO',  'Precipitacao de apenas 2mm',                    SYSDATE-3,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  1,  3, 'STRESS_HIDRICO','ATENCAO',  'Umidade do solo em 45%',                        SYSDATE-20, 1, SYSDATE-15);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  5, 12, 'RISCO_GEADA',   'ATENCAO',  'Temperatura minima de 14C',                     SYSDATE-8,  1, SYSDATE-6);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  8, 18, 'RISCO_GEADA',   'CRITICO',  'Temperatura minima prevista de 5C',             SYSDATE-2,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  6, 14, 'RISCO_PRAGA',   'ATENCAO',  'Condicoes climaticas favoraveis para praga',    SYSDATE-5,  0, NULL);
INSERT INTO TB_ALERTA VALUES (SQ_ALERTA.NEXTVAL,  3,  8, 'STRESS_HIDRICO','ATENCAO',  'Umidade do solo em 55%',                        SYSDATE-14, 1, SYSDATE-10);

-- TB_RECOMENDACAO (12 registros)
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL,  4,  1, 'Irrigacao de emergencia',      'Acionar sistema de irrigacao por 4 horas',         SYSDATE-5, NULL,       0);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL,  4,  2, 'Monitoramento de irrigacao',   'Verificar umidade do solo a cada 12h',              SYSDATE-5, SYSDATE-4, 1);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL,  7,  3, 'Plano para estiagem',          'Acionar reserva hidrica da propriedade',            SYSDATE-2, NULL,       0);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL,  7,  4, 'Ajuste na irrigacao',          'Aumentar frequencia de irrigacao',                  SYSDATE-1, NULL,       0);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL, 14,  5, 'Monitoramento NDVI',           'Realizar vistoria em campo imediatamente',          SYSDATE-7, SYSDATE-5, 1);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL, 14,  6, 'Acao imediata NDVI critico',   'Acionar equipe tecnica e agronomo responsavel',     SYSDATE-1, NULL,       0);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL, 14,  7, 'Mitigacao de estiagem',        'Implementar plano emergencial de irrigacao',        SYSDATE-1, NULL,       0);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL,  2,  8, 'Monitorar NDVI semanal',       'Coletar dados NDVI toda segunda-feira',             SYSDATE-3, NULL,       0);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL,  2,  9, 'Verificar precipitacao',       'Instalar pluviometro adicional na propriedade',     SYSDATE-3, NULL,       0);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL,  1, 10, 'Reducao de irrigacao',         'Reduzir irrigacao em 30% - umidade adequada',       SYSDATE-20,SYSDATE-18,1);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL,  5, 11, 'Protecao contra geada',        'Instalar cobertura de protecao nas mudas',          SYSDATE-8, SYSDATE-7, 1);
INSERT INTO TB_RECOMENDACAO VALUES (SQ_RECOMENDACAO.NEXTVAL,  6, 13, 'Aplicacao preventiva',         'Aplicar defensivo preventivo contra pragas',        SYSDATE-5, NULL,       0);

-- TB_LEITURA_SENSOR (15 registros - completam os 80+)
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  1, SYSDATE-1,  28.50, 72.00, 63.00, 45000.00, 'IoT_SENSOR_01');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  1, SYSDATE-2,  29.00, 68.00, 60.00, 48000.00, 'IoT_SENSOR_01');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  2, SYSDATE-1,  31.00, 55.00, 40.00, 52000.00, 'IoT_SENSOR_02');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  3, SYSDATE-1,  27.50, 78.00, 58.00, 41000.00, 'IoT_SENSOR_03');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  4, SYSDATE-1,  36.00, 32.00, 17.00, 61000.00, 'IoT_SENSOR_04');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  4, SYSDATE-2,  37.50, 28.00, 15.00, 63000.00, 'IoT_SENSOR_04');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  5, SYSDATE-1,  25.00, 82.00, 68.00, 38000.00, 'IoT_SENSOR_05');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  6, SYSDATE-1,  26.00, 85.00, 72.00, 36000.00, 'IoT_SENSOR_06');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  7, SYSDATE-1,  38.00, 25.00, 20.00, 65000.00, 'IoT_SENSOR_07');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  7, SYSDATE-2,  39.00, 22.00, 18.00, 67000.00, 'IoT_SENSOR_07');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  8, SYSDATE-1,  18.00, 65.00, 50.00, 29000.00, 'IoT_SENSOR_08');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL,  9, SYSDATE-1,  30.00, 64.00, 60.00, 44000.00, 'IoT_SENSOR_09');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL, 10, SYSDATE-1,  33.00, 47.00, 42.00, 55000.00, 'IoT_SENSOR_10');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL, 11, SYSDATE-1,  24.00, 80.00, 75.00, 35000.00, 'IoT_SENSOR_11');
INSERT INTO TB_LEITURA_SENSOR VALUES (SQ_LEITURA_SENSOR.NEXTVAL, 12, SYSDATE-1,  29.50, 60.00, 54.00, 43000.00, 'IoT_SENSOR_12');

COMMIT;

-- ============================================================
-- 06. BLOCOS ANONIMOS (6 blocos com excecao cada)
-- ============================================================

PROMPT >>> Executando blocos anonimos...

-- ----------------------------------------------------------
-- BLOCO 1: Classificacao de NDVI de uma propriedade
--          Demonstra: declaracao de variaveis, SELECT INTO,
--          IF/ELSIF/ELSE, DBMS_OUTPUT, EXCEPTION
-- ----------------------------------------------------------
PROMPT --- Bloco 1: Classificacao de NDVI ---
DECLARE
    v_id_propriedade  TB_LEITURA_SATELITAL.id_propriedade%TYPE := 4;
    v_ndvi            TB_LEITURA_SATELITAL.nr_ndvi%TYPE;
    v_nm_propriedade  TB_PROPRIEDADE.nm_propriedade%TYPE;
    v_classificacao   VARCHAR2(50);
BEGIN
    -- Tabela para variavel: SELECT INTO
    SELECT p.nm_propriedade, l.nr_ndvi
      INTO v_nm_propriedade, v_ndvi
      FROM TB_LEITURA_SATELITAL l
      JOIN TB_PROPRIEDADE p ON l.id_propriedade = p.id_propriedade
     WHERE l.id_propriedade = v_id_propriedade
       AND l.dt_leitura = (SELECT MAX(dt_leitura)
                             FROM TB_LEITURA_SATELITAL
                            WHERE id_propriedade = v_id_propriedade);

    -- Estrutura condicional 1: IF / ELSIF / ELSE
    IF v_ndvi >= 0.75 THEN
        v_classificacao := 'VEGETACAO SAUDAVEL';
    ELSIF v_ndvi >= 0.50 THEN
        v_classificacao := 'VEGETACAO MODERADA';
    ELSIF v_ndvi >= 0.30 THEN
        v_classificacao := 'VEGETACAO ESTRESSADA';
    ELSE
        v_classificacao := 'VEGETACAO CRITICA - INTERVENCAO URGENTE';
    END IF;

    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('BLOCO 1 - CLASSIFICACAO DE NDVI');
    DBMS_OUTPUT.PUT_LINE('Propriedade : ' || v_nm_propriedade);
    DBMS_OUTPUT.PUT_LINE('NDVI atual  : ' || v_ndvi);
    DBMS_OUTPUT.PUT_LINE('Status      : ' || v_classificacao);
    DBMS_OUTPUT.PUT_LINE('========================================');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('[BLOCO 1] ERRO: Nenhuma leitura encontrada para a propriedade ' || v_id_propriedade);
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('[BLOCO 1] ERRO: Multiplas leituras retornadas - revise a query.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[BLOCO 1] ERRO inesperado: ' || SQLERRM);
END;
/

-- ----------------------------------------------------------
-- BLOCO 2: Verificacao de alertas criticos nao resolvidos
--          Demonstra: FOR LOOP, IF/ELSE, DBMS_OUTPUT, EXCEPTION
-- ----------------------------------------------------------
PROMPT --- Bloco 2: Alertas criticos nao resolvidos ---
DECLARE
    v_total_criticos  NUMBER;
    v_total_pendentes NUMBER;
    v_percentual      NUMBER;
BEGIN
    -- Tabela para variavel
    SELECT COUNT(*) INTO v_total_criticos
      FROM TB_ALERTA
     WHERE tp_nivel = 'CRITICO';

    SELECT COUNT(*) INTO v_total_pendentes
      FROM TB_ALERTA
     WHERE tp_nivel = 'CRITICO'
       AND fl_resolvido = 0;

    -- Estrutura condicional 2: IF / ELSIF / ELSE
    IF v_total_criticos = 0 THEN
        v_percentual := 0;
    ELSE
        v_percentual := ROUND((v_total_pendentes / v_total_criticos) * 100, 2);
    END IF;

    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('BLOCO 2 - RESUMO DE ALERTAS CRITICOS');
    DBMS_OUTPUT.PUT_LINE('Total criticos   : ' || v_total_criticos);
    DBMS_OUTPUT.PUT_LINE('Pendentes        : ' || v_total_pendentes);
    DBMS_OUTPUT.PUT_LINE('% Nao resolvidos : ' || v_percentual || '%');

    IF v_percentual > 50 THEN
        DBMS_OUTPUT.PUT_LINE('ATENCAO: Mais de 50% dos alertas criticos estao pendentes!');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Situacao sob controle.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('========================================');

EXCEPTION
    WHEN ZERO_DIVIDE THEN
        DBMS_OUTPUT.PUT_LINE('[BLOCO 2] ERRO: Divisao por zero ao calcular percentual.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[BLOCO 2] ERRO inesperado: ' || SQLERRM);
END;
/

-- ----------------------------------------------------------
-- BLOCO 3: Insercao de leitura de sensor via variaveis
--          Demonstra: variavel para tabela (INSERT com variaveis),
--          WHILE LOOP, EXCEPTION
-- ----------------------------------------------------------
PROMPT --- Bloco 3: Insercao de leituras de sensor simuladas ---
DECLARE
    v_id_prop   NUMBER := 1;
    v_contador  NUMBER := 1;
    v_temp      NUMBER;
    v_umidade   NUMBER;
    v_dias_atras NUMBER;
BEGIN
    -- Estrutura de repeticao 1: WHILE LOOP
    WHILE v_contador <= 3 LOOP
        v_dias_atras := v_contador;
        v_temp       := 27.00 + v_contador;
        v_umidade    := 70.00 - (v_contador * 2);

        -- Variavel para tabela: INSERT usando variaveis
        INSERT INTO TB_LEITURA_SENSOR
            (id_sensor, id_propriedade, dt_leitura, nr_temp_ar, nr_umidade_ar, nr_umidade_solo, nr_luminosidade, ds_fonte)
        VALUES
            (SQ_LEITURA_SENSOR.NEXTVAL, v_id_prop, SYSDATE - v_dias_atras,
             v_temp, v_umidade, v_umidade - 5, 40000 + (v_contador * 1000), 'BLOCO_ANONIMO');

        DBMS_OUTPUT.PUT_LINE('Sensor inserido - Dia: -' || v_dias_atras
            || ' | Temp: ' || v_temp || 'C | Umidade: ' || v_umidade || '%');

        v_contador := v_contador + 1;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[BLOCO 3] 3 leituras de sensor inseridas com sucesso.');

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('[BLOCO 3] ERRO: Valor duplicado ao inserir sensor.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('[BLOCO 3] ERRO inesperado: ' || SQLERRM);
END;
/

-- ----------------------------------------------------------
-- BLOCO 4: Atualizacao de alertas antigos para resolvidos
--          Demonstra: UPDATE com variaveis, FOR LOOP numerico,
--          IF/ELSIF/ELSE, EXCEPTION
-- ----------------------------------------------------------
PROMPT --- Bloco 4: Resolucao automatica de alertas antigos ---
DECLARE
    v_dias_limite  NUMBER := 30;
    v_qtd_updates  NUMBER := 0;
    v_nivel        VARCHAR2(10);
    v_msg          VARCHAR2(200);
BEGIN
    -- Estrutura de repeticao 2: FOR LOOP numerico
    FOR i IN 1..3 LOOP
        -- Estrutura condicional 3: IF / ELSIF / ELSE
        IF i = 1 THEN
            v_nivel := 'ATENCAO';
            v_msg   := 'Alertas de ATENCAO com mais de 30 dias marcados como resolvidos.';
        ELSIF i = 2 THEN
            v_nivel := 'CRITICO';
            v_msg   := 'Alertas CRITICOS com mais de 30 dias marcados como resolvidos.';
        ELSE
            v_nivel := NULL;
            v_msg   := 'Verificacao finalizada.';
        END IF;

        IF v_nivel IS NOT NULL THEN
            -- Variavel para tabela: UPDATE usando variaveis
            UPDATE TB_ALERTA
               SET fl_resolvido = 1,
                   dt_resolucao = SYSDATE
             WHERE fl_resolvido = 0
               AND tp_nivel     = v_nivel
               AND dt_alerta   < SYSDATE - v_dias_limite;

            v_qtd_updates := v_qtd_updates + SQL%ROWCOUNT;
        END IF;

        DBMS_OUTPUT.PUT_LINE('Iteracao ' || i || ': ' || v_msg);
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[BLOCO 4] Total de alertas resolvidos: ' || v_qtd_updates);

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('[BLOCO 4] ERRO inesperado: ' || SQLERRM);
END;
/

-- ----------------------------------------------------------
-- BLOCO 5: Relatorio de saude por cultura usando LOOP..EXIT WHEN
--          Demonstra: LOOP..EXIT WHEN, SELECT INTO,
--          IF/ELSIF/ELSE, EXCEPTION
-- ----------------------------------------------------------
PROMPT --- Bloco 5: Saude media por cultura ---
DECLARE
    TYPE t_culturas IS TABLE OF VARCHAR2(20) INDEX BY PLS_INTEGER;
    v_culturas   t_culturas;
    v_ndvi_medio NUMBER;
    v_status     VARCHAR2(50);
    v_i          NUMBER := 1;
BEGIN
    v_culturas(1) := 'SOJA';
    v_culturas(2) := 'MILHO';
    v_culturas(3) := 'CAFE';
    v_culturas(4) := 'CANA';
    v_culturas(5) := 'TRIGO';

    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('BLOCO 5 - SAUDE MEDIA POR CULTURA');
    DBMS_OUTPUT.PUT_LINE('========================================');

    -- Estrutura de repeticao 3: LOOP .. EXIT WHEN
    LOOP
        EXIT WHEN v_i > v_culturas.COUNT;

        BEGIN
            SELECT AVG(l.nr_ndvi)
              INTO v_ndvi_medio
              FROM TB_LEITURA_SATELITAL l
              JOIN TB_PROPRIEDADE p ON l.id_propriedade = p.id_propriedade
             WHERE p.tp_cultura = v_culturas(v_i)
               AND p.tp_status  = 'ATIVA';

            -- Estrutura condicional 4: IF / ELSIF / ELSE
            IF v_ndvi_medio IS NULL THEN
                v_status := 'SEM DADOS';
            ELSIF v_ndvi_medio >= 0.70 THEN
                v_status := 'SAUDAVEL';
            ELSIF v_ndvi_medio >= 0.50 THEN
                v_status := 'MODERADO';
            ELSIF v_ndvi_medio >= 0.30 THEN
                v_status := 'ESTRESSADO';
            ELSE
                v_status := 'CRITICO';
            END IF;

            DBMS_OUTPUT.PUT_LINE('Cultura: ' || RPAD(v_culturas(v_i),10)
                || ' | NDVI medio: ' || NVL(TO_CHAR(v_ndvi_medio,'0.9999'),'N/A')
                || ' | Status: ' || v_status);

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                DBMS_OUTPUT.PUT_LINE('Cultura: ' || v_culturas(v_i) || ' | SEM LEITURAS');
        END;

        v_i := v_i + 1;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('========================================');

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[BLOCO 5] ERRO inesperado: ' || SQLERRM);
END;
/

-- ----------------------------------------------------------
-- BLOCO 6: Geracao automatica de recomendacoes para
--          propriedades com NDVI critico
--          Demonstra: FOR LOOP em cursor implicito,
--          INSERT com variaveis, DELETE com variaveis, EXCEPTION
-- ----------------------------------------------------------
PROMPT --- Bloco 6: Geracao de recomendacoes automaticas ---
DECLARE
    v_limite_ndvi  NUMBER := 0.35;
    v_qtd_geradas  NUMBER := 0;
    v_ds_rec       TB_RECOMENDACAO.ds_recomendacao%TYPE;
    v_ds_acao      TB_RECOMENDACAO.ds_acao%TYPE;
BEGIN
    -- Estrutura de repeticao 4: FOR LOOP em cursor implicito
    FOR rec IN (
        SELECT DISTINCT a.id_propriedade,
                        a.id_alerta,
                        p.nm_propriedade,
                        p.tp_cultura
          FROM TB_ALERTA a
          JOIN TB_PROPRIEDADE p ON a.id_propriedade = p.id_propriedade
          JOIN TB_LEITURA_SATELITAL l ON a.id_leitura = l.id_leitura
         WHERE a.tp_alerta    = 'NDVI_BAIXO'
           AND a.fl_resolvido = 0
           AND l.nr_ndvi     <= v_limite_ndvi
    ) LOOP
        v_ds_rec  := 'NDVI critico em ' || rec.nm_propriedade || ' (' || rec.tp_cultura || ')';
        v_ds_acao := 'Acionar agronomo e iniciar protocolo de recuperacao de lavoura';

        -- Variavel para tabela: INSERT usando variaveis
        INSERT INTO TB_RECOMENDACAO
            (id_recomendacao, id_propriedade, id_alerta, ds_recomendacao, ds_acao, dt_gerada, fl_lida)
        VALUES
            (SQ_RECOMENDACAO.NEXTVAL, rec.id_propriedade, rec.id_alerta,
             v_ds_rec, v_ds_acao, SYSDATE, 0);

        v_qtd_geradas := v_qtd_geradas + 1;

        DBMS_OUTPUT.PUT_LINE('Recomendacao gerada para: ' || rec.nm_propriedade);
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[BLOCO 6] Total de recomendacoes geradas: ' || v_qtd_geradas);

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('[BLOCO 6] ERRO: Recomendacao duplicada detectada.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('[BLOCO 6] ERRO inesperado: ' || SQLERRM);
END;
/

-- ============================================================
-- 07. CURSORES EXPLICITOS (4 cursores)
-- ============================================================

PROMPT >>> Executando cursores explicitos...

-- ----------------------------------------------------------
-- CURSOR 1: Propriedades com alertas criticos nao resolvidos
-- ----------------------------------------------------------
PROMPT --- Cursor 1: Propriedades com alertas criticos ---
DECLARE
    CURSOR cur_alertas_criticos IS
        SELECT p.nm_propriedade,
               p.tp_cultura,
               u.nm_usuario       AS nm_produtor,
               a.tp_alerta,
               a.ds_alerta,
               a.dt_alerta
          FROM TB_ALERTA a
          JOIN TB_PROPRIEDADE p ON a.id_propriedade = p.id_propriedade
          JOIN TB_PRODUTOR    pr ON p.id_produtor   = pr.id_produtor
          JOIN TB_USUARIO     u  ON pr.id_usuario   = u.id_usuario
         WHERE a.tp_nivel     = 'CRITICO'
           AND a.fl_resolvido = 0
         ORDER BY a.dt_alerta DESC;

    v_rec cur_alertas_criticos%ROWTYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('CURSOR 1 - ALERTAS CRITICOS PENDENTES');
    DBMS_OUTPUT.PUT_LINE('========================================');

    OPEN cur_alertas_criticos;
    LOOP
        FETCH cur_alertas_criticos INTO v_rec;
        EXIT WHEN cur_alertas_criticos%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('Propriedade : ' || v_rec.nm_propriedade);
        DBMS_OUTPUT.PUT_LINE('Produtor    : ' || v_rec.nm_produtor);
        DBMS_OUTPUT.PUT_LINE('Cultura     : ' || v_rec.tp_cultura);
        DBMS_OUTPUT.PUT_LINE('Alerta      : ' || v_rec.tp_alerta);
        DBMS_OUTPUT.PUT_LINE('Descricao   : ' || v_rec.ds_alerta);
        DBMS_OUTPUT.PUT_LINE('Data        : ' || TO_CHAR(v_rec.dt_alerta,'DD/MM/YYYY'));
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Total de registros: ' || cur_alertas_criticos%ROWCOUNT);
    CLOSE cur_alertas_criticos;

EXCEPTION
    WHEN OTHERS THEN
        IF cur_alertas_criticos%ISOPEN THEN CLOSE cur_alertas_criticos; END IF;
        DBMS_OUTPUT.PUT_LINE('[CURSOR 1] ERRO: ' || SQLERRM);
END;
/

-- ----------------------------------------------------------
-- CURSOR 2: Ranking de produtores por area total
-- ----------------------------------------------------------
PROMPT --- Cursor 2: Ranking de produtores por area ---
DECLARE
    CURSOR cur_ranking_produtores IS
        SELECT u.nm_usuario,
               COUNT(p.id_propriedade) AS qtd_propriedades,
               SUM(p.nr_area_ha)       AS total_area,
               AVG(p.nr_area_ha)       AS media_area
          FROM TB_PRODUTOR  pr
          JOIN TB_USUARIO   u  ON pr.id_usuario   = u.id_usuario
          JOIN TB_PROPRIEDADE p ON pr.id_produtor = p.id_produtor
         WHERE p.tp_status = 'ATIVA'
         GROUP BY u.nm_usuario
         ORDER BY total_area DESC;

    v_nm_usuario       TB_USUARIO.nm_usuario%TYPE;
    v_qtd_prop         NUMBER;
    v_total_area       NUMBER;
    v_media_area       NUMBER;
    v_posicao          NUMBER := 1;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('CURSOR 2 - RANKING PRODUTORES POR AREA');
    DBMS_OUTPUT.PUT_LINE('========================================');

    OPEN cur_ranking_produtores;
    LOOP
        FETCH cur_ranking_produtores
          INTO v_nm_usuario, v_qtd_prop, v_total_area, v_media_area;
        EXIT WHEN cur_ranking_produtores%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(v_posicao || 'o lugar: ' || v_nm_usuario
            || ' | Propriedades: ' || v_qtd_prop
            || ' | Area total: '   || v_total_area || ' ha'
            || ' | Media: '        || ROUND(v_media_area,2) || ' ha');

        v_posicao := v_posicao + 1;
    END LOOP;

    CLOSE cur_ranking_produtores;
    DBMS_OUTPUT.PUT_LINE('========================================');

EXCEPTION
    WHEN OTHERS THEN
        IF cur_ranking_produtores%ISOPEN THEN CLOSE cur_ranking_produtores; END IF;
        DBMS_OUTPUT.PUT_LINE('[CURSOR 2] ERRO: ' || SQLERRM);
END;
/

-- ----------------------------------------------------------
-- CURSOR 3: Ultimas leituras satelitais por propriedade
-- ----------------------------------------------------------
PROMPT --- Cursor 3: Ultimas leituras satelitais ---
DECLARE
    CURSOR cur_ultimas_leituras IS
        SELECT p.nm_propriedade,
               p.tp_cultura,
               l.nr_ndvi,
               l.nr_umidade_solo,
               l.nr_precipitacao,
               l.nr_temp_max,
               l.tp_fonte,
               l.dt_leitura
          FROM TB_LEITURA_SATELITAL l
          JOIN TB_PROPRIEDADE p ON l.id_propriedade = p.id_propriedade
         WHERE l.dt_leitura = (
               SELECT MAX(l2.dt_leitura)
                 FROM TB_LEITURA_SATELITAL l2
                WHERE l2.id_propriedade = l.id_propriedade)
         ORDER BY l.nr_ndvi ASC;

    v_rec cur_ultimas_leituras%ROWTYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('CURSOR 3 - ULTIMAS LEITURAS SATELITAIS');
    DBMS_OUTPUT.PUT_LINE('========================================');

    OPEN cur_ultimas_leituras;
    LOOP
        FETCH cur_ultimas_leituras INTO v_rec;
        EXIT WHEN cur_ultimas_leituras%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(v_rec.nm_propriedade, 25) ||
            ' NDVI:'  || LPAD(TO_CHAR(v_rec.nr_ndvi,'0.9999'),7) ||
            ' Umid:'  || LPAD(v_rec.nr_umidade_solo,6) || '%' ||
            ' Prec:'  || LPAD(v_rec.nr_precipitacao,7) || 'mm' ||
            ' Tmax:'  || v_rec.nr_temp_max || 'C' ||
            ' Fonte:' || v_rec.tp_fonte
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Leituras exibidas: ' || cur_ultimas_leituras%ROWCOUNT);
    CLOSE cur_ultimas_leituras;

EXCEPTION
    WHEN OTHERS THEN
        IF cur_ultimas_leituras%ISOPEN THEN CLOSE cur_ultimas_leituras; END IF;
        DBMS_OUTPUT.PUT_LINE('[CURSOR 3] ERRO: ' || SQLERRM);
END;
/

-- ----------------------------------------------------------
-- CURSOR 4: Cooperativas e seu desempenho medio de NDVI
-- ----------------------------------------------------------
PROMPT --- Cursor 4: Desempenho de cooperativas ---
DECLARE
    CURSOR cur_cooperativas IS
        SELECT c.nm_cooperativa,
               c.ds_estado,
               COUNT(DISTINCT p.id_propriedade) AS qtd_propriedades,
               AVG(l.nr_ndvi)                   AS ndvi_medio,
               COUNT(a.id_alerta)               AS total_alertas
          FROM TB_COOPERATIVA c
          JOIN TB_PROPRIEDADE       p ON c.id_cooperativa = p.id_cooperativa
          LEFT JOIN TB_LEITURA_SATELITAL l ON p.id_propriedade = l.id_propriedade
          LEFT JOIN TB_ALERTA            a ON p.id_propriedade = a.id_propriedade
                                          AND a.fl_resolvido   = 0
         GROUP BY c.nm_cooperativa, c.ds_estado
         ORDER BY ndvi_medio DESC NULLS LAST;

    v_nm_coop     TB_COOPERATIVA.nm_cooperativa%TYPE;
    v_estado      TB_COOPERATIVA.ds_estado%TYPE;
    v_qtd_prop    NUMBER;
    v_ndvi_medio  NUMBER;
    v_alertas     NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('CURSOR 4 - DESEMPENHO DAS COOPERATIVAS');
    DBMS_OUTPUT.PUT_LINE('========================================');

    OPEN cur_cooperativas;
    LOOP
        FETCH cur_cooperativas
          INTO v_nm_coop, v_estado, v_qtd_prop, v_ndvi_medio, v_alertas;
        EXIT WHEN cur_cooperativas%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(
            v_nm_coop || ' (' || v_estado || ')' ||
            ' | Propriedades: ' || v_qtd_prop ||
            ' | NDVI medio: '   || NVL(TO_CHAR(ROUND(v_ndvi_medio,4),'0.9999'),'N/A') ||
            ' | Alertas ativos: ' || v_alertas
        );
    END LOOP;

    CLOSE cur_cooperativas;
    DBMS_OUTPUT.PUT_LINE('========================================');

EXCEPTION
    WHEN OTHERS THEN
        IF cur_cooperativas%ISOPEN THEN CLOSE cur_cooperativas; END IF;
        DBMS_OUTPUT.PUT_LINE('[CURSOR 4] ERRO: ' || SQLERRM);
END;
/

-- ============================================================
-- 08. PROCEDURES E FUNCTIONS
-- ============================================================

PROMPT >>> Criando procedures e functions...

-- ----------------------------------------------------------
-- FUNCTION 1: Classifica o NDVI em texto
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION FNC_CLASSIFICAR_NDVI (
    p_ndvi IN NUMBER
) RETURN VARCHAR2 IS
    v_classificacao VARCHAR2(50);
BEGIN
    IF p_ndvi IS NULL THEN
        v_classificacao := 'SEM DADOS';
    ELSIF p_ndvi >= 0.75 THEN
        v_classificacao := 'SAUDAVEL';
    ELSIF p_ndvi >= 0.50 THEN
        v_classificacao := 'MODERADO';
    ELSIF p_ndvi >= 0.30 THEN
        v_classificacao := 'ESTRESSADO';
    ELSE
        v_classificacao := 'CRITICO';
    END IF;
    RETURN v_classificacao;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 'ERRO: ' || SQLERRM;
END FNC_CLASSIFICAR_NDVI;
/

-- ----------------------------------------------------------
-- FUNCTION 2: Retorna area total ativa de um produtor
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION FNC_TOTAL_AREA_PRODUTOR (
    p_id_produtor IN NUMBER
) RETURN NUMBER IS
    v_area_total NUMBER;
BEGIN
    SELECT NVL(SUM(nr_area_ha), 0)
      INTO v_area_total
      FROM TB_PROPRIEDADE
     WHERE id_produtor = p_id_produtor
       AND tp_status   = 'ATIVA';

    RETURN v_area_total;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
    WHEN OTHERS THEN
        RETURN -1;
END FNC_TOTAL_AREA_PRODUTOR;
/

-- ----------------------------------------------------------
-- PROCEDURE 1: Gera recomendacao para um alerta especifico
-- ----------------------------------------------------------
CREATE OR REPLACE PROCEDURE PRC_GERAR_RECOMENDACAO (
    p_id_propriedade IN NUMBER,
    p_id_alerta      IN NUMBER,
    p_tp_alerta      IN VARCHAR2
) IS
    v_ds_recomendacao  VARCHAR2(500);
    v_ds_acao          VARCHAR2(300);
    v_existe           NUMBER;
BEGIN
    -- Verifica se ja existe recomendacao para o alerta
    SELECT COUNT(*)
      INTO v_existe
      FROM TB_RECOMENDACAO
     WHERE id_alerta = p_id_alerta;

    IF v_existe > 0 THEN
        DBMS_OUTPUT.PUT_LINE('[PRC_GERAR_RECOMENDACAO] Alerta ' || p_id_alerta || ' ja possui recomendacao.');
        RETURN;
    END IF;

    -- Define recomendacao conforme tipo de alerta
    IF p_tp_alerta = 'NDVI_BAIXO' THEN
        v_ds_recomendacao := 'NDVI abaixo do limite - Monitorar vegetacao';
        v_ds_acao         := 'Realizar vistoria em campo e avaliar necessidade de replantio';
    ELSIF p_tp_alerta = 'STRESS_HIDRICO' THEN
        v_ds_recomendacao := 'Stress hidrico detectado';
        v_ds_acao         := 'Aumentar frequencia de irrigacao e verificar sistema hidrico';
    ELSIF p_tp_alerta = 'RISCO_SECA' THEN
        v_ds_recomendacao := 'Risco de seca identificado';
        v_ds_acao         := 'Acionar reserva hidrica e protocolo de emergencia para seca';
    ELSIF p_tp_alerta = 'RISCO_GEADA' THEN
        v_ds_recomendacao := 'Risco de geada identificado';
        v_ds_acao         := 'Instalar protecao termica e acionar sistema anti-geada';
    ELSIF p_tp_alerta = 'RISCO_PRAGA' THEN
        v_ds_recomendacao := 'Condicoes favoraveis para pragas';
        v_ds_acao         := 'Aplicar defensivo preventivo e monitorar lavoura diariamente';
    ELSE
        v_ds_recomendacao := 'Alerta generico identificado';
        v_ds_acao         := 'Verificar situacao da propriedade com agronomo';
    END IF;

    INSERT INTO TB_RECOMENDACAO
        (id_recomendacao, id_propriedade, id_alerta, ds_recomendacao, ds_acao, dt_gerada, fl_lida)
    VALUES
        (SQ_RECOMENDACAO.NEXTVAL, p_id_propriedade, p_id_alerta,
         v_ds_recomendacao, v_ds_acao, SYSDATE, 0);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[PRC_GERAR_RECOMENDACAO] Recomendacao gerada para alerta ' || p_id_alerta);

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('[PRC_GERAR_RECOMENDACAO] ERRO: Recomendacao duplicada para alerta ' || p_id_alerta);
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('[PRC_GERAR_RECOMENDACAO] ERRO: ' || SQLERRM);
END PRC_GERAR_RECOMENDACAO;
/

-- ----------------------------------------------------------
-- PROCEDURE 2: Resolve alertas de uma propriedade
-- ----------------------------------------------------------
CREATE OR REPLACE PROCEDURE PRC_RESOLVER_ALERTAS (
    p_id_propriedade IN NUMBER,
    p_tp_alerta      IN VARCHAR2 DEFAULT NULL
) IS
    v_qtd NUMBER;
BEGIN
    IF p_tp_alerta IS NULL THEN
        UPDATE TB_ALERTA
           SET fl_resolvido = 1,
               dt_resolucao = SYSDATE
         WHERE id_propriedade = p_id_propriedade
           AND fl_resolvido   = 0;
    ELSE
        UPDATE TB_ALERTA
           SET fl_resolvido = 1,
               dt_resolucao = SYSDATE
         WHERE id_propriedade = p_id_propriedade
           AND tp_alerta      = p_tp_alerta
           AND fl_resolvido   = 0;
    END IF;

    v_qtd := SQL%ROWCOUNT;
    COMMIT;

    DBMS_OUTPUT.PUT_LINE('[PRC_RESOLVER_ALERTAS] ' || v_qtd
        || ' alerta(s) resolvido(s) para propriedade ' || p_id_propriedade);

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('[PRC_RESOLVER_ALERTAS] ERRO: ' || SQLERRM);
END PRC_RESOLVER_ALERTAS;
/

-- Teste das procedures e functions
PROMPT >>> Testando procedures e functions...

BEGIN
    DBMS_OUTPUT.PUT_LINE('FNC_CLASSIFICAR_NDVI(0.80) = ' || FNC_CLASSIFICAR_NDVI(0.80));
    DBMS_OUTPUT.PUT_LINE('FNC_CLASSIFICAR_NDVI(0.55) = ' || FNC_CLASSIFICAR_NDVI(0.55));
    DBMS_OUTPUT.PUT_LINE('FNC_CLASSIFICAR_NDVI(0.28) = ' || FNC_CLASSIFICAR_NDVI(0.28));
    DBMS_OUTPUT.PUT_LINE('FNC_TOTAL_AREA_PRODUTOR(1) = ' || FNC_TOTAL_AREA_PRODUTOR(1) || ' ha');
    DBMS_OUTPUT.PUT_LINE('FNC_TOTAL_AREA_PRODUTOR(2) = ' || FNC_TOTAL_AREA_PRODUTOR(2) || ' ha');
END;
/

BEGIN
    PRC_GERAR_RECOMENDACAO(4, 1, 'NDVI_BAIXO');
    PRC_GERAR_RECOMENDACAO(7, 3, 'RISCO_SECA');
END;
/

-- ============================================================
-- 09. TRIGGERS
-- ============================================================

PROMPT >>> Criando triggers...

-- ----------------------------------------------------------
-- TRIGGER 1: Padroniza nome do usuario para uppercase
-- ----------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_USUARIO_UPPER
BEFORE INSERT OR UPDATE ON TB_USUARIO
FOR EACH ROW
BEGIN
    :NEW.nm_usuario := UPPER(:NEW.nm_usuario);
    :NEW.tp_perfil  := UPPER(:NEW.tp_perfil);
END TRG_USUARIO_UPPER;
/

-- ----------------------------------------------------------
-- TRIGGER 2: Gera alerta automatico ao inserir leitura
--            satelital com NDVI critico ou umidade baixa
-- ----------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_LEITURA_ALERTA_AUTO
AFTER INSERT ON TB_LEITURA_SATELITAL
FOR EACH ROW
DECLARE
    v_existe NUMBER;
BEGIN
    -- Alerta por NDVI baixo
    IF :NEW.nr_ndvi IS NOT NULL AND :NEW.nr_ndvi < 0.35 THEN
        SELECT COUNT(*) INTO v_existe
          FROM TB_ALERTA
         WHERE id_propriedade = :NEW.id_propriedade
           AND tp_alerta      = 'NDVI_BAIXO'
           AND fl_resolvido   = 0
           AND dt_alerta     >= SYSDATE - 7;

        IF v_existe = 0 THEN
            INSERT INTO TB_ALERTA
                (id_alerta, id_propriedade, id_leitura, tp_alerta, tp_nivel,
                 ds_alerta, dt_alerta, fl_resolvido)
            VALUES
                (SQ_ALERTA.NEXTVAL, :NEW.id_propriedade, :NEW.id_leitura,
                 'NDVI_BAIXO',
                 CASE WHEN :NEW.nr_ndvi < 0.20 THEN 'CRITICO' ELSE 'ATENCAO' END,
                 'NDVI automatico: ' || :NEW.nr_ndvi || ' - abaixo do limite',
                 SYSDATE, 0);
        END IF;
    END IF;

    -- Alerta por umidade baixa
    IF :NEW.nr_umidade_solo IS NOT NULL AND :NEW.nr_umidade_solo < 20 THEN
        SELECT COUNT(*) INTO v_existe
          FROM TB_ALERTA
         WHERE id_propriedade = :NEW.id_propriedade
           AND tp_alerta      = 'STRESS_HIDRICO'
           AND fl_resolvido   = 0
           AND dt_alerta     >= SYSDATE - 7;

        IF v_existe = 0 THEN
            INSERT INTO TB_ALERTA
                (id_alerta, id_propriedade, id_leitura, tp_alerta, tp_nivel,
                 ds_alerta, dt_alerta, fl_resolvido)
            VALUES
                (SQ_ALERTA.NEXTVAL, :NEW.id_propriedade, :NEW.id_leitura,
                 'STRESS_HIDRICO', 'ATENCAO',
                 'Stress hidrico automatico: umidade do solo em ' || :NEW.nr_umidade_solo || '%',
                 SYSDATE, 0);
        END IF;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        NULL; -- Trigger nao deve bloquear o INSERT original
END TRG_LEITURA_ALERTA_AUTO;
/

-- ----------------------------------------------------------
-- TRIGGER 3: Auditoria - registra no DBMS_OUTPUT
--            toda resolucao de alerta
-- ----------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_ALERTA_AUDIT
AFTER UPDATE OF fl_resolvido ON TB_ALERTA
FOR EACH ROW
WHEN (NEW.fl_resolvido = 1 AND OLD.fl_resolvido = 0)
BEGIN
    DBMS_OUTPUT.PUT_LINE('[AUDIT] Alerta ID ' || :NEW.id_alerta
        || ' da propriedade ' || :NEW.id_propriedade
        || ' marcado como RESOLVIDO em ' || TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI'));
EXCEPTION
    WHEN OTHERS THEN
        NULL;
END TRG_ALERTA_AUDIT;
/

-- ============================================================
-- 10. PACKAGE
-- ============================================================

PROMPT >>> Criando package PKG_AGROSAT...

-- Package Specification
CREATE OR REPLACE PACKAGE PKG_AGROSAT AS

    -- Constantes do sistema
    C_NDVI_CRITICO     CONSTANT NUMBER := 0.30;
    C_NDVI_ESTRESSADO  CONSTANT NUMBER := 0.50;
    C_NDVI_MODERADO    CONSTANT NUMBER := 0.75;
    C_UMIDADE_CRITICA  CONSTANT NUMBER := 20.00;

    -- Funcao: classifica NDVI
    FUNCTION classificar_ndvi (p_ndvi IN NUMBER) RETURN VARCHAR2;

    -- Funcao: area total ativa de um produtor
    FUNCTION total_area_produtor (p_id_produtor IN NUMBER) RETURN NUMBER;

    -- Procedure: gera recomendacao para alerta
    PROCEDURE gerar_recomendacao (
        p_id_propriedade IN NUMBER,
        p_id_alerta      IN NUMBER,
        p_tp_alerta      IN VARCHAR2
    );

    -- Procedure: relatorio resumido de uma propriedade
    PROCEDURE relatorio_propriedade (p_id_propriedade IN NUMBER);

    -- Procedure: resolve todos alertas pendentes de uma propriedade
    PROCEDURE resolver_alertas (
        p_id_propriedade IN NUMBER,
        p_tp_alerta      IN VARCHAR2 DEFAULT NULL
    );

END PKG_AGROSAT;
/

-- Package Body
CREATE OR REPLACE PACKAGE BODY PKG_AGROSAT AS

    -- ----------------------------------------------------
    FUNCTION classificar_ndvi (p_ndvi IN NUMBER) RETURN VARCHAR2 IS
        v_class VARCHAR2(50);
    BEGIN
        IF p_ndvi IS NULL THEN
            v_class := 'SEM DADOS';
        ELSIF p_ndvi >= C_NDVI_MODERADO THEN
            v_class := 'SAUDAVEL';
        ELSIF p_ndvi >= C_NDVI_ESTRESSADO THEN
            v_class := 'MODERADO';
        ELSIF p_ndvi >= C_NDVI_CRITICO THEN
            v_class := 'ESTRESSADO';
        ELSE
            v_class := 'CRITICO';
        END IF;
        RETURN v_class;
    EXCEPTION
        WHEN OTHERS THEN RETURN 'ERRO';
    END classificar_ndvi;

    -- ----------------------------------------------------
    FUNCTION total_area_produtor (p_id_produtor IN NUMBER) RETURN NUMBER IS
        v_area NUMBER;
    BEGIN
        SELECT NVL(SUM(nr_area_ha), 0)
          INTO v_area
          FROM TB_PROPRIEDADE
         WHERE id_produtor = p_id_produtor
           AND tp_status   = 'ATIVA';
        RETURN v_area;
    EXCEPTION
        WHEN OTHERS THEN RETURN 0;
    END total_area_produtor;

    -- ----------------------------------------------------
    PROCEDURE gerar_recomendacao (
        p_id_propriedade IN NUMBER,
        p_id_alerta      IN NUMBER,
        p_tp_alerta      IN VARCHAR2
    ) IS
        v_ds_rec  VARCHAR2(500);
        v_ds_acao VARCHAR2(300);
        v_existe  NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_existe FROM TB_RECOMENDACAO WHERE id_alerta = p_id_alerta;
        IF v_existe > 0 THEN
            DBMS_OUTPUT.PUT_LINE('[PKG] Alerta ' || p_id_alerta || ' ja possui recomendacao.');
            RETURN;
        END IF;

        IF    p_tp_alerta = 'NDVI_BAIXO'    THEN v_ds_rec := 'NDVI abaixo do limite';             v_ds_acao := 'Vistoria imediata e avaliacao de replantio';
        ELSIF p_tp_alerta = 'STRESS_HIDRICO' THEN v_ds_rec := 'Stress hidrico detectado';          v_ds_acao := 'Aumentar irrigacao e checar sistema hidrico';
        ELSIF p_tp_alerta = 'RISCO_SECA'    THEN v_ds_rec := 'Risco de seca';                      v_ds_acao := 'Acionar reserva hidrica de emergencia';
        ELSIF p_tp_alerta = 'RISCO_GEADA'   THEN v_ds_rec := 'Risco de geada';                     v_ds_acao := 'Instalar protecao termica urgente';
        ELSIF p_tp_alerta = 'RISCO_PRAGA'   THEN v_ds_rec := 'Risco de praga';                     v_ds_acao := 'Aplicar defensivo preventivo';
        ELSE                                      v_ds_rec := 'Alerta identificado';                v_ds_acao := 'Acionar agronomo responsavel';
        END IF;

        INSERT INTO TB_RECOMENDACAO
            (id_recomendacao, id_propriedade, id_alerta, ds_recomendacao, ds_acao, dt_gerada, fl_lida)
        VALUES (SQ_RECOMENDACAO.NEXTVAL, p_id_propriedade, p_id_alerta, v_ds_rec, v_ds_acao, SYSDATE, 0);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('[PKG] Recomendacao gerada - Alerta: ' || p_id_alerta);
    EXCEPTION
        WHEN OTHERS THEN ROLLBACK; DBMS_OUTPUT.PUT_LINE('[PKG.gerar_recomendacao] ERRO: ' || SQLERRM);
    END gerar_recomendacao;

    -- ----------------------------------------------------
    PROCEDURE relatorio_propriedade (p_id_propriedade IN NUMBER) IS
        v_nm_prop      TB_PROPRIEDADE.nm_propriedade%TYPE;
        v_cultura      TB_PROPRIEDADE.tp_cultura%TYPE;
        v_area         TB_PROPRIEDADE.nr_area_ha%TYPE;
        v_ndvi         NUMBER;
        v_alertas_ab   NUMBER;
        v_class        VARCHAR2(50);
    BEGIN
        SELECT nm_propriedade, tp_cultura, nr_area_ha
          INTO v_nm_prop, v_cultura, v_area
          FROM TB_PROPRIEDADE
         WHERE id_propriedade = p_id_propriedade;

        SELECT NVL(nr_ndvi, 0) INTO v_ndvi
          FROM TB_LEITURA_SATELITAL
         WHERE id_propriedade = p_id_propriedade
           AND dt_leitura = (SELECT MAX(dt_leitura)
                               FROM TB_LEITURA_SATELITAL
                              WHERE id_propriedade = p_id_propriedade);

        SELECT COUNT(*) INTO v_alertas_ab
          FROM TB_ALERTA
         WHERE id_propriedade = p_id_propriedade
           AND fl_resolvido   = 0;

        v_class := classificar_ndvi(v_ndvi);

        DBMS_OUTPUT.PUT_LINE('=== RELATORIO: ' || v_nm_prop || ' ===');
        DBMS_OUTPUT.PUT_LINE('Cultura  : ' || v_cultura || ' | Area: ' || v_area || ' ha');
        DBMS_OUTPUT.PUT_LINE('NDVI     : ' || v_ndvi   || ' (' || v_class || ')');
        DBMS_OUTPUT.PUT_LINE('Alertas abertos: ' || v_alertas_ab);
        DBMS_OUTPUT.PUT_LINE('=====================================');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('[PKG] Propriedade ' || p_id_propriedade || ' nao encontrada.');
        WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('[PKG.relatorio] ERRO: ' || SQLERRM);
    END relatorio_propriedade;

    -- ----------------------------------------------------
    PROCEDURE resolver_alertas (
        p_id_propriedade IN NUMBER,
        p_tp_alerta      IN VARCHAR2 DEFAULT NULL
    ) IS
        v_qtd NUMBER;
    BEGIN
        IF p_tp_alerta IS NULL THEN
            UPDATE TB_ALERTA SET fl_resolvido = 1, dt_resolucao = SYSDATE
             WHERE id_propriedade = p_id_propriedade AND fl_resolvido = 0;
        ELSE
            UPDATE TB_ALERTA SET fl_resolvido = 1, dt_resolucao = SYSDATE
             WHERE id_propriedade = p_id_propriedade AND tp_alerta = p_tp_alerta AND fl_resolvido = 0;
        END IF;
        v_qtd := SQL%ROWCOUNT;
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('[PKG] ' || v_qtd || ' alerta(s) resolvido(s) - Prop: ' || p_id_propriedade);
    EXCEPTION
        WHEN OTHERS THEN ROLLBACK; DBMS_OUTPUT.PUT_LINE('[PKG.resolver_alertas] ERRO: ' || SQLERRM);
    END resolver_alertas;

END PKG_AGROSAT;
/

-- Teste da package
PROMPT >>> Testando package PKG_AGROSAT...

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== TESTE PACKAGE PKG_AGROSAT ===');
    DBMS_OUTPUT.PUT_LINE('NDVI 0.80 -> ' || PKG_AGROSAT.classificar_ndvi(0.80));
    DBMS_OUTPUT.PUT_LINE('NDVI 0.60 -> ' || PKG_AGROSAT.classificar_ndvi(0.60));
    DBMS_OUTPUT.PUT_LINE('NDVI 0.25 -> ' || PKG_AGROSAT.classificar_ndvi(0.25));
    DBMS_OUTPUT.PUT_LINE('Area produtor 1 -> ' || PKG_AGROSAT.total_area_produtor(1) || ' ha');
    DBMS_OUTPUT.PUT_LINE('Area produtor 6 -> ' || PKG_AGROSAT.total_area_produtor(6) || ' ha');

    PKG_AGROSAT.relatorio_propriedade(1);
    PKG_AGROSAT.relatorio_propriedade(4);
    PKG_AGROSAT.relatorio_propriedade(7);
END;
/

-- ============================================================
-- 11. RELATORIOS SQL COM JOIN (5 relatorios)
-- ============================================================

PROMPT >>> Executando relatorios SQL com JOIN...

-- ----------------------------------------------------------
-- RELATORIO 1: Visao geral - Propriedades com producao,
--              produtor, cooperativa e ultima leitura NDVI
-- ----------------------------------------------------------
PROMPT --- Relatorio 1: Visao geral das propriedades ---

SELECT
    p.id_propriedade,
    p.nm_propriedade,
    p.tp_cultura,
    p.nr_area_ha          AS area_ha,
    p.tp_status,
    u.nm_usuario          AS nm_produtor,
    NVL(c.nm_cooperativa, 'Sem cooperativa') AS nm_cooperativa,
    l.nr_ndvi             AS ultimo_ndvi,
    FNC_CLASSIFICAR_NDVI(l.nr_ndvi) AS status_ndvi,
    l.dt_leitura          AS dt_ultima_leitura
FROM TB_PROPRIEDADE p
JOIN TB_PRODUTOR    pr ON p.id_produtor    = pr.id_produtor
JOIN TB_USUARIO     u  ON pr.id_usuario    = u.id_usuario
LEFT JOIN TB_COOPERATIVA    c  ON p.id_cooperativa  = c.id_cooperativa
LEFT JOIN TB_LEITURA_SATELITAL l ON p.id_propriedade = l.id_propriedade
    AND l.dt_leitura = (
        SELECT MAX(dt_leitura)
          FROM TB_LEITURA_SATELITAL
         WHERE id_propriedade = p.id_propriedade
    )
ORDER BY p.tp_status, l.nr_ndvi ASC NULLS LAST;

-- ----------------------------------------------------------
-- RELATORIO 2: Alertas ativos com detalhes da propriedade
--              e produtor responsavel
-- ----------------------------------------------------------
PROMPT --- Relatorio 2: Alertas ativos por propriedade ---

SELECT
    a.id_alerta,
    p.nm_propriedade,
    p.tp_cultura,
    u.nm_usuario       AS nm_produtor,
    u.nr_telefone      AS contato,
    a.tp_alerta,
    a.tp_nivel,
    a.ds_alerta,
    a.dt_alerta,
    TRUNC(SYSDATE - a.dt_alerta) AS dias_aberto,
    NVL(c.nm_cooperativa, 'Sem cooperativa') AS nm_cooperativa
FROM TB_ALERTA a
JOIN TB_PROPRIEDADE p  ON a.id_propriedade = p.id_propriedade
JOIN TB_PRODUTOR    pr ON p.id_produtor    = pr.id_produtor
JOIN TB_USUARIO     u  ON pr.id_usuario    = u.id_usuario
LEFT JOIN TB_COOPERATIVA c ON p.id_cooperativa = c.id_cooperativa
WHERE a.fl_resolvido = 0
ORDER BY
    CASE a.tp_nivel WHEN 'CRITICO' THEN 1 ELSE 2 END,
    a.dt_alerta ASC;

-- ----------------------------------------------------------
-- RELATORIO 3: Historico de leituras satelitais com
--              classificacao automatica de NDVI
-- ----------------------------------------------------------
PROMPT --- Relatorio 3: Historico de leituras satelitais ---

SELECT
    l.id_leitura,
    p.nm_propriedade,
    p.tp_cultura,
    l.dt_leitura,
    l.nr_ndvi,
    FNC_CLASSIFICAR_NDVI(l.nr_ndvi) AS status_ndvi,
    l.nr_umidade_solo   AS umidade_pct,
    l.nr_precipitacao   AS precip_mm,
    l.nr_temp_max       AS temp_max_c,
    l.nr_temp_min       AS temp_min_c,
    l.tp_fonte
FROM TB_LEITURA_SATELITAL l
JOIN TB_PROPRIEDADE p ON l.id_propriedade = p.id_propriedade
ORDER BY l.dt_leitura DESC, p.nm_propriedade;

-- ----------------------------------------------------------
-- RELATORIO 4: Recomendacoes pendentes com alerta
--              e propriedade associados
-- ----------------------------------------------------------
PROMPT --- Relatorio 4: Recomendacoes pendentes ---

SELECT
    r.id_recomendacao,
    p.nm_propriedade,
    p.tp_cultura,
    u.nm_usuario        AS nm_produtor,
    a.tp_alerta,
    a.tp_nivel,
    r.ds_recomendacao,
    r.ds_acao,
    r.dt_gerada,
    TRUNC(SYSDATE - r.dt_gerada) AS dias_pendente
FROM TB_RECOMENDACAO r
JOIN TB_PROPRIEDADE p  ON r.id_propriedade = p.id_propriedade
JOIN TB_PRODUTOR    pr ON p.id_produtor    = pr.id_produtor
JOIN TB_USUARIO     u  ON pr.id_usuario    = u.id_usuario
LEFT JOIN TB_ALERTA a  ON r.id_alerta      = a.id_alerta
WHERE r.fl_lida = 0
ORDER BY
    CASE a.tp_nivel WHEN 'CRITICO' THEN 1 ELSE 2 END NULLS LAST,
    r.dt_gerada ASC;

-- ----------------------------------------------------------
-- RELATORIO 5: Painel gerencial por cooperativa -
--              NDVI medio, area total, alertas e
--              total de propriedades
-- ----------------------------------------------------------
PROMPT --- Relatorio 5: Painel gerencial por cooperativa ---

SELECT
    NVL(c.nm_cooperativa, 'Sem cooperativa')    AS cooperativa,
    NVL(c.ds_estado, '--')                       AS estado,
    COUNT(DISTINCT p.id_propriedade)             AS qtd_propriedades,
    SUM(p.nr_area_ha)                            AS area_total_ha,
    ROUND(AVG(l.nr_ndvi), 4)                     AS ndvi_medio,
    FNC_CLASSIFICAR_NDVI(AVG(l.nr_ndvi))         AS status_geral,
    COUNT(DISTINCT CASE WHEN a.fl_resolvido = 0 THEN a.id_alerta END)   AS alertas_abertos,
    COUNT(DISTINCT CASE WHEN a.tp_nivel = 'CRITICO'
                         AND a.fl_resolvido = 0 THEN a.id_alerta END)   AS criticos_abertos
FROM TB_PROPRIEDADE p
LEFT JOIN TB_COOPERATIVA       c  ON p.id_cooperativa  = c.id_cooperativa
LEFT JOIN TB_LEITURA_SATELITAL l  ON p.id_propriedade  = l.id_propriedade
LEFT JOIN TB_ALERTA            a  ON p.id_propriedade  = a.id_propriedade
WHERE p.tp_status = 'ATIVA'
GROUP BY c.nm_cooperativa, c.ds_estado
ORDER BY ndvi_medio ASC NULLS LAST;

PROMPT ===================================================
PROMPT INSTALACAO DO AGROSAT CONCLUIDA COM SUCESSO!
PROMPT ===================================================
PROMPT.
PROMPT RESUMO DO QUE FOI CRIADO:
PROMPT   - 8 tabelas relacionais
PROMPT   - 8 sequences
PROMPT   - 8 indices
PROMPT   - 80+ registros de teste
PROMPT   - 6 blocos anonimos (com excecoes)
PROMPT   - 4 estruturas condicionais (IF/ELSIF/ELSE)
PROMPT   - 4 estruturas de repeticao (WHILE, FOR, LOOP..EXIT)
PROMPT   - 4 cursores explicitos
PROMPT   - 2 procedures standalone
PROMPT   - 2 functions standalone
PROMPT   - 3 triggers
PROMPT   - 1 package (PKG_AGROSAT) com 5 subprogramas
PROMPT   - 5 relatorios SQL com JOIN
PROMPT ===================================================
