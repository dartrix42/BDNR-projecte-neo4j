// a) Habitants registrats per cada padró
//Nou model:
MATCH (m:Municipi)-[:TE_PADRO]->(p:Padro)-[:CONTE_HABITATGE]->(h:Habitatge)
RETURN m.nom AS municipi,
       p.any_padro AS any_padro,
       count(h) AS total_habitatges
ORDER BY municipi, any_padro

//Model antic:
MATCH (h:Habitatge)
RETURN h.Municipi AS municipi,
       h.Any_Padro AS any_padro,
       count(h) AS total_habitatges
ORDER BY municipi, any_padro

// b) Municipis amb més habitants en un padró concret.
//Nou model:
MATCH (m:Municipi)-[:TE_PADRO]->(p:Padro {any_padro: "1881"})
      -[:CONTE_HABITATGE]->(h:Habitatge)
      <-[:VIU_A]-(i:Individu)
RETURN m.nom AS municipi,
       count(i) AS habitants
ORDER BY habitants DESC

//Model antic:
MATCH (i:Individu)-[:VIU]->(h:Habitatge)
WHERE h.Any_Padro = "1881"
RETURN h.Municipi AS municipi,
       count(i) AS habitants
ORDER BY habitants DESC
