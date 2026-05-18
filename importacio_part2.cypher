CREATE CONSTRAINT municipi_id IF NOT EXISTS
FOR (m:Municipi)
REQUIRE m.id_municipi IS UNIQUE;

CREATE CONSTRAINT padro_id IF NOT EXISTS
FOR (p:Padro)
REQUIRE p.id_padro IS UNIQUE;

CREATE CONSTRAINT habitatge_id IF NOT EXISTS
FOR (h:Habitatge)
REQUIRE h.id_habitatge IS UNIQUE;

CREATE CONSTRAINT individu_id IF NOT EXISTS
FOR (i:Individu)
REQUIRE i.id_individu IS UNIQUE;



// municipi


LOAD CSV WITH HEADERS
FROM 'file:///HABITATGES.csv' AS row

WITH row
WHERE row.Municipi IS NOT NULL
  AND row.Municipi <> ""

MERGE (m:Municipi {
    id_municipi: row.Municipi,
    nom: row.Municipi
});



// padro


LOAD CSV WITH HEADERS
FROM 'file:///HABITATGES.csv' AS row

WITH row
WHERE row.Municipi IS NOT NULL
  AND row.Any_Padro IS NOT NULL

MERGE (p:Padro {
    id_padro: row.Municipi + "_" + row.Any_Padro
})

SET p.any_padro = row.Any_Padro;



// relacio municipi -> padro


LOAD CSV WITH HEADERS
FROM 'file:///HABITATGES.csv' AS row

WITH row
WHERE row.Municipi IS NOT NULL
  AND row.Any_Padro IS NOT NULL

MATCH (m:Municipi {id_municipi: row.Municipi})
MATCH (p:Padro {
    id_padro: row.Municipi + "_" + row.Any_Padro
})

MERGE (m)-[:TE_PADRO]->(p);



// habitatge


LOAD CSV WITH HEADERS
FROM 'file:///HABITATGES.csv' AS row

WITH row
WHERE row.Id_Llar IS NOT NULL
  AND row.Municipi IS NOT NULL
  AND row.Any_Padro IS NOT NULL

MERGE (h:Habitatge {
    id_habitatge:
        row.Municipi + "_" +
        row.Any_Padro + "_" +
        row.Id_Llar
})

SET h.carrer = row.Carrer,
    h.numero = row.Numero,
    h.barri = row.Barri;



// relacio padro -> habitatge


LOAD CSV WITH HEADERS
FROM 'file:///HABITATGES.csv' AS row

WITH row
WHERE row.Id_Llar IS NOT NULL

MATCH (p:Padro {
    id_padro: row.Municipi + "_" + row.Any_Padro
})

MATCH (h:Habitatge {
    id_habitatge:
        row.Municipi + "_" +
        row.Any_Padro + "_" +
        row.Id_Llar
})

MERGE (p)-[:CONTE_HABITATGE]->(h);



// individu


LOAD CSV WITH HEADERS
FROM 'file:///INDIVIDUAL.csv' AS row

WITH row
WHERE row.Id_Persona IS NOT NULL

MERGE (i:Individu {
    id_individu: row.Id_Persona
})

SET i.name = row.Name,
    i.surname = row.Surname,
    i.second_surname = row.Second_Surname;



// relacio individu -> habitatge


LOAD CSV WITH HEADERS
FROM 'file:///INDIVIDUAL.csv' AS row

WITH row
WHERE row.Id_Persona IS NOT NULL
  AND row.Id_Llar IS NOT NULL

MATCH (i:Individu {
    id_individu: row.Id_Persona
})

MATCH (h:Habitatge {
    id_habitatge:
        row.Municipi + "_" +
        row.Any_Padro + "_" +
        row.Id_Llar
})

MERGE (i)-[:VIU_A]->(h);