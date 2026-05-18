CREATE CONSTRAINT habitatge_id IF NOT EXISTS
FOR (h:Habitatge)
REQUIRE h.id_habitatge IS UNIQUE;

CREATE CONSTRAINT individu_id IF NOT EXISTS
FOR (i:Individu)
REQUIRE i.id IS UNIQUE;


//Habitatges

LOAD CSV WITH HEADERS FROM 'file:///HABITATGES.csv' AS row
WITH row
WHERE row.Municipi IS NOT NULL
  AND row.Municipi <> ''
  AND row.Id_Llar IS NOT NULL
  AND row.Id_Llar <> ''
  AND row.Any_Padro IS NOT NULL
  AND row.Any_Padro <> ''

MERGE (h:Habitatge {
    id_habitatge: row.Municipi + '_' + row.Any_Padro + '_' + row.Id_Llar
})
SET
    h.municipi = row.Municipi,
    h.id_llar = toInteger(row.Id_Llar),
    h.any_padro = toInteger(row.Any_Padro),
    h.carrer = row.Carrer,
    h.numero = CASE
        WHEN row.Numero IS NULL OR row.Numero = '' THEN NULL
        ELSE toInteger(toFloat(row.Numero))
    END;


//Individus
LOAD CSV WITH HEADERS FROM 'file:///INDIVIDUAL.csv' AS row
WITH row
WHERE row.Id IS NOT NULL
  AND row.Id <> ''

MERGE (i:Individu {
    id: toInteger(row.Id)
})
SET
    i.any_padro = CASE
        WHEN row.Year IS NULL OR row.Year = '' THEN NULL
        ELSE toInteger(row.Year)
    END,
    i.name = row.name,
    i.surname = row.surname,
    i.second_surname = row.second_surname;


//viu
LOAD CSV WITH HEADERS FROM 'file:///VIU.csv' AS row
WITH row
WHERE row.IND IS NOT NULL
  AND row.IND <> ''
  AND row.HOUSE_ID IS NOT NULL
  AND row.HOUSE_ID <> ''
  AND row.Location IS NOT NULL
  AND row.Location <> ''
  AND row.Year IS NOT NULL
  AND row.Year <> ''

MATCH (i:Individu {id: toInteger(row.IND)})
MATCH (h:Habitatge {
    id_habitatge: row.Location + '_' + row.Year + '_' + row.HOUSE_ID
})
MERGE (i)-[v:VIU]->(h)
SET
    v.location = row.Location,
    v.year = toInteger(row.Year);


//Familia
LOAD CSV WITH HEADERS FROM 'file:///FAMILIA.csv' AS row
WITH row
WHERE row.ID_1 IS NOT NULL
  AND row.ID_1 <> ''
  AND row.ID_2 IS NOT NULL
  AND row.ID_2 <> ''

MATCH (i1:Individu {id: toInteger(row.ID_1)})
MATCH (i2:Individu {id: toInteger(row.ID_2)})
MERGE (i1)-[f:FAMILIA]->(i2)
SET
    f.relacio = row.Relacio,
    f.relacio_harmonitzada = row.Relacio_Harmonitzada;


//same_as
LOAD CSV WITH HEADERS FROM 'file:///SAME_AS.csv' AS row
WITH row
WHERE row.Id_A IS NOT NULL
  AND row.Id_A <> ''
  AND row.Id_B IS NOT NULL
  AND row.Id_B <> ''

MATCH (i1:Individu {id: toInteger(row.Id_A)})
MATCH (i2:Individu {id: toInteger(row.Id_B)})
MERGE (i1)-[:SAME_AS]->(i2);