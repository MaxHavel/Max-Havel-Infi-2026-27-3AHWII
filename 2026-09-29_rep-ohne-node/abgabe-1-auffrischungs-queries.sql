-- Aufgabe 1 (UE 2026-09-29, "Rep ohne Node"): die fünf Auffrischungs-Queries
-- aus Lesson 0001 §4 als reine SQL-Datei, je ein Kommentar, was die Query
-- beantwortet und welche Erwartung sich aus dem Seed ergibt.
-- Ausführen: sqlite3 musik-mini.db < seed-music-mini.sql
--            sqlite3 musik-mini.db < abgabe-1-auffrischungs-queries.sql
-- Die fünf Queries entsprechen den Abfragen in main.ts (deno task run).

-- 1. Top-Künstler nach Track-Anzahl (Top 5).
--    JOIN über kuenstler_id, GROUP BY je Künstler, COUNT(*) zählt die Songs,
--    ORDER BY + LIMIT liefern die Rangliste.
--    Erwartung (Seed): Auer 3, Demir 2, Frei 2, Beck 1, Cevik 1.
SELECT k.name, COUNT(*) AS tracks
FROM kuenstler k JOIN song s ON s.kuenstler_id = k.id
GROUP BY k.id
ORDER BY tracks DESC
LIMIT 5;

-- 2. Künstlerpaare desselben Labels (Self-JOIN, x.id < y.id).
--    Selbst-Join über kuenstler.label_id; x.id < y.id verhindert die
--    Doppelungen (Auer/Beck und Beck/Auer) und Paare mit sich selbst.
--    Erwartung (Seed): Auer/Beck (Nordklang), Cevik/Demir, Cevik/Egger,
--    Demir/Egger (Suedton).
SELECT x.name AS a, y.name AS b, l.name AS label
FROM kuenstler x
JOIN kuenstler y ON x.label_id = y.label_id AND x.id < y.id
JOIN label l ON l.id = x.label_id;

-- 3. Labels mit mehr als einem Künstler (HAVING filtert nach GROUP BY).
--    WHERE würde vor dem Gruppieren wirken; die Bedingung "mehr als 1
--    Künstler" sitzt in der Gruppe, also HAVING.
--    Erwartung (Seed): Nordklang (2), Suedton (3).
SELECT l.name, COUNT(*) AS n
FROM kuenstler k JOIN label l ON l.id = k.label_id
GROUP BY l.id
HAVING COUNT(*) > 1;

-- 4. COUNT(*) vs. COUNT(label_id): NULL-Werte zählen nur im ersten Wert mit.
--    Frei hat kein Label (label_id NULL) und wird nur in COUNT(*) gezählt.
--    Erwartung (Seed): 6 gesamt, 5 mit Label.
SELECT COUNT(*) AS alle, COUNT(label_id) AS mit_label FROM kuenstler;

-- 5. WHERE + HAVING kombiniert: Künstler mit mindestens zwei Songs, die
--    länger als 200 Sekunden sind. WHERE filtert die Songs vor dem
--    Gruppieren, HAVING prüft danach die Gruppengröße.
--    Erwartung (Seed): Auer (210 s, 240 s).
SELECT k.name, COUNT(*) AS n
FROM kuenstler k JOIN song s ON s.kuenstler_id = k.id
WHERE s.dauer_sek > 200
GROUP BY k.id
HAVING COUNT(*) >= 2;
