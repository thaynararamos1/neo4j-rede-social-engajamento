// =====================================================================
// GRAFO DE REDE SOCIAL: ENGAJAMENTO E CONEXÕES  (Neo4j 5.x)
// Script completo: constraints + índices + nós + relacionamentos.
// Como usar: cole tudo no Neo4j Browser / AuraDB Query e execute.
// O script é idempotente (usa MERGE): pode rodar mais de uma vez.
// =====================================================================

// ---------------------------------------------------------------------
// 0) (Opcional) Limpar o banco antes de recarregar. CUIDADO: apaga tudo.
// ---------------------------------------------------------------------
// MATCH (n) DETACH DELETE n;

// ---------------------------------------------------------------------
// 1) CONSTRAINTS E ÍNDICES
// ---------------------------------------------------------------------
CREATE CONSTRAINT usuario_id IF NOT EXISTS FOR (n:Usuario) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT post_id IF NOT EXISTS FOR (n:Post) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT hashtag_nome IF NOT EXISTS FOR (n:Hashtag) REQUIRE n.nome IS UNIQUE;
// Índices extras para acelerar filtros por data (desempenho)
CREATE INDEX usuario_data_cadastro IF NOT EXISTS FOR (n:Usuario) ON (n.data_cadastro);
CREATE INDEX post_data IF NOT EXISTS FOR (n:Post) ON (n.data);

// ---------------------------------------------------------------------
// 2) NÓS
// ---------------------------------------------------------------------

// Usuários (20)
UNWIND [
  {id: 'u1', nome: 'Ana', cidade: 'São Paulo', data_cadastro: '2025-08-02'},
  {id: 'u2', nome: 'Bruno', cidade: 'Rio de Janeiro', data_cadastro: '2022-08-17'},
  {id: 'u3', nome: 'Carla', cidade: 'Belo Horizonte', data_cadastro: '2022-02-21'},
  {id: 'u4', nome: 'Diego', cidade: 'Curitiba', data_cadastro: '2026-09-17'},
  {id: 'u5', nome: 'Elisa', cidade: 'Porto Alegre', data_cadastro: '2023-07-18'},
  {id: 'u6', nome: 'Felipe', cidade: 'Recife', data_cadastro: '2023-05-17'},
  {id: 'u7', nome: 'Gabriela', cidade: 'Salvador', data_cadastro: '2026-07-13'},
  {id: 'u8', nome: 'Henrique', cidade: 'Fortaleza', data_cadastro: '2022-10-13'},
  {id: 'u9', nome: 'Isabela', cidade: 'Campinas', data_cadastro: '2022-07-29'},
  {id: 'u10', nome: 'João', cidade: 'Goiânia', data_cadastro: '2026-09-09'},
  {id: 'u11', nome: 'Karina', cidade: 'Brasília', data_cadastro: '2025-01-21'},
  {id: 'u12', nome: 'Lucas', cidade: 'Manaus', data_cadastro: '2022-06-28'},
  {id: 'u13', nome: 'Marina', cidade: 'Florianópolis', data_cadastro: '2026-08-29'},
  {id: 'u14', nome: 'Nicolas', cidade: 'Vitória', data_cadastro: '2024-05-14'},
  {id: 'u15', nome: 'Olívia', cidade: 'Belém', data_cadastro: '2022-03-07'},
  {id: 'u16', nome: 'Pedro', cidade: 'Natal', data_cadastro: '2026-06-18'},
  {id: 'u17', nome: 'Quésia', cidade: 'Maceió', data_cadastro: '2022-07-11'},
  {id: 'u18', nome: 'Rafael', cidade: 'Joinville', data_cadastro: '2026-07-12'},
  {id: 'u19', nome: 'Sofia', cidade: 'Uberlândia', data_cadastro: '2023-04-22'},
  {id: 'u20', nome: 'Tiago', cidade: 'Londrina', data_cadastro: '2026-08-18'}
] AS row
MERGE (u:Usuario {id: row.id})
SET u.nome = row.nome, u.cidade = row.cidade, u.data_cadastro = date(row.data_cadastro);

// Posts (30)
UNWIND [
  {id: 'p1', texto: 'Terminei meu primeiro pipeline de dados em Python', data: '2026-09-18'},
  {id: 'p2', texto: 'Dica: use constraints no Neo4j para evitar nós duplicados', data: '2026-11-26'},
  {id: 'p3', texto: 'Como a IA está mudando a análise de dados', data: '2026-10-30'},
  {id: 'p4', texto: 'Subi meu projeto na nuvem e o custo foi menor do que eu esperava', data: '2026-09-02'},
  {id: 'p5', texto: 'Estudando grafos para recomendação: tudo conecta', data: '2026-10-27'},
  {id: 'p6', texto: 'Power BI ou Python? Depende do problema', data: '2026-09-21'},
  {id: 'p7', texto: 'Meu notebook de análise exploratória ficou pronto', data: '2026-10-14'},
  {id: 'p8', texto: 'Automatizei um relatório e ganhei duas horas por semana', data: '2026-10-19'},
  {id: 'p9', texto: 'Primeira vez usando Cypher e já virei fã', data: '2026-10-17'},
  {id: 'p10', texto: 'Boas práticas de versionamento de dados', data: '2026-09-09'},
  {id: 'p11', texto: 'Que jogo incrível no fim de semana', data: '2026-09-19'},
  {id: 'p12', texto: 'Zerei o jogo que estava na fila há meses', data: '2026-11-12'},
  {id: 'p13', texto: 'Meta do mês: correr 10 km sem parar', data: '2026-11-21'},
  {id: 'p14', texto: 'Campeonato de games da turma começa sábado', data: '2026-09-25'},
  {id: 'p15', texto: 'Treino de hoje rendeu: novo recorde pessoal', data: '2026-11-25'},
  {id: 'p16', texto: 'Alguém mais viciado na nova atualização?', data: '2026-10-08'},
  {id: 'p17', texto: 'Time virou o jogo nos acréscimos', data: '2026-09-16'},
  {id: 'p18', texto: 'Montei meu setup novo para jogar', data: '2026-10-31'},
  {id: 'p19', texto: 'Corrida de rua domingo cedo, quem vai?', data: '2026-10-20'},
  {id: 'p20', texto: 'Melhores jogos cooperativos para jogar com amigos', data: '2026-11-27'},
  {id: 'p21', texto: 'Receita de bolo de cenoura fofinho', data: '2026-11-22'},
  {id: 'p22', texto: 'Roteiro de 5 dias no litoral', data: '2026-11-22'},
  {id: 'p23', texto: 'Descobri um café incrível no centro', data: '2026-10-03'},
  {id: 'p24', texto: 'Fotos do pôr do sol na viagem', data: '2026-10-21'},
  {id: 'p25', texto: 'Massa caseira em 20 minutos', data: '2026-11-12'},
  {id: 'p26', texto: 'Dicas para viajar gastando pouco', data: '2026-10-12'},
  {id: 'p27', texto: 'Feira de rua com os melhores pastéis', data: '2026-09-07'},
  {id: 'p28', texto: 'Trilha de fim de semana com vista linda', data: '2026-10-05'},
  {id: 'p29', texto: 'Meu pão de fermentação natural deu certo', data: '2026-11-14'},
  {id: 'p30', texto: 'Álbum de fotos da última viagem', data: '2026-11-26'}
] AS row
MERGE (p:Post {id: row.id})
SET p.texto = row.texto, p.data = date(row.data);

// Hashtags (11)
UNWIND ['python', 'dados', 'ia', 'nuvem', 'grafos', 'futebol', 'games', 'corrida', 'receitas', 'viagem', 'fotografia'] AS nome
MERGE (:Hashtag {nome: nome});

// ---------------------------------------------------------------------
// 3) RELACIONAMENTOS (as interações carregam propriedades)
// ---------------------------------------------------------------------

// (Usuario)-[:SEGUE {desde}]->(Usuario)   (60 relacionamentos)
UNWIND [
  {seguidor: 'u1', seguido: 'u2', desde: '2025-08-06'},
  {seguidor: 'u1', seguido: 'u3', desde: '2025-08-18'},
  {seguidor: 'u1', seguido: 'u4', desde: '2026-09-26'},
  {seguidor: 'u1', seguido: 'u7', desde: '2026-07-20'},
  {seguidor: 'u2', seguido: 'u1', desde: '2025-08-28'},
  {seguidor: 'u2', seguido: 'u3', desde: '2022-09-15'},
  {seguidor: 'u2', seguido: 'u5', desde: '2023-08-10'},
  {seguidor: 'u3', seguido: 'u1', desde: '2025-08-20'},
  {seguidor: 'u3', seguido: 'u2', desde: '2022-08-27'},
  {seguidor: 'u3', seguido: 'u4', desde: '2026-10-05'},
  {seguidor: 'u3', seguido: 'u8', desde: '2022-11-01'},
  {seguidor: 'u4', seguido: 'u1', desde: '2026-10-11'},
  {seguidor: 'u4', seguido: 'u2', desde: '2026-10-08'},
  {seguidor: 'u4', seguido: 'u6', desde: '2026-10-13'},
  {seguidor: 'u4', seguido: 'u19', desde: '2026-09-27'},
  {seguidor: 'u5', seguido: 'u1', desde: '2025-08-09'},
  {seguidor: 'u5', seguido: 'u2', desde: '2023-07-27'},
  {seguidor: 'u5', seguido: 'u4', desde: '2026-10-15'},
  {seguidor: 'u5', seguido: 'u6', desde: '2023-07-22'},
  {seguidor: 'u6', seguido: 'u1', desde: '2025-08-23'},
  {seguidor: 'u6', seguido: 'u7', desde: '2026-07-29'},
  {seguidor: 'u7', seguido: 'u1', desde: '2026-07-20'},
  {seguidor: 'u7', seguido: 'u2', desde: '2026-07-26'},
  {seguidor: 'u8', seguido: 'u9', desde: '2022-10-22'},
  {seguidor: 'u8', seguido: 'u11', desde: '2025-01-29'},
  {seguidor: 'u8', seguido: 'u13', desde: '2026-08-30'},
  {seguidor: 'u9', seguido: 'u8', desde: '2022-10-30'},
  {seguidor: 'u9', seguido: 'u14', desde: '2024-06-13'},
  {seguidor: 'u9', seguido: 'u15', desde: '2022-08-16'},
  {seguidor: 'u10', seguido: 'u8', desde: '2026-10-07'},
  {seguidor: 'u10', seguido: 'u9', desde: '2026-10-02'},
  {seguidor: 'u11', seguido: 'u9', desde: '2025-02-19'},
  {seguidor: 'u11', seguido: 'u10', desde: '2026-09-14'},
  {seguidor: 'u11', seguido: 'u14', desde: '2025-02-10'},
  {seguidor: 'u12', seguido: 'u5', desde: '2023-08-08'},
  {seguidor: 'u12', seguido: 'u8', desde: '2022-10-26'},
  {seguidor: 'u12', seguido: 'u9', desde: '2022-08-15'},
  {seguidor: 'u12', seguido: 'u10', desde: '2026-09-24'},
  {seguidor: 'u12', seguido: 'u11', desde: '2025-01-22'},
  {seguidor: 'u13', seguido: 'u7', desde: '2026-09-09'},
  {seguidor: 'u13', seguido: 'u8', desde: '2026-09-28'},
  {seguidor: 'u13', seguido: 'u9', desde: '2026-09-18'},
  {seguidor: 'u13', seguido: 'u12', desde: '2026-09-19'},
  {seguidor: 'u14', seguido: 'u8', desde: '2024-05-26'},
  {seguidor: 'u14', seguido: 'u9', desde: '2024-06-08'},
  {seguidor: 'u14', seguido: 'u11', desde: '2025-02-06'},
  {seguidor: 'u15', seguido: 'u17', desde: '2022-07-21'},
  {seguidor: 'u15', seguido: 'u18', desde: '2026-08-03'},
  {seguidor: 'u16', seguido: 'u2', desde: '2026-07-01'},
  {seguidor: 'u16', seguido: 'u15', desde: '2026-07-01'},
  {seguidor: 'u17', seguido: 'u15', desde: '2022-07-15'},
  {seguidor: 'u17', seguido: 'u16', desde: '2026-06-27'},
  {seguidor: 'u17', seguido: 'u19', desde: '2023-05-04'},
  {seguidor: 'u18', seguido: 'u15', desde: '2026-07-17'},
  {seguidor: 'u18', seguido: 'u16', desde: '2026-08-05'},
  {seguidor: 'u19', seguido: 'u15', desde: '2023-05-09'},
  {seguidor: 'u19', seguido: 'u16', desde: '2026-07-03'},
  {seguidor: 'u20', seguido: 'u15', desde: '2026-08-25'},
  {seguidor: 'u20', seguido: 'u16', desde: '2026-09-14'},
  {seguidor: 'u20', seguido: 'u18', desde: '2026-08-25'}
] AS row
MATCH (a:Usuario {id: row.seguidor})
MATCH (b:Usuario {id: row.seguido})
MERGE (a)-[s:SEGUE]->(b)
SET s.desde = date(row.desde);

// (Usuario)-[:PUBLICOU {data}]->(Post)   (30 relacionamentos)
UNWIND [
  {usuario: 'u4', post: 'p1', data: '2026-09-18'},
  {usuario: 'u6', post: 'p2', data: '2026-11-26'},
  {usuario: 'u2', post: 'p3', data: '2026-10-30'},
  {usuario: 'u7', post: 'p4', data: '2026-09-02'},
  {usuario: 'u6', post: 'p5', data: '2026-10-27'},
  {usuario: 'u1', post: 'p6', data: '2026-09-21'},
  {usuario: 'u7', post: 'p7', data: '2026-10-14'},
  {usuario: 'u2', post: 'p8', data: '2026-10-19'},
  {usuario: 'u2', post: 'p9', data: '2026-10-17'},
  {usuario: 'u7', post: 'p10', data: '2026-09-09'},
  {usuario: 'u10', post: 'p11', data: '2026-09-19'},
  {usuario: 'u9', post: 'p12', data: '2026-11-12'},
  {usuario: 'u12', post: 'p13', data: '2026-11-21'},
  {usuario: 'u11', post: 'p14', data: '2026-09-25'},
  {usuario: 'u8', post: 'p15', data: '2026-11-25'},
  {usuario: 'u14', post: 'p16', data: '2026-10-08'},
  {usuario: 'u9', post: 'p17', data: '2026-09-16'},
  {usuario: 'u8', post: 'p18', data: '2026-10-31'},
  {usuario: 'u8', post: 'p19', data: '2026-10-20'},
  {usuario: 'u9', post: 'p20', data: '2026-11-27'},
  {usuario: 'u20', post: 'p21', data: '2026-11-22'},
  {usuario: 'u18', post: 'p22', data: '2026-11-22'},
  {usuario: 'u17', post: 'p23', data: '2026-10-03'},
  {usuario: 'u16', post: 'p24', data: '2026-10-21'},
  {usuario: 'u19', post: 'p25', data: '2026-11-12'},
  {usuario: 'u19', post: 'p26', data: '2026-10-12'},
  {usuario: 'u16', post: 'p27', data: '2026-09-07'},
  {usuario: 'u15', post: 'p28', data: '2026-10-05'},
  {usuario: 'u16', post: 'p29', data: '2026-11-14'},
  {usuario: 'u16', post: 'p30', data: '2026-11-26'}
] AS row
MATCH (u:Usuario {id: row.usuario})
MATCH (p:Post {id: row.post})
MERGE (u)-[r:PUBLICOU]->(p)
SET r.data = date(row.data);

// (Usuario)-[:CURTIU {data}]->(Post)   (115 relacionamentos)
UNWIND [
  {usuario: 'u1', post: 'p1', data: '2026-09-23'},
  {usuario: 'u2', post: 'p1', data: '2026-09-22'},
  {usuario: 'u3', post: 'p1', data: '2026-09-22'},
  {usuario: 'u7', post: 'p1', data: '2026-09-22'},
  {usuario: 'u2', post: 'p2', data: '2026-11-30'},
  {usuario: 'u3', post: 'p2', data: '2026-11-30'},
  {usuario: 'u5', post: 'p2', data: '2026-11-30'},
  {usuario: 'u7', post: 'p2', data: '2026-11-26'},
  {usuario: 'u4', post: 'p3', data: '2026-10-31'},
  {usuario: 'u5', post: 'p3', data: '2026-10-30'},
  {usuario: 'u1', post: 'p4', data: '2026-09-03'},
  {usuario: 'u2', post: 'p4', data: '2026-09-02'},
  {usuario: 'u3', post: 'p4', data: '2026-09-08'},
  {usuario: 'u6', post: 'p4', data: '2026-09-03'},
  {usuario: 'u19', post: 'p4', data: '2026-09-04'},
  {usuario: 'u1', post: 'p5', data: '2026-10-31'},
  {usuario: 'u2', post: 'p5', data: '2026-10-28'},
  {usuario: 'u4', post: 'p5', data: '2026-11-01'},
  {usuario: 'u5', post: 'p5', data: '2026-11-02'},
  {usuario: 'u7', post: 'p5', data: '2026-10-30'},
  {usuario: 'u18', post: 'p5', data: '2026-11-02'},
  {usuario: 'u2', post: 'p6', data: '2026-09-27'},
  {usuario: 'u3', post: 'p6', data: '2026-09-26'},
  {usuario: 'u4', post: 'p6', data: '2026-09-24'},
  {usuario: 'u6', post: 'p6', data: '2026-09-23'},
  {usuario: 'u7', post: 'p6', data: '2026-09-22'},
  {usuario: 'u12', post: 'p6', data: '2026-09-24'},
  {usuario: 'u3', post: 'p7', data: '2026-10-15'},
  {usuario: 'u4', post: 'p7', data: '2026-10-15'},
  {usuario: 'u6', post: 'p7', data: '2026-10-19'},
  {usuario: 'u14', post: 'p7', data: '2026-10-16'},
  {usuario: 'u3', post: 'p8', data: '2026-10-22'},
  {usuario: 'u4', post: 'p8', data: '2026-10-21'},
  {usuario: 'u6', post: 'p8', data: '2026-10-19'},
  {usuario: 'u7', post: 'p8', data: '2026-10-19'},
  {usuario: 'u9', post: 'p8', data: '2026-10-20'},
  {usuario: 'u19', post: 'p8', data: '2026-10-23'},
  {usuario: 'u3', post: 'p9', data: '2026-10-22'},
  {usuario: 'u5', post: 'p9', data: '2026-10-23'},
  {usuario: 'u7', post: 'p9', data: '2026-10-20'},
  {usuario: 'u1', post: 'p10', data: '2026-09-13'},
  {usuario: 'u2', post: 'p10', data: '2026-09-09'},
  {usuario: 'u3', post: 'p10', data: '2026-09-11'},
  {usuario: 'u5', post: 'p10', data: '2026-09-15'},
  {usuario: 'u6', post: 'p10', data: '2026-09-11'},
  {usuario: 'u9', post: 'p11', data: '2026-09-19'},
  {usuario: 'u13', post: 'p11', data: '2026-09-23'},
  {usuario: 'u14', post: 'p11', data: '2026-09-23'},
  {usuario: 'u1', post: 'p12', data: '2026-11-18'},
  {usuario: 'u10', post: 'p12', data: '2026-11-18'},
  {usuario: 'u11', post: 'p12', data: '2026-11-18'},
  {usuario: 'u12', post: 'p12', data: '2026-11-13'},
  {usuario: 'u14', post: 'p12', data: '2026-11-18'},
  {usuario: 'u8', post: 'p13', data: '2026-11-24'},
  {usuario: 'u11', post: 'p13', data: '2026-11-26'},
  {usuario: 'u18', post: 'p13', data: '2026-11-23'},
  {usuario: 'u8', post: 'p14', data: '2026-09-29'},
  {usuario: 'u12', post: 'p14', data: '2026-09-29'},
  {usuario: 'u11', post: 'p15', data: '2026-11-25'},
  {usuario: 'u12', post: 'p15', data: '2026-11-29'},
  {usuario: 'u13', post: 'p15', data: '2026-11-30'},
  {usuario: 'u14', post: 'p15', data: '2026-11-25'},
  {usuario: 'u20', post: 'p15', data: '2026-11-27'},
  {usuario: 'u6', post: 'p16', data: '2026-10-10'},
  {usuario: 'u8', post: 'p16', data: '2026-10-09'},
  {usuario: 'u10', post: 'p16', data: '2026-10-09'},
  {usuario: 'u12', post: 'p16', data: '2026-10-14'},
  {usuario: 'u13', post: 'p16', data: '2026-10-08'},
  {usuario: 'u17', post: 'p16', data: '2026-10-14'},
  {usuario: 'u10', post: 'p17', data: '2026-09-18'},
  {usuario: 'u11', post: 'p17', data: '2026-09-19'},
  {usuario: 'u13', post: 'p17', data: '2026-09-20'},
  {usuario: 'u14', post: 'p17', data: '2026-09-22'},
  {usuario: 'u6', post: 'p18', data: '2026-11-05'},
  {usuario: 'u9', post: 'p18', data: '2026-11-04'},
  {usuario: 'u10', post: 'p18', data: '2026-11-06'},
  {usuario: 'u11', post: 'p18', data: '2026-11-05'},
  {usuario: 'u12', post: 'p18', data: '2026-11-01'},
  {usuario: 'u13', post: 'p18', data: '2026-11-02'},
  {usuario: 'u10', post: 'p19', data: '2026-10-25'},
  {usuario: 'u11', post: 'p19', data: '2026-10-25'},
  {usuario: 'u12', post: 'p19', data: '2026-10-20'},
  {usuario: 'u2', post: 'p21', data: '2026-11-24'},
  {usuario: 'u15', post: 'p21', data: '2026-11-24'},
  {usuario: 'u16', post: 'p21', data: '2026-11-23'},
  {usuario: 'u17', post: 'p21', data: '2026-11-24'},
  {usuario: 'u18', post: 'p21', data: '2026-11-28'},
  {usuario: 'u19', post: 'p21', data: '2026-11-23'},
  {usuario: 'u3', post: 'p22', data: '2026-11-22'},
  {usuario: 'u14', post: 'p22', data: '2026-11-26'},
  {usuario: 'u15', post: 'p22', data: '2026-11-22'},
  {usuario: 'u16', post: 'p22', data: '2026-11-27'},
  {usuario: 'u17', post: 'p22', data: '2026-11-26'},
  {usuario: 'u7', post: 'p23', data: '2026-10-04'},
  {usuario: 'u8', post: 'p23', data: '2026-10-05'},
  {usuario: 'u16', post: 'p23', data: '2026-10-07'},
  {usuario: 'u18', post: 'p23', data: '2026-10-03'},
  {usuario: 'u20', post: 'p23', data: '2026-10-03'},
  {usuario: 'u11', post: 'p24', data: '2026-10-22'},
  {usuario: 'u17', post: 'p24', data: '2026-10-21'},
  {usuario: 'u20', post: 'p24', data: '2026-10-26'},
  {usuario: 'u3', post: 'p25', data: '2026-11-16'},
  {usuario: 'u15', post: 'p25', data: '2026-11-16'},
  {usuario: 'u2', post: 'p26', data: '2026-10-17'},
  {usuario: 'u17', post: 'p26', data: '2026-10-12'},
  {usuario: 'u20', post: 'p26', data: '2026-10-12'},
  {usuario: 'u15', post: 'p27', data: '2026-09-12'},
  {usuario: 'u18', post: 'p27', data: '2026-09-12'},
  {usuario: 'u20', post: 'p27', data: '2026-09-12'},
  {usuario: 'u18', post: 'p28', data: '2026-10-07'},
  {usuario: 'u19', post: 'p28', data: '2026-10-07'},
  {usuario: 'u19', post: 'p29', data: '2026-11-18'},
  {usuario: 'u20', post: 'p29', data: '2026-11-15'},
  {usuario: 'u8', post: 'p30', data: '2026-12-01'},
  {usuario: 'u20', post: 'p30', data: '2026-12-02'}
] AS row
MATCH (u:Usuario {id: row.usuario})
MATCH (p:Post {id: row.post})
MERGE (u)-[r:CURTIU]->(p)
SET r.data = date(row.data);

// (Usuario)-[:COMENTOU {data, texto}]->(Post)   (33 relacionamentos)
UNWIND [
  {usuario: 'u6', post: 'p1', data: '2026-09-19', texto: 'Ótimo conteúdo'},
  {usuario: 'u1', post: 'p2', data: '2026-12-01', texto: 'Isso ajuda muito'},
  {usuario: 'u3', post: 'p5', data: '2026-11-01', texto: 'Gostei bastante'},
  {usuario: 'u2', post: 'p6', data: '2026-09-23', texto: 'Quero saber mais sobre isso'},
  {usuario: 'u6', post: 'p6', data: '2026-09-27', texto: 'Gostei bastante'},
  {usuario: 'u3', post: 'p8', data: '2026-10-21', texto: 'Ótimo conteúdo'},
  {usuario: 'u1', post: 'p9', data: '2026-10-19', texto: 'Isso ajuda muito'},
  {usuario: 'u14', post: 'p9', data: '2026-10-19', texto: 'Interessante, obrigado por compartilhar'},
  {usuario: 'u3', post: 'p10', data: '2026-09-13', texto: 'Boa dica, vou testar'},
  {usuario: 'u19', post: 'p10', data: '2026-09-12', texto: 'Isso ajuda muito'},
  {usuario: 'u11', post: 'p11', data: '2026-09-20', texto: 'Muito bom!'},
  {usuario: 'u10', post: 'p12', data: '2026-11-17', texto: 'Quero saber mais sobre isso'},
  {usuario: 'u3', post: 'p14', data: '2026-10-01', texto: 'Isso ajuda muito'},
  {usuario: 'u9', post: 'p14', data: '2026-10-01', texto: 'Ótimo conteúdo'},
  {usuario: 'u14', post: 'p14', data: '2026-09-26', texto: 'Quero saber mais sobre isso'},
  {usuario: 'u7', post: 'p15', data: '2026-11-29', texto: 'Concordo totalmente'},
  {usuario: 'u11', post: 'p16', data: '2026-10-14', texto: 'Muito bom!'},
  {usuario: 'u13', post: 'p16', data: '2026-10-11', texto: 'Concordo totalmente'},
  {usuario: 'u11', post: 'p17', data: '2026-09-22', texto: 'Concordo totalmente'},
  {usuario: 'u4', post: 'p18', data: '2026-11-06', texto: 'Boa dica, vou testar'},
  {usuario: 'u10', post: 'p19', data: '2026-10-24', texto: 'Interessante, obrigado por compartilhar'},
  {usuario: 'u12', post: 'p19', data: '2026-10-21', texto: 'Boa dica, vou testar'},
  {usuario: 'u8', post: 'p20', data: '2026-11-28', texto: 'Isso ajuda muito'},
  {usuario: 'u12', post: 'p20', data: '2026-12-02', texto: 'Gostei bastante'},
  {usuario: 'u17', post: 'p21', data: '2026-11-25', texto: 'Gostei bastante'},
  {usuario: 'u9', post: 'p22', data: '2026-11-23', texto: 'Boa dica, vou testar'},
  {usuario: 'u19', post: 'p22', data: '2026-11-28', texto: 'Isso ajuda muito'},
  {usuario: 'u18', post: 'p23', data: '2026-10-08', texto: 'Quero saber mais sobre isso'},
  {usuario: 'u16', post: 'p25', data: '2026-11-17', texto: 'Boa dica, vou testar'},
  {usuario: 'u17', post: 'p25', data: '2026-11-16', texto: 'Gostei bastante'},
  {usuario: 'u15', post: 'p27', data: '2026-09-10', texto: 'Quero saber mais sobre isso'},
  {usuario: 'u17', post: 'p29', data: '2026-11-16', texto: 'Quero saber mais sobre isso'},
  {usuario: 'u1', post: 'p30', data: '2026-11-28', texto: 'Quero saber mais sobre isso'}
] AS row
MATCH (u:Usuario {id: row.usuario})
MATCH (p:Post {id: row.post})
MERGE (u)-[r:COMENTOU]->(p)
SET r.data = date(row.data), r.texto = row.texto;

// (Usuario)-[:COMPARTILHOU {data}]->(Post)   (18 relacionamentos)
UNWIND [
  {usuario: 'u5', post: 'p1', data: '2026-09-18'},
  {usuario: 'u16', post: 'p1', data: '2026-09-20'},
  {usuario: 'u1', post: 'p8', data: '2026-10-22'},
  {usuario: 'u6', post: 'p8', data: '2026-10-21'},
  {usuario: 'u6', post: 'p9', data: '2026-10-20'},
  {usuario: 'u12', post: 'p11', data: '2026-09-25'},
  {usuario: 'u15', post: 'p12', data: '2026-11-17'},
  {usuario: 'u9', post: 'p13', data: '2026-11-23'},
  {usuario: 'u12', post: 'p15', data: '2026-12-01'},
  {usuario: 'u11', post: 'p17', data: '2026-09-16'},
  {usuario: 'u12', post: 'p20', data: '2026-11-27'},
  {usuario: 'u19', post: 'p22', data: '2026-11-25'},
  {usuario: 'u20', post: 'p22', data: '2026-11-28'},
  {usuario: 'u18', post: 'p25', data: '2026-11-12'},
  {usuario: 'u15', post: 'p26', data: '2026-10-15'},
  {usuario: 'u17', post: 'p27', data: '2026-09-10'},
  {usuario: 'u19', post: 'p28', data: '2026-10-08'},
  {usuario: 'u15', post: 'p29', data: '2026-11-16'}
] AS row
MATCH (u:Usuario {id: row.usuario})
MATCH (p:Post {id: row.post})
MERGE (u)-[r:COMPARTILHOU]->(p)
SET r.data = date(row.data);

// (Post)-[:USA_HASHTAG]->(Hashtag)   (40 relacionamentos)
UNWIND [
  {post: 'p1', hashtag: 'python'},
  {post: 'p1', hashtag: 'dados'},
  {post: 'p2', hashtag: 'grafos'},
  {post: 'p3', hashtag: 'ia'},
  {post: 'p3', hashtag: 'dados'},
  {post: 'p4', hashtag: 'nuvem'},
  {post: 'p5', hashtag: 'grafos'},
  {post: 'p5', hashtag: 'ia'},
  {post: 'p6', hashtag: 'dados'},
  {post: 'p6', hashtag: 'python'},
  {post: 'p7', hashtag: 'dados'},
  {post: 'p7', hashtag: 'python'},
  {post: 'p8', hashtag: 'python'},
  {post: 'p9', hashtag: 'grafos'},
  {post: 'p10', hashtag: 'dados'},
  {post: 'p10', hashtag: 'nuvem'},
  {post: 'p11', hashtag: 'futebol'},
  {post: 'p12', hashtag: 'games'},
  {post: 'p13', hashtag: 'corrida'},
  {post: 'p14', hashtag: 'games'},
  {post: 'p15', hashtag: 'corrida'},
  {post: 'p16', hashtag: 'games'},
  {post: 'p16', hashtag: 'ia'},
  {post: 'p17', hashtag: 'futebol'},
  {post: 'p18', hashtag: 'games'},
  {post: 'p19', hashtag: 'corrida'},
  {post: 'p20', hashtag: 'games'},
  {post: 'p21', hashtag: 'receitas'},
  {post: 'p22', hashtag: 'viagem'},
  {post: 'p23', hashtag: 'receitas'},
  {post: 'p24', hashtag: 'viagem'},
  {post: 'p24', hashtag: 'fotografia'},
  {post: 'p25', hashtag: 'receitas'},
  {post: 'p26', hashtag: 'viagem'},
  {post: 'p27', hashtag: 'receitas'},
  {post: 'p28', hashtag: 'viagem'},
  {post: 'p28', hashtag: 'fotografia'},
  {post: 'p29', hashtag: 'receitas'},
  {post: 'p30', hashtag: 'viagem'},
  {post: 'p30', hashtag: 'fotografia'}
] AS row
MATCH (p:Post {id: row.post})
MATCH (h:Hashtag {nome: row.hashtag})
MERGE (p)-[:USA_HASHTAG]->(h);

// ---------------------------------------------------------------------
// 4) CONFERÊNCIA: confira se os totais batem com o README
// ---------------------------------------------------------------------
MATCH (n) RETURN labels(n)[0] AS no, count(*) AS total ORDER BY no;
MATCH ()-[r]->() RETURN type(r) AS relacionamento, count(*) AS total ORDER BY relacionamento;
