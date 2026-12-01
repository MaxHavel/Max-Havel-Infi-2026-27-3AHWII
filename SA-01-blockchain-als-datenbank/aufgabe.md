# Aufgabe — SA-01: Blockchain als Datenbank

**Mitarbeit:** Die drei Beispiele sind Teil deiner Mitarbeitsnote. Beispiel 1
ist die Kernübung, Beispiel 2 ein Selbsttest, Beispiel 3 der Transfer auf eine
neue Situation. Abgabe nach Vorgabe deiner Lehrperson.

---

## Beispiel 1: Eine Kette Block für Block prüfen

Diese Kette liegt in einer Datenbank (Hashes gekürzt, Nonces erfunden):

| idx | prev_hash | merkle_root | nonce | hash     |
| --- | --------- | ----------- | ----- | -------- |
| 0   | `000…000` | `a41f…`     | 9812  | `000945…` |
| 1   | `000945…` | `7c02…`     | 856   | `0001b6…` |
| 2   | `0001b6…` | `e9d3…`     | 4791  | `0006a0…` |
| 3   | `0001b6…` | `51aa…`     | 2205  | `000d45…` |

**a)** Prüfe die Verweise: Welcher Block ist defekt, und woran genau sieht man
das ohne jedes Vorwissen über Kryptografie? Formuliere die Prüfregel in einem
Satz.

**Antwort:**  
Defekt ist **Block 3**. Das erkennt man ohne Kryptografie-Wissen durch einen einfachen Vergleich der Verweisfelder: `prev_hash(Block 1) = 000945…` stimmt mit `hash(Block 0)` überein, `prev_hash(Block 2) = 0001b6…` stimmt mit `hash(Block 1)` überein, aber `prev_hash(Block 3) = 0001b6…` stimmt **nicht** mit `hash(Block 2) = 0006a0…` überein. Block 3 verweist also fälschlich auf Block 1 statt auf seinen unmittelbaren Vorgänger Block 2.

**Prüfregel:** Eine Kette ist korrekt verkettet, wenn für jeden Block `i > 0` gilt: `prev_hash(i) == hash(i-1)` (und Block 0 den definierten Genesis-Vorgängerwert besitzt).

**b)** Jemand korrigiert `prev_hash` in Block 3 auf den richtigen Wert. Welche
zwei weiteren Felder dieses Blocks müssen danach neu berechnet werden, und
warum folgt daraus, dass auch Block 2 nicht mehr passt? Zeichne die
Abhängigkeitskette als Pfeile.

**Antwort:**  
Der richtige Wert ist `prev_hash(Block 3) = hash(Block 2) = "0006a0…"`. Sobald dieses Feld geändert wird, ändert sich der Inhalt des Block-Headers von Block 3. Da der Block-Hash aus dem Header berechnet wird (u. a. aus `idx`, `zeit`, `prev_hash`, `merkle_root`, `nonce`) und durch Proof of Work eine bestimmte Form haben muss (z. B. führende Hex-Nullen), ist der bisherige `hash = "000d45…"` nicht mehr gültig. Deshalb müssen **`nonce`** und **`hash`** neu berechnet werden: Block 3 muss erneut gemint werden, d. h. die Nonce wird so lange verändert, bis der neue Hash wieder die Schwierigkeitsbedingung erfüllt. Die `merkle_root` bleibt unverändert, sofern die Transaktionen in Block 3 nicht geändert wurden, weil sie nur aus den Transaktions-Hashes des Blocks gebildet wird.

**Zur Frage, ob Block 2 nicht mehr passt:** Block 2 selbst bleibt **gültig**, weil sein `prev_hash` weiterhin auf `hash(Block 1)` zeigt und sein eigener Inhalt unverändert ist. Die Kaskade wirkt in einer Blockchain nach **vorne** (zu nachfolgenden Blöcken), nicht nach hinten: Durch das Neuminen erhält Block 3 einen neuen Hash `hash(Block 3)'`, der vom alten `000d45…` abweicht. Gäbe es einen Block 4, dann würde dessen `prev_hash` noch auf den alten Hash von Block 3 zeigen und damit ungültig werden; dieser müsste dann ebenfalls neu gemint werden usw. Genau dieses Kaskadenprinzip zeigt das Lesson-Demo: Wird Block 1 geändert und neu gemint, passt danach `prev_hash(Block 2)` nicht mehr zu `hash(Block 1)'`.

**Abhängigkeitskette (Pfeile = „geht ein in / bestimmt“):**

```text
Transaktionen(Block k)
        |
        v
  merkle_root(Block k)
        |
        v
Header(Block k) = (idx, zeit, prev_hash, merkle_root, nonce)
        |
        v
   hash(Block k)  --(Proof of Work: Nonce suchen, bis Hash passt)-->
        |
        v
prev_hash(Block k+1)
        |
        v
Header(Block k+1) -> hash(Block k+1) -> prev_hash(Block k+2) -> ...
```

**Konkret für die gegebene Kette:**

```text
hash(Block 0)=000945… -> prev_hash(Block 1)=000945…  OK
hash(Block 1)=0001b6… -> prev_hash(Block 2)=0001b6…  OK
hash(Block 2)=0006a0… -> prev_hash(Block 3)=0001b6…  FEHLER (soll 0006a0… sein)

Korrektur: prev_hash(Block 3) := 0006a0…
        -> Header(Block 3) ändert sich
        -> nonce(Block 3) neu suchen, hash(Block 3) neu berechnen
        -> hash(Block 3)' != 000d45…
        -> Block 4 (falls vorhanden) müsste prev_hash anpassen und neu minen
```

**c)** In einer relationalen Tabelle ändert ein `UPDATE` genau eine Zeile.
Erkläre in zwei bis drei Sätzen, warum in dieser Kette ein `UPDATE` auf
`betrag` in `tx` **nie** eine lokale Angelegenheit bleibt.

**Antwort:**  
Ein `UPDATE` auf `betrag` in `tx` ändert den Inhalt einer Transaktion und damit ihren Transaktions-Hash; dadurch ändert sich die Merkle-Wurzel (`merkle_root`) des betroffenen Blocks, weil sie aus allen Transaktions-Hashes berechnet wird. Da die Merkle-Wurzel Teil des Block-Headers ist, wird auch der Block-Hash ungültig, und der Block muss mit einer neuen Nonce neu gemint werden. Der neue Block-Hash passt dann nicht mehr zum `prev_hash` des nachfolgenden Blocks, wodurch sich die Ungültigkeit kaskadenartig über alle weiteren Blöcke fortsetzt; deshalb gibt es in einer Blockchain statt `UPDATE` nur Gegenbuchungen als neue Transaktionen.

---

## Beispiel 2: Selbsttest im WÜ-Format

Vier Aussagen zur Blockchain als Datenbank. Kreuze **alle** zutreffenden an —
es können null bis vier sein.

| # | Aussage |
| - | ------- |
| A | Eine Blockchain ist eine append-only Datenbank: Zeilen werden angehängt, nicht geändert. |
| B | Ein Block-Hash sichert die Transaktionsdaten, weil im Hash die Beträge im Klartext stehen. |
| C | Die Merkle-Wurzel eines Blocks ändert sich, sobald ein einziger Betrag im Block geändert wird. |
| D | Ein 51-%-Angreifer muss nur einen Block neu minen, danach ist die Kette wieder gültig. |

**Antwort:** Richtig sind **A und C**.

**Begründung (Musterlösung):**
- **A richtig:** Die Kette wächst durch neue Blöcke; es gibt kein legitimes
  `UPDATE`/`DELETE`, nur ein Anhängen. Korrekturen erfolgen als Gegenbuchungen.
- **B falsch:** Im Hash stehen keine Beträge im Klartext, sondern eine kryptografische Prüfsumme über den Block-Header (inkl. `prev_hash`, `merkle_root`, `nonce` usw.). Der Hash sichert Daten durch Nachweisbarkeit von Änderungen, nicht durch Speicherung des Inhalts.
- **C richtig:** Die Merkle-Wurzel wird aus allen Transaktions-Hashes des Blocks gebildet; ein geänderter Betrag ändert den betreffenden Transaktions-Hash, dadurch den Pfad im Merkle-Baum und somit die Wurzel.
- **D falsch:** Der Folgeblock verweist über `prev_hash` auf den alten Hash. Wer einen Block ändert, muss ihn **und alle folgenden** neu minen und dabei mehr kumulierte Arbeit als der ehrliche Rest des Netzes aufbringen (Longest-Chain-/Most-Work-Regel).

---

## Beispiel 3: Transfer — Blockchain oder relationale Datenbank?

Ein Sportverein will seine Mitgliedsbeiträge, Bankverbindungen und
Trainingsanwesenheit verwalten — 4.000 Mitglieder, ein Büro, eine
Steuerberaterin. Ein Logistikverband will dagegen belegen, dass eine
Kühlkette lückenlos eingehalten wurde — beteiligt sind 40 Speditionen, die
einander nicht trauen.

**a)** Entscheide für **beide** Fälle begründet: relationale Datenbank oder
Blockchain? Nenne je zwei Kriterien (z. B. Schreibrechte, Löschpflicht,
Konfliktparteien, Datenmenge) und begründe damit deine Wahl.

**Antwort:**

**Fall 1 — Sportverein: relationale Datenbank.**  
Eine relationale Datenbank ist hier klar die bessere Wahl.
- **Schreibrechte / zentrale Kontrolle:** Es gibt eine klare, vertrauenswürdige Instanz (Büro, ggf. Steuerberaterin), die Daten pflegt. Es besteht kein Misstrauen zwischen vielen gleichberechtigten Schreibparteien; ein Administrator-/Rechtemodell einer RDBMS reicht aus und ist effizient.
- **Löschpflicht / Änderbarkeit (DSGVO):** Bankverbindungen und personenbezogene Mitgliedsdaten unterliegen Datenschutzanforderungen, einschließlich Korrektur- und Löschpflicht. In einer relationalen Datenbank sind `UPDATE` und `DELETE` Standardoperationen; eine Blockchain kann Daten konstruktionsbedingt nicht zuverlässig löschen.
- *Zusatzkriterium (Datenmenge/Kosten):* 4.000 Mitglieder sind für eine RDBMS trivial; eine Blockchain wäre unnötig langsam, teuer und komplex.

**Fall 2 — Logistikverband: Blockchain (bzw. verteiltes, manipulationssicheres Prüfprotokoll) ist sinnvoller.**  
Für den Nachweis der Kühlkette ist eine Blockchain eher geeignet als eine zentrale Datenbank.
- **Konfliktparteien / fehlendes Vertrauen:** 40 Speditionen, die einander nicht trauen, haben keinen gemeinsamen neutralen Betreiber, dem alle blind glauben. Eine Blockchain ermöglicht Prüfbarkeit ohne zentralen Treuhänder: Jeder Teilnehmer kann die Kette selbst prüfen.
- **Integrität / Auditierbarkeit / Provenienz:** Die lückenlose Kühlkette soll nachvollziehbar und nachträglich nicht unbemerkt manipulierbar sein. Die append-only-Eigenschaft, Hash-Verkettung und verteilte Replikation machen Änderungen an alten Einträgen nachweisbar und schaffen einen gemeinsamen, prüfbaren Verlauf.
- *Einschränkung:* Die Blockchain löst nur das Integritätsproblem der gespeicherten Daten, nicht automatisch das Vertrauensproblem der Datenerfassung (siehe b).

**b)** Im zweiten Fall schlägt jemand vor, die Temperaturmessungen „direkt
on-chain" zu speichern. Nenne das Kernproblem dieses Vorschlags (Stichwort:
Herkunft der Daten) und eine Alternative, die die Unveränderlichkeit trotzdem
nutzt.

**Antwort:**  
Das Kernproblem ist das **Oracle-Problem**: Die Blockchain garantiert nur, dass einmal gespeicherte Daten nachträglich nicht unbemerkt verändert werden (Integrität der Kette), aber nicht, dass die Daten an der Quelle korrekt, vollständig oder ehrlich erfasst wurden. Wenn ein Sensor defekt ist, falsch kalibriert wurde oder jemand absichtlich falsche Temperaturwerte liefert, steht auch der falsche Wert unveränderlich „sicher“ on-chain („Garbage in, garbage on-chain“).

**Alternative:** Die Temperaturmessungen werden off-chain in einem geeigneten System gespeichert (z. B. Datenbank/Logsystem der Sensoren), aber in regelmäßigen Abständen werden kryptografische **Hashes** der Messdatenbündel (ggf. samt Zeitstempel und digitaler Signatur des Sensors/Geräts) on-chain verankert. So kann später geprüft werden, ob die off-chain vorgelegten Messdaten noch zu den verankerten Hashes passen (Unveränderlichkeits-/Integritätsnachweis), ohne große Rohdatenmengen teuer on-chain zu speichern. Zusätzlich sollten vertrauenswürdige, kalibrierte und ggf. signierende Sensoren bzw. mehrere unabhängige Messquellen eingesetzt werden, um das Herkunftsproblem zu reduzieren.

**c)** Ein Angreifer kontrolliert 30 % der Rechenleistung. Erkläre, warum eine
Transaktion mit sechs Bestätigungen für ihn praktisch unumkehrbar ist — und
welche Bedingung sich ändert, wenn er 51 % erreicht.

**Antwort:**  
Bei **30 %** der Rechenleistung kontrolliert der Angreifer weniger Rechenleistung als der ehrliche Rest des Netzes (70 %). Für einen Reorg müsste er ab dem Block mit der Zieltransaktion eine alternative Kette geheim bauen und nicht nur diesen Block, sondern auch alle seitdem hinzugekommenen Bestätigungsblöcke neu minen, bis seine alternative Kette mehr kumulierte Arbeit hat als die ehrliche Kette. Da der ehrliche Rest im Durchschnitt schneller neue Blöcke findet, wächst sein Rückstand mit jeder Bestätigung sehr wahrscheinlich weiter an; nach sechs Bestätigungen ist ein erfolgreicher Aufholangriff deshalb praktisch extrem unwahrscheinlich, wenn auch nicht mathematisch absolut unmöglich (probabilistische Finalität).

Bei **51 %** (mehr als die Hälfte der Rechenleistung) ändert sich die entscheidende Bedingung: Der Angreifer kann im Durchschnitt schneller Blöcke erzeugen als der gesamte ehrliche Rest zusammen. Damit kann er eine parallele Kette aufbauen, eine bereits bestätigte Transaktion darin weglassen/doppelt ausgeben (Double Spending) und seine Kette später veröffentlichen; sobald sie mehr kumulierte Arbeit hat, akzeptieren die Knoten sie nach der Konsensregel als gültig. Sechs Bestätigungen bieten dann keinen verlässlichen Schutz mehr, weil der Angreifer die Mehrheit der Arbeit stellt.

---

## Hinweise zur Abgabe

- Antworten in ganzen Sätzen, Fachbegriffe aus dem Glossar verwenden.
- Zu Beispiel 1 gehört eine gezeichnete oder getippte Pfeilkette.
- Wer Code zeigen will: `deno task demo` im
  [Beispielprojekt](../../Beispielprojekte/sa-01-blockchain-als-datenbank/)
  ausführen und die Ausgabe zu Beispiel 1c mitbringen.
