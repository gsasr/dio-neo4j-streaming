// As chaves estáveis evitam duplicação na recarga dos dados sintéticos.
CREATE CONSTRAINT perfil_id IF NOT EXISTS FOR (n:Perfil) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT titulo_id IF NOT EXISTS FOR (n:Titulo) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT genero_nome IF NOT EXISTS FOR (n:Genero) REQUIRE n.nome IS UNIQUE;
CREATE CONSTRAINT sessao_id IF NOT EXISTS FOR (n:Sessao) REQUIRE n.id IS UNIQUE;

LOAD CSV WITH HEADERS FROM 'file:///catalogo.csv' AS row
MERGE (t:Titulo {id: row.id})
SET t.nome = row.titulo, t.tipo = row.tipo, t.ano = toInteger(row.ano)
MERGE (g:Genero {nome: row.genero})
MERGE (t)-[:PERTENCE_A]->(g);

LOAD CSV WITH HEADERS FROM 'file:///perfis.csv' AS row
MERGE (p:Perfil {id: row.id})
SET p.nome = row.nome, p.plano = row.plano;

LOAD CSV WITH HEADERS FROM 'file:///sessoes.csv' AS row
MATCH (p:Perfil {id: row.perfil}), (t:Titulo {id: row.titulo})
MERGE (s:Sessao {id: row.id})
SET s.data = date(row.data), s.minutos = toInteger(row.minutos),
    s.concluida = toBoolean(row.concluida)
MERGE (p)-[:INICIOU]->(s)
MERGE (s)-[:REPRODUZIU]->(t);
