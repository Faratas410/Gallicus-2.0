# Registro dei playtest di Gallicus

## Stato delle prove umane

| Prova | Stato registrato | Evidenza da raccogliere |
| --- | --- | --- |
| CP-03 | Prova parziale CP03-P1 su `8633875`. Important aperto, go bloccato | Tre prove da 2–3 minuti, copertura e audit IT/EN/ES secondo la [guida](playtest_guide.md#cp-03--tre-prove-brevi). |
| Prima campagna cronometrata | `NOT_RUN` | Almeno una prima campagna umana da profilo pulito fino all'Assenza per `CS-04`, dopo il go CP-03. |
| Release Lock | `NOT_RUN` | Almeno tre campagne umane complete sulle build candidate. |

Queste righe indicano lo stato del registro corrente. Per i problemi emersi su una build precedente, riprodurre sulla build candidata e collegare le due evidenze. Consultare [Testing](testing.md) per lo stato del checkpoint Linux e delle verifiche tecniche.

## Primo giro CP-03

Una riga per prova, con lo stesso ID usato nella tabella delle sessioni. Indicare «non raggiunto» per le decisioni ancora da osservare.

| ID | Tempo alla firma | Primo dubbio o aiuto | Stato a 2 min | Stato a 3 min o all'uscita | Che cosa rischiava secondo la persona | Altro giro e motivo |
| --- | --- | --- | --- | --- | --- | --- |
| CP03-P1 | Non raggiunta | Azione da compiere poco chiara. Aiuti non documentati | Uscita prima di 2 min | Prima offerta, nessun patto attivo | Non rilevato | Non rilevato |

## Sessioni

Una riga per prova breve o segmento di campagna. Usare lo stesso ID campagna per le riprese. Collegare note, evidenze e issue tramite ID. Indicare se la sessione è conclusa, sospesa, abbandonata o bloccata. Per i segmenti interrotti indicare l'ultimo punto raggiunto e la completezza del log.

| Data e ID | Tipo e ID campagna | Candidato, diff, manifest/hash | Profilo e ripresa | Lingua, risoluzione, input, movimento, audio | Inizio e fine | Attivo, fascicolo, pause | Esito e ultimo punto | Route, aiuti ed evidenze |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 17/12/2026 CP03-P1 | Prova breve, interrotta | `8633875` pulito, SHA-256 EXE `1C35814AD1C6D489455D90E22297D92F37C17D35B1123457FB39C7C9396A227C` | Prova-1, nuovo | IT, 1280×720, movimento standard da profilo. Input e audio ignoti | 12:36:01,50 – 12:36:44,98 | 43,48 s di processo. Tempi di gioco e pause non accertati | Uscita 0, `BET_OFFER` arena 1, zero arene superate | `sessioni.txt`, `profile.save` e `run.save` locali. Nessun log di giro completo. Apertura del libro e motivo di uscita ignoti |

Per la sintesi di campagna riportare per persona la somma dei tempi delle sessioni, il tempo attivo dal log, i minuti di fascicolo e le pause, oltre a percorsi, Ere, scene viste, tratto più lungo di solo rito e tempo dopo il congedo. Abbinare al momento osservato i riscontri su rischio, memoria, voglia di continuare, affaticamento e fine. Calcolare la mediana delle campagne concluse indicando il numero di campagne e mantenere visibili quelle interrotte.

## Audit lingua e risoluzione

Una riga per combinazione osservata. Registrare superfici e stati effettivi, incluse le differenze di interpretazione della stessa scelta. Segnare le celle ancora da verificare nella sintesi CP-03.

| Candidato | Lingua | Risoluzione | Superficie e stato | Leggibilità, fallback, focus e comprensione | Esito ed evidenza |
| --- | --- | --- | --- | --- | --- |
| `8633875` | IT | 1280×720 | Intro, dialogo e scelta | Discontinuità e azione poco chiara. Focus e fallback non verificati | CP03-P1 parziale. Matrice da ripetere |

## Osservazioni e interventi

Ogni osservazione riporta il gesto o lo stato, ciò che la persona si aspettava e ciò che è accaduto. Tenere riconoscibili le parole del partecipante, l'aiuto del moderatore e l'interpretazione successiva. Assegnare owner, severità e decisione secondo la [guida](playtest_guide.md#classificare-e-decidere).

| ID e sessione | Area, momento e configurazione | Osservazione, atteso, osservato e intervento | Severità | Decisione e motivazione | Owner e stage | Stato, candidato ed evidenza del retest |
| --- | --- | --- | --- | --- | --- | --- |
| P1-01 · CP03-P1 | Ingresso e prima scelta IT 720p | «Premium landing page nella intro», «i dialoghi staccano troppo il gameplay», «fried iper saturato» e «non si capisce nulla di quello che bisogna fare». Obiettivo della prova era arrivare alla firma senza guida. Nessun intervento documentato | Important | [Riprogettare il flusso e rivedere la sceneggiatura](Neon/README.md). Verificare se il giocatore riconosce azione e differenza fra le offerte | Neon, revisione Codex · CP-03 | Aperto su `8633875`, retest da eseguire |

Per marcare `Fixed` registrare il candidato del retest e le verifiche pertinenti da [Testing](testing.md), con riscontro umano quando il problema riguarda comprensione o percezione. Per `Defer` indicare lo stage responsabile. Le issue `Critical` e `Important` irrisolte bloccano CP-03 e Release Lock.

## Esiti di gate

Registrare il go/no-go di CP-03 con le tre prove umane, la matrice lingue e la prova tecnica `full` del candidato. Lasciare aperto quando manca evidenza. Collegare al risultato nella [roadmap](development_plan.md) e riportare per ogni condizione mancante il responsabile e il retest previsto.

| Data e candidato | Gate | Copertura umana | Verifica tecnica e export | Problemi aperti | Decisione, motivazione e owner |
| --- | --- | --- | --- | --- | --- |
| 17/12/2026 · `8633875` | CP-03 | Una prova interrotta | Linux full passato, EXE identificato sopra | P1-01, tre prove e matrice sul nuovo candidato | Aperto. Neon implementa, Codex verifica, decisione umana dopo retest |
