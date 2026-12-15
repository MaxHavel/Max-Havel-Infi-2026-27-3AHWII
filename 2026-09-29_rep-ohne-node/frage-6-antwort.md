# Frage 6 des Leseauftrags — schriftliche Antwort (5–6 Sätze)

Quelle: HK Lee, „Drizzle ORM vs Prisma in 2026", DEV Community.

Der Artikel stellt zwei Denkweisen gegenüber: *abstraction-first* (Prisma denkt
für dich, SQL versteckt sich) und *SQL-first* (Drizzle denkt mit dir, du
schreibst SQL). Unsere Lage entspricht dem Artikel: Deno bringt ein eingebautes
`node:sqlite` mit, aber Prisma 7 verlangt unter Node zwingend einen Driver
Adapter (nativer `better-sqlite3`); `npm i prisma` ohne Version zieht aktuell
ein 8.0.0-RC, dessen `init` keine Schema-Scaffolding-Optionen mehr bietet.
Weil genau diese Toolchain nicht stabil läuft, fahren wir im Unterricht zuerst
reines SQL (Deno + `node:sqlite` + `sqlite3`-CLI), um JOIN, GROUP BY, HAVING
und COUNT-Sichtweisen wirklich zu sehen und zu begreifen. Ein ORM soll erst
später folgen, weil die Konzepte verstanden sind und dann die Vorteile (Typen,
generierte Client) gezeigt werden können. Entscheidend ist, dass wir uns nicht
für Prisma entscheiden: laut Artikel ist Drizzle die bessere Wahl, wenn wir
mit SQL arbeiten und die erzeugten Abfragen kontrollieren wollen.
