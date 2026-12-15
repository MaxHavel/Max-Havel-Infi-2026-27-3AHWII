-- 3NF-Zusatz (Plz, Bestellung): ort hängt nur von plz ab.
-- Migration für das Prisma-Schema aus prisma/schema.prisma.
-- Daten analog zu abgabe-3nf.sql (bestellung_denorm -> plz/bestellung).

-- CreateTable
CREATE TABLE "Plz" (
    "plz" TEXT NOT NULL PRIMARY KEY,
    "ort" TEXT NOT NULL
);

-- CreateTable
CREATE TABLE "Bestellung" (
    "bestell_nr" INTEGER NOT NULL PRIMARY KEY,
    "kunde" TEXT NOT NULL,
    "plz" TEXT NOT NULL,
    CONSTRAINT "Bestellung_plz_fkey" FOREIGN KEY ("plz") REFERENCES "Plz"("plz")
);

-- Insert
INSERT INTO "Plz" ("plz", "ort") VALUES ('1020', 'Wien'), ('4020', 'Linz'), ('8010', 'Graz');
INSERT INTO "Bestellung" ("bestell_nr", "kunde", "plz") VALUES (101, 'Auer', '1020'), (102, 'Beck', '1020'), (103, 'Cevik', '4020');
