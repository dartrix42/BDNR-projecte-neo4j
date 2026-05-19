// a) Per a cada padró (any) de Castellví de Rosanes, retorna l’any de padró, el número d'habitants, i la llista de cognoms. Elimina duplicats i “nan”.
MATCH (i:Individu)-[v:VIU]->(h:Habitatge)
WHERE v.location = 'CR'
  AND i.surname IS NOT NULL
  AND toLower(i.surname) <> 'nan'
WITH v.year AS any,
     collect(DISTINCT i.id) AS habitants,
     collect(DISTINCT i.surname) AS cognoms
RETURN any,
       size(habitants) AS num_habitants,
       cognoms
ORDER BY any

// b) Retorna el nom de les persones que vivien al mateix habitatge que "rafel marti" (no té segon cognom) segons el padró de 1838 de Sant Feliu de Llobregat (SFLL). Retorna la informació en mode graf i mode llista.
MATCH (target:Individu)
WHERE toLower(target.name + " " + target.surname) = "rafel marti"
MATCH (target)-[v:VIU]->(h:Habitatge)
WHERE v.year = 1838
  AND v.location = "SFLL"
MATCH (altres:Individu)-[:VIU]->(h)
WHERE altres <> target
RETURN target, h, altres

// c) Retorna totes les aparicions de "miguel estape bofill". Fes servir la relació SAME_AS per poder retornar totes les instancies, independentment de si hi ha variacions lèxiques (ex. diferents formes d'escriure el seu nom/cognoms). Mostra la informació en forma de taula: el nom, la llista de cognoms i la llista de segon cognom (elimina duplicats).
MATCH (i:Individu)
WHERE toLower(i.name + " " + i.surname + " " + coalesce(i.second_surname,"")) = "miguel estape bofill"
MATCH (i)-[:SAME_AS*0..]-(variacio:Individu)
WITH DISTINCT variacio
RETURN
    collect(DISTINCT variacio.name) AS noms,
    collect(DISTINCT variacio.surname) AS cognoms,
    collect(DISTINCT variacio.second_surname) AS segon_cognom

// d) Mitja de fills a Sant Feliu de Llobregat l’any 1881 per família. Mostreu el total de fills, el nombre d’habitatges i la mitja de fills per habitatge. Fes servir CALL per obtenir el nombre de llars.
MATCH (i:Individu)-[v:VIU]->(h:Habitatge)
WHERE v.location = "SFLL"
  AND v.year = 1881
WITH h, count(i) AS num_fills
WITH collect(num_fills) AS fills_per_llar,
     sum(num_fills) AS total_fills,
     size(collect(h)) AS num_llars
RETURN
    total_fills,
    num_llars,
    CASE
        WHEN num_llars = 0 THEN 0
        ELSE toFloat(total_fills) / num_llars
    END AS mitjana_fills

// e) Mostreu les famílies de Castellví de Rosanes amb més de 3 fills. Mostreu el nom i cognoms del cap de família i el nombre de fills. Ordeneu-les pel nombre de fills fins a un límit de 20, de més a menys.
MATCH (fill:Individu)-[f:FAMILIA]->(cap:Individu)
MATCH (fill)-[v:VIU]->(h:Habitatge)
MATCH (cap)-[v2:VIU]->(h)
WHERE v.location = "CR"
  AND v2.location = "CR"
  AND v.year = v2.year
  AND toLower(f.relacio_harmonitzada) CONTAINS "fill"
WITH cap, h, count(DISTINCT fill) AS num_fills
WHERE num_fills > 3
RETURN
    cap.name AS nom,
    cap.surname AS cognom,
    cap.second_surname AS segon_cognom,
    num_fills
ORDER BY num_fills DESC
LIMIT 20

// f) Per cada padró/any de Sant Feliu de Llobregat, mostra el carrer amb menys habitants i el nombre d’habitants en aquell carrer. Fes servir la funció min() i CALL per obtenir el nombre mínim d’habitants. Ordena els resultats per any de forma ascendent.
MATCH (i:Individu)-[v:VIU]->(h:Habitatge)
WHERE v.location = "SFLL"
  AND h.carrer IS NOT NULL
  AND h.carrer <> ""
WITH v.year AS any,
     h.carrer AS carrer,
     count(DISTINCT i) AS habitants
CALL {
    WITH any
    MATCH (i2:Individu)-[v2:VIU]->(h2:Habitatge)
    WHERE v2.location = "SFLL"
      AND v2.year = any
      AND h2.carrer IS NOT NULL
      AND h2.carrer <> ""
    WITH h2.carrer AS carrer2,
         count(DISTINCT i2) AS habitants2
    RETURN min(habitants2) AS min_habitants
}
WHERE habitants = min_habitants
RETURN
    any,
    carrer,
    habitants
ORDER BY any ASC

