// Q1. Quais títulos chegam a mais perfis com conclusão?
MATCH (p:Perfil)-[:INICIOU]->(s:Sessao)-[:REPRODUZIU]->(t:Titulo)
WHERE s.concluida
RETURN t.nome AS titulo, count(DISTINCT p) AS perfis
ORDER BY perfis DESC, titulo;

// Q2. Qual é o tempo assistido por gênero e a proporção de sessões concluídas?
MATCH (s:Sessao)-[:REPRODUZIU]->(:Titulo)-[:PERTENCE_A]->(g:Genero)
RETURN g.nome AS genero, sum(s.minutos) AS minutos, count(s) AS sessoes,
       count(CASE WHEN s.concluida THEN 1 END) AS concluidas,
       round(100.0 * count(CASE WHEN s.concluida THEN 1 END) / count(s), 1) AS conclusao_pct
ORDER BY minutos DESC, genero;

// Q3. Que títulos perfis com gosto em comum concluíram e Lia ainda não viu?
MATCH (alvo:Perfil {id: 'p1'})-[:INICIOU]->(propria:Sessao)-[:REPRODUZIU]->(comum:Titulo)
MATCH (vizinho:Perfil)-[:INICIOU]->(outra:Sessao)-[:REPRODUZIU]->(comum)
WHERE propria.concluida AND outra.concluida AND vizinho <> alvo
WITH DISTINCT alvo, vizinho
MATCH (vizinho)-[:INICIOU]->(nova:Sessao)-[:REPRODUZIU]->(candidato:Titulo)
WHERE nova.concluida AND NOT EXISTS {
  MATCH (alvo)-[:INICIOU]->(:Sessao)-[:REPRODUZIU]->(candidato)
}
RETURN candidato.nome AS sugerido, count(DISTINCT vizinho) AS perfis_em_comum
ORDER BY perfis_em_comum DESC, sugerido;
