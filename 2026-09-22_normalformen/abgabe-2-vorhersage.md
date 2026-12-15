# Abgabe 2 (KM5-01 Ergänzung) — Vorhersage vor dem Ausführen

Beleg: Projekt `2026-09-22_normalformen` (Deno + Prisma 7, SQLite, Adapter
`PrismaLibSql`). Die Vorhersage steht **vor** dem ersten Ausführen; die
tatsächliche Ausführung erfolgt über `deno task seed` und `deno task demo`.

## Vorhersage 1: Top-Künstler nach Track-Anzahl

```text
Top-Künstler (nach Track-Anzahl, LIMIT 5):
1) Nova    – 3 Tracks
2) Pixel   – 2 Tracks
3) Solveig – 1 Track
4) Ohne Label – 1 Track
```

Begründung: Die Seed-Daten geben Nova die Songs „Nordlicht", „Glut",
„Funkeln"; Pixel die Songs „Pixelstaub", „Raster"; Solveig „Fjord"; „Ohne
Label" hat „Kurz". Die Reihenfolge ergibt sich aus `ORDER BY tracks DESC`
(und bei Gleichstand aus der Gruppierung), die LIMIT 5 wird von 4 Künstlern
nicht gekürzt.

## Vorhersage 2: COUNT(*) vs. COUNT(label_id)

```text
{ alle: 4, mitLabel: 3 }
```

`COUNT(*)` zählt alle 4 Künstler; `COUNT(label_id)` ignoriert NULL, und
„Ohne Label" hat kein Label (`label_id` ist NULL) → 3 Künstler mit Label.

## Vorhersage 3: Songs pro Playlist (N:M-Relation)

```text
[ { name: "Focus", anzahl: 3 }, { name: "Workout", anzahl: 2 } ]
```

Focus enthält die Songs Nordlicht, Pixelstaub und Fjord (3); Workout enthält
Glut und Pixelstaub (2). Die N:M-Relation `Playlist <-> Song` ist über die
Zwischentabelle `_PlaylistToSong` abgebildet (5 Verknüpfungszeilen:
Focus × 3, Workout × 2).
