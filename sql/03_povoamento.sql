-- =============================================================================
-- Stage DB - Etapa 4: Povoamento do Banco de Dados
-- Minimo exigido: >= 5 registros em CADA uma das 15 tabelas
-- =============================================================================

-- 1. ORGANIZADOR (10 registros: 1..5 Pessoa Fisica, 6..10 Pessoa Juridica)
INSERT INTO organizador (id_organizador, email, telefone) VALUES
(1,  'ana.souza@eventosbh.com.br',       '(31) 99111-1001'),
(2,  'bruno.lima@produtoracultural.br',  '(31) 99222-2002'),
(3,  'carla.mendes@esportemg.org.br',    '(31) 99333-3003'),
(4,  'diego.ferreira@acadcefet.edu.br',  '(31) 99444-4004'),
(5,  'elena.rocha@palcominas.com.br',    '(31) 99555-5005'),
(6,  'contato@horizonteproducoes.com.br','(31) 3222-6006'),
(7,  'eventos@federacaomgesportes.org',  '(31) 3222-7007'),
(8,  'diretoria@institutotecmg.edu.br',  '(31) 3222-8008'),
(9,  'producao@artesgerais.com.br',      '(31) 3222-9009'),
(10, 'gestao@expominasfeiras.com.br',    '(31) 3222-1010');
SELECT setval(pg_get_serial_sequence('organizador', 'id_organizador'), 10);

-- 2. PESSOA_FISICA (5 registros)
INSERT INTO pessoa_fisica (cpf, nome, id_organizador) VALUES
('11122233301', 'Ana Beatriz Souza',        1),
('22233344402', 'Bruno Henrique Lima',      2),
('33344455503', 'Carla Cristina Mendes',    3),
('44455566604', 'Diego Augusto Ferreira',   4),
('55566677705', 'Elena Martins Rocha',      5);

-- 3. PESSOA_JURIDICA (5 registros)
INSERT INTO pessoa_juridica (cnpj, razao_social, id_organizador) VALUES
('12345678000101', 'Horizonte Producoes Culturais Ltda',    6),
('23456789000102', 'Federacao Mineira de Esportes Amadores',7),
('34567890000103', 'Instituto de Tecnologia de Minas Gerais',8),
('45678901000104', 'Artes Gerais Entretenimento S.A.',      9),
('56789012000105', 'ExpoMinas Feiras e Congressos Ltda',   10);

-- 4. LOCAL_EVENTO (6 registros)
INSERT INTO local_evento (cod_local, nome_local, capacidade_max, rua, numero, bairro, cidade) VALUES
(1, 'Auditorio Principal CEFET-MG',  450, 'Av. Amazonas',              '7675', 'Nova Gameleira', 'Belo Horizonte'),
(2, 'Teatro Palacio das Artes',     1200, 'Av. Afonso Pena',           '1537', 'Centro',         'Belo Horizonte'),
(3, 'Ginasio Poliesportivo Pampulha',800, 'Av. Presidente Carlos Luz', '4200', 'Pampulha',       'Belo Horizonte'),
(4, 'Centro de Convencoes Expominas',3000,'Av. Amazonas',              '6200', 'Gameleira',      'Belo Horizonte'),
(5, 'Espaco Cultural Savassi',       300, 'Rua Pernambuco',            '1020', 'Savassi',        'Belo Horizonte'),
(6, 'Parque Municipal Arena Aberta', 1500,'Av. Afonso Pena',           '1377', 'Centro',         'Belo Horizonte');
SELECT setval(pg_get_serial_sequence('local_evento', 'cod_local'), 6);

-- 5. EVENTO (20 registros: 5 ARTISTICO, 5 ESPORTIVO, 5 ACADEMICO, 5 OUTROS)
INSERT INTO evento (cod_evento, titulo, data_inicio, data_fim, vagas_totais, valor_inscricao, tipo_evento, id_organizador, cod_local) VALUES
-- 5 Eventos Artisticos (1..5)
(1,  'Festival de Jazz de Inverno BH',       '2026-07-10', '2026-07-12', 400, 120.00, 'ARTISTICO', 6, 2),
(2,  'Mostra de Teatro Contemporaneo',       '2026-08-05', '2026-08-07', 250,  60.00, 'ARTISTICO', 2, 5),
(3,  'Noite do Rock Independente 18+',       '2026-08-22', '2026-08-22', 300,  80.00, 'ARTISTICO', 9, 5),
(4,  'Sarau de Poesia e Musica Acustica',    '2026-09-04', '2026-09-05', 200,   0.00, 'ARTISTICO', 5, 5),
(5,  'Orquestra Sinfonica no Parque',        '2026-09-19', '2026-09-20',1000,   0.00, 'ARTISTICO', 1, 6),
-- 5 Eventos Esportivos (6..10)
(6,  'Copa Universitaria de Futsal MG',      '2026-07-18', '2026-07-20', 500,  45.00, 'ESPORTIVO', 7, 3),
(7,  'Torneio Aberto de Xadrez Rapido',      '2026-08-14', '2026-08-15', 180,  30.00, 'ESPORTIVO', 3, 1),
(8,  'Circuito Mineiro de Volei de Quadra',  '2026-09-11', '2026-09-13', 600,  50.00, 'ESPORTIVO', 7, 3),
(9,  'Corrida Noturna da Pampulha 10K',      '2026-10-03', '2026-10-03',1200,  90.00, 'ESPORTIVO', 3, 6),
(10, 'Campeonato Intercursos de Tenis Mesa', '2026-10-16', '2026-10-17', 200,   0.00, 'ESPORTIVO', 1, 3),
-- 5 Eventos Academicos (11..15)
(11, 'Simposio Mineiro de Banco de Dados',   '2026-08-10', '2026-08-12', 400,  75.00, 'ACADEMICO', 8, 1),
(12, 'Semana de Engenharia de Computacao',   '2026-09-21', '2026-09-25', 450,   0.00, 'ACADEMICO', 4, 1),
(13, 'Congresso de Inteligencia Artificial', '2026-10-07', '2026-10-09', 800, 150.00, 'ACADEMICO', 8, 4),
(14, 'Coloquio de Sistemas Distribuidos',    '2026-10-20', '2026-10-21', 300,  40.00, 'ACADEMICO', 4, 1),
(15, 'Encontro de Iniciacao Cientifica MG',  '2026-11-04', '2026-11-06', 420,   0.00, 'ACADEMICO', 8, 1),
-- 5 Eventos Outros (16..20)
(16, 'Feira de Profissoes e Carreiras Tech', '2026-08-28', '2026-08-29',1500,   0.00, 'OUTROS',   10, 4),
(17, 'Encontro Beneficente Solidario BH',    '2026-09-26', '2026-09-26', 600,  25.00, 'OUTROS',    1, 6),
(18, 'Expo Startups e Inovacao Minas',       '2026-10-12', '2026-10-14',2000, 110.00, 'OUTROS',   10, 4),
(19, 'Feira de Economia Criativa e Design',  '2026-10-30', '2026-11-01', 300,   0.00, 'OUTROS',    6, 5),
(20, 'Encontro de Comunidades Open Source',  '2026-11-14', '2026-11-15', 350,   0.00, 'OUTROS',    4, 1);
SELECT setval(pg_get_serial_sequence('evento', 'cod_evento'), 20);

-- 6. EVENTO_ARTISTICO (5 registros)
INSERT INTO evento_artistico (cod_evento, classificacao_etaria, genero_artistico) VALUES
(1, 12, 'Jazz Instrumental'),
(2, 14, 'Teatro Contemporaneo'),
(3, 18, 'Rock Alternativo'),
(4,  0, 'Poesia e MPB Acustica'),
(5,  0, 'Musica Erudita Sinfonica');

-- 7. EVENTO_ESPORTIVO (5 registros)
INSERT INTO evento_esportivo (cod_evento, modalidade, categoria) VALUES
(6,  'Futsal',        'Universitario Masculino e Feminino'),
(7,  'Xadrez Rapido', 'Absoluto Aberto'),
(8,  'Voleibol',      'Adulto Estadual'),
(9,  'Atletismo 10K', 'Geral Amador'),
(10, 'Tenis de Mesa', 'Estudantil Intercursos');

-- 8. EVENTO_ACADEMICO (5 registros)
INSERT INTO evento_academico (cod_evento, area_conhecimento, carga_horaria) VALUES
(11, 'Sistemas de Banco de Dados',       24),
(12, 'Engenharia de Computacao',         40),
(13, 'Inteligencia Artificial e Dados',  30),
(14, 'Sistemas Distribuidos e Redes',    16),
(15, 'Pesquisa Cientifica Multidisciplinar', 20);

-- 9. EVENTO_OUTROS (5 registros)
INSERT INTO evento_outros (cod_evento, descricao_tipo) VALUES
(16, 'Feira de Estagios, Trainees e Orientacao de Carreira'),
(17, 'Acao Beneficente com Arrecadacao de Alimentos'),
(18, 'Exposicao Corporativa de Startups e Investidores'),
(19, 'Feira de Artesanato, Design e Empreendedorismo Local'),
(20, 'Encontro Comunitario de Software Livre e Colaboracao');

-- 10. CATALOGO_ATIVIDADE (10 registros - reutilizaveis em multiplos eventos)
INSERT INTO catalogo_atividade (cod_catalogo, nome_atividade, descricao) VALUES
(1,  'Palestra de Abertura',             'Conferencia inaugural com convidados principais do evento.'),
(2,  'Minicurso de SQL e Modelagem',     'Oficina pratica de modelagem conceitual, normalizacao e PostgreSQL.'),
(3,  'Mesa-Redonda com Especialistas',   'Debate mediado sobre tendencias e desafios praticos da area.'),
(4,  'Sessao de Apresentacao de Artigos','Exposicao oral de pesquisas cientificas selecionadas.'),
(5,  'Show Musical Principal',           'Apresentacao principal no palco central com banda completa.'),
(6,  'Oficina de Expressao Cenica',      'Atividade pratica de dramaturgia e improvisacao teatral.'),
(7,  'Fase Classificatoria em Grupos',   'Rodada inicial de partidas eliminatorias e pontuacao.'),
(8,  'Final e Cerimonia de Premiacao',   'Disputa decisiva seguida de entrega de trofeus e medalhas.'),
(9,  'Workshop de Carreira e Portfolio', 'Orientacao pratica sobre curriculo, GitHub e entrevistas tecnicas.'),
(10, 'Painel de Startups e Pitch',       'Apresentacao relampago de projetos inovadores para banca avaliadora.');
SELECT setval(pg_get_serial_sequence('catalogo_atividade', 'cod_catalogo'), 10);

-- 11. ATIVIDADE (18 registros em multiplos eventos, reutilizando itens do catalogo)
INSERT INTO atividade (cod_evento, num_atividade, data_atividade, sala_espaco, hora_inicio, hora_fim, cod_catalogo) VALUES
-- Evento 1 (Festival de Jazz)
(1,  1, '2026-07-10', 'Palco Principal',   '19:00', '20:30', 1),
(1,  2, '2026-07-11', 'Palco Principal',   '20:00', '22:30', 5),
-- Evento 2 (Teatro)
(2,  1, '2026-08-05', 'Sala Cenica A',     '14:00', '17:00', 6),
-- Evento 3 (Rock 18+)
(3,  1, '2026-08-22', 'Arena Savassi',     '21:00', '23:45', 5),
-- Evento 6 (Copa de Futsal)
(6,  1, '2026-07-18', 'Quadra Central',    '09:00', '12:00', 7),
(6,  2, '2026-07-20', 'Quadra Central',    '15:00', '18:00', 8),
-- Evento 7 (Xadrez)
(7,  1, '2026-08-14', 'Salao Nobre',       '10:00', '13:00', 7),
(7,  2, '2026-08-15', 'Salao Nobre',       '14:00', '17:00', 8),
-- Evento 11 (Simposio de BD)
(11, 1, '2026-08-10', 'Auditorio A',       '09:00', '11:00', 1),
(11, 2, '2026-08-11', 'Lab Informatica 03','14:00', '18:00', 2),
(11, 3, '2026-08-12', 'Auditorio A',       '10:00', '12:00', 3),
-- Evento 12 (Semana Eng. Computacao)
(12, 1, '2026-09-21', 'Auditorio Principal','08:30','10:30', 1),
(12, 2, '2026-09-22', 'Lab Informatica 01','13:30', '17:30', 2),
(12, 3, '2026-09-24', 'Sala 204',          '15:00', '17:00', 9),
-- Evento 13 (Congresso de IA)
(13, 1, '2026-10-07', 'Pavilhao 1',        '09:30', '11:30', 1),
(13, 2, '2026-10-08', 'Sala Conferencia B','14:00', '17:00', 4),
-- Evento 16 (Feira de Profissoes)
(16, 1, '2026-08-28', 'Pavilhao 2',        '10:00', '12:00', 9),
-- Evento 18 (Expo Startups)
(18, 1, '2026-10-13', 'Arena Inovacao',    '16:00', '19:00', 10);

-- 12. PARTICIPANTE (10 registros - inclui menor de idade CPF ...010 para testar RN06!)
INSERT INTO participante (cpf, nome, email, data_nascimento) VALUES
('10020030001', 'Caio Cesar Nascimento',   'caio.nascimento@aluno.cefetmg.br',  '2004-05-12'),
('10020030002', 'Gabriel Massensine',      'gabriel.massensine@aluno.cefetmg.br','2004-08-20'),
('10020030003', 'Vitor de Oliveira Silva', 'vitor.oliveira@aluno.cefetmg.br',   '2003-11-03'),
('10020030004', 'Mariana Costa Almeida',   'mariana.almeida@gmail.com',         '2001-02-18'),
('10020030005', 'Lucas Eduardo Pereira',   'lucas.pereira@outlook.com',         '1999-09-25'),
('10020030006', 'Fernanda Ribeiro Gomes',  'fernanda.gomes@ufmg.br',            '1996-04-30'),
('10020030007', 'Rafael Henrique Dias',    'rafael.dias@techbh.com.br',         '1994-12-10'),
('10020030008', 'Juliana Alves Teixeira',  'juliana.teixeira@gmail.com',        '2002-07-07'),
('10020030009', 'Pedro Henrique Santos',   'pedro.santos@esporte.org.br',       '2000-01-15'),
('10020030010', 'Sofia Martins Oliveira',  'sofia.oliveira@escola.mg.gov.br',   '2010-06-14');

-- 13. INSCREVE (24 registros - deixa propositalmente alguns eventos sem inscritos para o LEFT OUTER JOIN!)
--     Note que em eventos gratuitos (4, 10, 12, 16, 20), o trigger define status_pagamento = 'ISENTO' automaticamente.
INSERT INTO inscreve (cod_evento, cpf_participante, data_inscricao, status_pagamento) VALUES
-- Evento 1 (Jazz - R$120)
(1,  '10020030001', '2026-06-15', 'PAGO'),
(1,  '10020030004', '2026-06-18', 'PAGO'),
(1,  '10020030008', '2026-06-20', 'PENDENTE'),
-- Evento 2 (Teatro - R$60)
(2,  '10020030004', '2026-07-20', 'PAGO'),
(2,  '10020030008', '2026-07-22', 'PAGO'),
-- Evento 3 (Rock 18+ - R$80)
(3,  '10020030005', '2026-08-01', 'PAGO'),
(3,  '10020030007', '2026-08-02', 'PAGO'),
-- Evento 6 (Futsal - R$45)
(6,  '10020030002', '2026-07-01', 'PAGO'),
(6,  '10020030009', '2026-07-02', 'PAGO'),
-- Evento 7 (Xadrez - R$30)
(7,  '10020030003', '2026-08-01', 'PAGO'),
(7,  '10020030010', '2026-08-03', 'PAGO'),
-- Evento 11 (Simposio BD - R$75) -> 5 inscritos ativos!
(11, '10020030001', '2026-07-15', 'PAGO'),
(11, '10020030002', '2026-07-16', 'PAGO'),
(11, '10020030003', '2026-07-17', 'PAGO'),
(11, '10020030006', '2026-07-18', 'PAGO'),
(11, '10020030007', '2026-07-19', 'PENDENTE'),
-- Evento 12 (Semana Eng. Comp - Gratuito -> vira ISENTO pelo trigger!)
(12, '10020030001', '2026-09-01', 'PENDENTE'),
(12, '10020030002', '2026-09-02', 'PENDENTE'),
(12, '10020030003', '2026-09-03', 'PENDENTE'),
(12, '10020030004', '2026-09-05', 'CANCELADO'),
-- Evento 13 (Congresso IA - R$150)
(13, '10020030006', '2026-09-15', 'PAGO'),
(13, '10020030007', '2026-09-16', 'PAGO'),
-- Evento 16 (Feira Profissoes - Gratuito -> ISENTO)
(16, '10020030001', '2026-08-10', 'ISENTO'),
-- Evento 18 (Expo Startups - R$110)
(18, '10020030005', '2026-09-25', 'PAGO');

-- 14. PARTICIPA (16 registros - apenas inscritos PAGO ou ISENTO; alguns com presenca='N')
INSERT INTO participa (cod_evento, num_atividade, cpf_participante, papel, presenca) VALUES
(1,  1, '10020030001', 'OUVINTE',     'S'),
(1,  2, '10020030004', 'OUVINTE',     'S'),
(2,  1, '10020030008', 'ARTISTA',     'S'),
(3,  1, '10020030005', 'OUVINTE',     'N'),
(6,  1, '10020030002', 'COMPETIDOR',  'S'),
(6,  2, '10020030009', 'COMPETIDOR',  'S'),
(7,  1, '10020030003', 'COMPETIDOR',  'S'),
(7,  2, '10020030010', 'COMPETIDOR',  'N'),
(11, 1, '10020030001', 'OUVINTE',     'S'),
(11, 2, '10020030001', 'OUVINTE',     'S'),
(11, 2, '10020030002', 'OUVINTE',     'S'),
(11, 2, '10020030003', 'OUVINTE',     'N'),
(11, 3, '10020030006', 'PALESTRANTE', 'S'),
(12, 2, '10020030002', 'MEDIADOR',    'S'),
(13, 2, '10020030006', 'PALESTRANTE', 'S'),
(18, 1, '10020030005', 'PALESTRANTE', 'S');

-- 15. CERTIFICADO (8 registros - somente para participacoes com presenca = 'S')
INSERT INTO certificado (cod_evento, num_atividade, cpf_participante, cod_validacao, data_emissao, carga_horaria) VALUES
(1,  1, '10020030001', 'STG-2026-0001-JAZZ', '2026-07-13', 1.50),
(2,  1, '10020030008', 'STG-2026-0002-TEAT', '2026-08-08', 3.00),
(6,  2, '10020030009', 'STG-2026-0003-FUTS', '2026-07-21', 3.00),
(11, 1, '10020030001', 'STG-2026-0004-SBDA', '2026-08-13', 2.00),
(11, 2, '10020030001', 'STG-2026-0005-SBDM', '2026-08-13', 4.00),
(11, 2, '10020030002', 'STG-2026-0006-SBDM', '2026-08-13', 4.00),
(11, 3, '10020030006', 'STG-2026-0007-SBDP', '2026-08-13', 2.00),
(12, 2, '10020030002', 'STG-2026-0008-SECM', '2026-09-26', 4.00);
