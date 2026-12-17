// No Neo4j Browser, execute separadamente e selecione Graph.
CALL db.schema.visualization();

// Caminho de consumo. Cada sessão preserva sua data e duração.
MATCH caminho = (:Perfil {id: 'p1'})-[:INICIOU]->(:Sessao)-[:REPRODUZIU]->(:Titulo)-[:PERTENCE_A]->(:Genero)
RETURN caminho;

// Afinidade explicável por um título concluído em comum.
MATCH caminho = (:Perfil {id: 'p1'})-[:INICIOU]->(a:Sessao)-[:REPRODUZIU]->(:Titulo)
  <-[:REPRODUZIU]-(b:Sessao)<-[:INICIOU]-(:Perfil {id: 'p2'})
WHERE a.concluida AND b.concluida
RETURN caminho;
