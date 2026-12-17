# Modelagem de Dados em Grafos de um Serviço de Streaming

Projeto da formação Neo4j da DIO com dados fictícios. O grafo responde quais títulos alcançam mais perfis, como se distribui o consumo por gênero e quais títulos podem ser sugeridos a partir de afinidades observadas.

## Modelo

Cada sessão é um nó com identificador próprio. Isso permite preservar visualizações repetidas do mesmo título. A recomendação percorre perfis que concluíram pelo menos um título em comum e exclui qualquer título já iniciado pelo perfil-alvo.

```mermaid
flowchart LR
    P["Perfil · id, nome, plano"] -->|INICIOU| S["Sessao · id, data, minutos, concluida"]
    S -->|REPRODUZIU| T["Titulo · id, nome, tipo, ano"]
    T -->|PERTENCE_A| G["Genero · nome"]
```

## Executar

Com Docker Desktop e Compose, defina uma senha local de pelo menos oito caracteres criada para este exemplo.

```powershell
$env:NEO4J_PASSWORD = Read-Host 'Senha local do Neo4j'
docker compose up -d --wait
docker compose exec -T neo4j cypher-shell -u neo4j -p $env:NEO4J_PASSWORD -f /lab/01-carga.cypher
docker compose exec -T neo4j cypher-shell -u neo4j -p $env:NEO4J_PASSWORD -f /lab/02-consultas.cypher
```

Abra o [Neo4j Browser local](http://localhost:7474), use `neo4j` como usuário e execute os comandos de [visualização](cypher/03-visualizacoes.cypher) separadamente. Os três CSVs de exemplo ficam em [data](data). A carga usa restrições de unicidade e pode ser repetida com a mesma amostra.

## Perguntas e resultados esperados

| Pergunta | Referência para a amostra |
| --- | --- |
| Quais títulos chegam a mais perfis com conclusão? | A Nebulosa, Farol de Pedra e Órbita do Amanhã chegam a dois perfis cada. |
| Onde se concentra o tempo assistido? | Ficção científica soma 452 minutos. Drama soma 75 e Documentário soma 85. |
| O que sugerir a Lia? | Órbita do Amanhã pela afinidade com Noa. Mapa das Marés pela afinidade com Dani. |

O ranking usa perfis distintos com sessão concluída. A recomendação segue regras explícitas de afinidade e não requer um modelo treinado.

## Solução de problemas

- Se uma porta estiver ocupada, confira se o Neo4j Desktop está em execução e ajuste somente a porta publicada no Compose.
- Se já houver um volume com outra senha, reutilize a senha original ou inicie com outro nome de projeto Compose para obter um volume separado.
- Se o CSV estiver indisponível, confirme a montagem de `data/` no diretório de importação e execute a carga no contêiner.
- A amostra contém quatro perfis, seis títulos, três gêneros e onze sessões.


## Evidências de execução

A [validação no GitHub Actions](https://github.com/gsasr/dio-neo4j-streaming/actions/runs/50080108271) executou os scripts em Neo4j Community, repetiu a carga e verificou 24 nós. O artefato de saída do run contém os resultados das consultas.

O caminho abaixo representa os resultados verificados da recomendação para Lia. Em cada coluna, a afinidade passa por um título concluído por ambos os perfis.

```mermaid
flowchart TD
    Lia --> Nebulosa[A Nebulosa]
    Lia --> Farol[Farol de Pedra]
    Nebulosa --> Noa
    Farol --> Dani
    Noa --> Orbita[Órbita do Amanhã]
    Dani --> Mapa[Mapa das Marés]
```
