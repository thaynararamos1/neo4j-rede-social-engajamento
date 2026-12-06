# Rede social com grafos: engajamento, conexões e comunidades (Neo4j)

Protótipo de banco de dados em grafos para uma startup fictícia de análise de mídias sociais. O grafo responde perguntas sobre interações entre usuários, popularidade de conteúdo e comunidades de interesse.

![Modelo do grafo](images/modelo-grafo.png)

## Contexto do problema

Uma startup de análise de mídias sociais quer criar um produto que ofereça insights sobre o **engajamento** e as **conexões entre usuários** em uma plataforma. Ela precisa de um protótipo funcional que responda a perguntas complexas sobre:

- **Interações de usuários:** quem segue quem, quem curte, comenta e compartilha o quê.
- **Popularidade de conteúdo:** quais posts e hashtags geram mais engajamento.
- **Comunidades de interesse:** que grupos naturais se formam na rede.

**Desafio:** projetar, construir e consultar um banco de dados de grafos para essa rede social.

## Por que um banco de grafos?

Uma rede social é, por natureza, uma rede de conexões.

- Perguntas como *"quem são os amigos dos amigos da Ana que ela ainda não segue?"* ou *"qual a menor cadeia de conexões entre duas pessoas?"* exigem, em um banco relacional, `JOIN`s encadeados que ficam lentos e difíceis de ler a cada nível de conexão.
- Em um grafo, a conexão é um dado de primeira classe: percorrer vários saltos é natural e rápido.
- Cada tipo de interação (seguir, curtir, comentar, compartilhar) vira um relacionamento com suas próprias propriedades, como a data e o texto do comentário.
- Há algoritmos prontos para análise de redes (PageRank, comunidades, similaridade e caminhos), usados na parte de GDS.

## Modelo do grafo

| Nó | Propriedades | Observação |
|---|---|---|
| `Usuario` | `id`, `nome`, `cidade`, `data_cadastro` | Pessoa na plataforma. A data de cadastro permite separar novos usuários de veteranos |
| `Post` | `id`, `texto`, `data` | Conteúdo publicado |
| `Hashtag` | `nome` | Tema do post (único por nome) |

| Relacionamento | Direção | Propriedades |
|---|---|---|
| `SEGUE` | `(Usuario)-[:SEGUE]->(Usuario)` | `desde` |
| `PUBLICOU` | `(Usuario)-[:PUBLICOU]->(Post)` | `data` |
| `CURTIU` | `(Usuario)-[:CURTIU]->(Post)` | `data` |
| `COMENTOU` | `(Usuario)-[:COMENTOU]->(Post)` | `data`, `texto` |
| `COMPARTILHOU` | `(Usuario)-[:COMPARTILHOU]->(Post)` | `data` |
| `USA_HASHTAG` | `(Post)-[:USA_HASHTAG]->(Hashtag)` | |

**Decisões de modelagem**
- As interações são **relacionamentos com propriedades**, e não nós. A data e o texto do comentário pertencem ao par "quem" + "o quê", então ficam na aresta.
- Cada tipo de interação tem seu próprio relacionamento. Isso deixa as queries legíveis e permite combiná-los quando preciso (`[:CURTIU|COMENTOU|COMPARTILHOU]`).
- As **comunidades de interesse** não são guardadas como dado: elas emergem da estrutura (quem segue quem e quem interage com quais hashtags) e são descobertas com consultas e algoritmos.
- `Hashtag` é identificado pelo próprio nome, que é único e funciona como chave natural.

## Estrutura do repositório

```
neo4j-rede-social-engajamento/
├── README.md
├── images/
│   ├── modelo-grafo.svg          # diagrama do modelo (vetorial)
│   └── modelo-grafo.png          # diagrama do modelo (imagem)
├── data/                         # dataset de amostra (CSV, UTF-8)
│   ├── usuarios.csv  posts.csv  hashtags.csv
│   └── segue.csv  publicou.csv  curtiu.csv  comentou.csv  compartilhou.csv  usa_hashtag.csv
└── cypher/
    ├── rede_social_completo.cypher # constraints + índices + nós + relacionamentos (script único)
    ├── carga_csv.cypher            # mesma carga, usando LOAD CSV
    ├── queries_negocio.cypher      # perguntas de negócio, queries visuais e de desempenho
    └── gds_algoritmos.cypher       # PageRank, comunidades e similaridade (GDS)
```

## Dataset

Base **sintética**, criada para estudo, com três comunidades de interesse embutidas (tecnologia, esportes e games, culinária e viagem). Quem segue e interage mais dentro da própria comunidade, com algumas conexões entre elas.

| Item | Quantidade |
|---|---|
| Usuários | 20 (7 novos, cadastrados a partir de 01/06/2026) |
| Posts | 30 |
| Hashtags | 11 |
| `SEGUE` | 60 |
| `PUBLICOU` | 30 |
| `CURTIU` | 115 |
| `COMENTOU` | 33 |
| `COMPARTILHOU` | 18 |
| `USA_HASHTAG` | 40 |

Todos os usuários, posts e interações são **fictícios**. Para um projeto maior, é possível trocar esta base por um dataset público, como os de Twitter disponíveis no Kaggle, mantendo o mesmo modelo.

## Como executar

Requisitos: Neo4j 5.x (Neo4j Desktop, Neo4j Browser ou uma instância no [AuraDB](https://neo4j.com/cloud/platform/aura-graph-database/)). A parte de GDS exige o plugin Graph Data Science.

### Opção A: script único (mais simples)
1. Abra o Neo4j Browser (ou a Query do AuraDB).
2. Copie o conteúdo de [`cypher/rede_social_completo.cypher`](cypher/rede_social_completo.cypher), cole e execute.
3. O script cria as constraints, os índices, os nós e os relacionamentos. Ele usa `MERGE`, então pode ser executado mais de uma vez sem duplicar dados.

### Opção B: LOAD CSV
1. Execute [`cypher/carga_csv.cypher`](cypher/carga_csv.cypher). As URLs apontam para os CSVs deste repositório no GitHub.
2. Se o nome do seu repositório for diferente, ajuste as URLs. Para usar arquivos locais, copie os CSVs para a pasta `import` do banco e troque cada URL por `file:///nome.csv`.

### Conferência
Ao final, as duas consultas de conferência devem retornar:

| Nós | Total | Relacionamentos | Total |
|---|---|---|---|
| Hashtag | 11 | COMENTOU | 33 |
| Post | 30 | COMPARTILHOU | 18 |
| Usuario | 20 | CURTIU | 115 |
| | | PUBLICOU | 30 |
| | | SEGUE | 60 |
| | | USA_HASHTAG | 40 |

## Constraints e índices

As constraints garantem que não existam nós duplicados e criam índices nas chaves. Os índices extras aceleram filtros por data:

```cypher
CREATE CONSTRAINT usuario_id IF NOT EXISTS FOR (n:Usuario) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT post_id IF NOT EXISTS FOR (n:Post) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT hashtag_nome IF NOT EXISTS FOR (n:Hashtag) REQUIRE n.nome IS UNIQUE;
CREATE INDEX usuario_data_cadastro IF NOT EXISTS FOR (n:Usuario) ON (n.data_cadastro);
CREATE INDEX post_data IF NOT EXISTS FOR (n:Post) ON (n.data);
```

## Queries de negócio

Todas estão em [`cypher/queries_negocio.cypher`](cypher/queries_negocio.cypher).

| # | Pergunta de negócio |
|---|---|
| Q1 | Quais são os posts mais populares? (curtidas + 2 x comentários + 3 x compartilhamentos) |
| Q2 | Quem são os usuários mais influentes? |
| Q3 | Quais hashtags geram mais conteúdo e mais interações? |
| Q4 | **Quem a Ana poderia seguir?** (amigos de amigos) |
| Q5 | Quais pares de usuários se seguem mutuamente? |
| Q6 | Quais são os interesses do Henrique? |
| Q7 | **Que posts recomendar para a Ana?** (hashtags com as quais ela mais interage) |
| Q8 | Novos usuários engajam mais ou menos que os veteranos? |
| Q9 | Qual o alcance de cada autor? |
| Q10 | Quem faz a ponte entre comunidades de interesse? |
| Q11 | Qual a menor cadeia de conexões entre a Ana e a Olívia? |

Exemplo, a sugestão de quem seguir (Q4):

```cypher
MATCH (ana:Usuario {nome: 'Ana'})-[:SEGUE]->(amigo:Usuario)-[:SEGUE]->(sugestao:Usuario)
WHERE sugestao <> ana AND NOT (ana)-[:SEGUE]->(sugestao)
RETURN sugestao.nome AS sugestao, count(DISTINCT amigo) AS amigos_em_comum
ORDER BY amigos_em_comum DESC, sugestao
LIMIT 5;
```

A lógica: percorrer dois saltos de `SEGUE`, descartar quem a Ana já segue e ranquear pelo número de amigos em comum.

## Algoritmos de grafos (GDS)

O arquivo [`cypher/gds_algoritmos.cypher`](cypher/gds_algoritmos.cypher) aplica os algoritmos de análise de redes:

| Algoritmo | Pergunta que responde |
|---|---|
| **PageRank** | Quem é mais influente, considerando a influência de quem o segue? |
| **Comunidades** (Louvain) | Que grupos naturais de usuários se formam na rede? |
| **Similaridade** (Node Similarity) | Quais usuários interagem com os mesmos posts? |
| **Caminhos** (`shortestPath`) | Qual a menor cadeia de conexões entre dois usuários? (Q11) |

## Desempenho

- As **constraints** de unicidade evitam duplicatas e aceleram a busca por `id` e `nome`.
- Os **índices** em `data_cadastro` e `data` ajudam em filtros por período.
- Para investigar uma query lenta, use `PROFILE` antes dela e observe o plano de execução. Um `AllNodesScan` em um grafo grande indica que falta um índice ou um filtro por label. Há um exemplo no fim de [`queries_negocio.cypher`](cypher/queries_negocio.cypher).
- `SHOW CONSTRAINTS` e `SHOW INDEXES` listam o que está ativo no banco.

## Evidências visuais

<!--
Execute as queries [VISUAL] (V1 a V5) e as de recomendação no Neo4j Browser, tire prints,
salve na pasta /images e remova os comentários abaixo.

### Esquema do modelo no Neo4j (CALL db.schema.visualization())
![Esquema no Neo4j](images/print-schema.png)

### Rede de seguidores da Ana
![Rede da Ana](images/print-rede-ana.png)

### Engajamento em torno de um post
![Post](images/print-post.png)
-->

## Troubleshooting: problemas comuns ao rodar o projeto

| Problema | Como resolver |
|---|---|
| `Couldn't load the external resource` no `LOAD CSV` | Confira se a URL está correta e se o repositório é público. No Neo4j Desktop com arquivos locais, os CSVs precisam estar na pasta `import` e a URL deve começar com `file:///`. |
| Erro de sintaxe ao criar as constraints | O script usa a sintaxe do Neo4j 5 (`FOR ... REQUIRE`). Em versões 4.x, a sintaxe é `ON ... ASSERT`. |
| Acentos aparecem quebrados (por exemplo, `SÃ£o Paulo`) | Salve os CSVs em **UTF-8**. |
| Comparação de datas não funciona | O `LOAD CSV` lê tudo como texto: use `date()` para converter (formato `AAAA-MM-DD`) antes de comparar. |
| Contagens infladas em queries com vários `OPTIONAL MATCH` | Cada `OPTIONAL MATCH` multiplica as linhas. Agregue entre eles com `WITH ... count(...)`, como na Q1. |
| `There is no procedure with the name gds.graph.project` | O plugin GDS não está instalado. Instale-o no Neo4j Desktop. Ele pode não estar disponível no AuraDB gratuito. |
| `A graph with name ... already exists` ao rodar o GDS de novo | Remova a projeção com `CALL gds.graph.drop('nome')` (veja a seção de limpeza do arquivo GDS). |
| Relacionamentos duplicados | Use `MERGE` em vez de `CREATE` nos relacionamentos e não rode o `LOAD CSV` duas vezes sem limpar o banco. |
| Query sem resultado | Confira o nome exato do usuário (maiúsculas e acentos). |
| Quero recomeçar do zero | `MATCH (n) DETACH DELETE n;` apaga todos os dados. Use com cuidado. |

<!--
Adicione aqui as dificuldades REAIS que você encontrou durante o projeto e como resolveu.
Esse é o diferencial que o desafio valoriza.
-->

## Próximos passos

- Substituir a base sintética por um dataset público de redes sociais (por exemplo, do Kaggle).
- Adicionar o nó `Comentario` como entidade própria, para permitir respostas a comentários.
- Pesar as interações pela data, dando mais valor ao engajamento recente.
- Combinar os algoritmos GDS com as queries (por exemplo, recomendar posts apenas dentro da comunidade do usuário).

## Tecnologias
Neo4j · Cypher · Graph Data Science (GDS) · CSV · GitHub
