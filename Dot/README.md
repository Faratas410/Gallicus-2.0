# Gallicus | Consegna a Dot

12 dicembre 2026 · Core Playable Candidate · codice di riferimento `4cd7b5b` su `main`.

**Primo incarico.** Verifica il candidato da un checkout pulito, riproduci i problemi di gioco e correggi per primi quelli che rischiano di perdere progressi o far prendere decisioni su informazioni sbagliate. Parti dalle [prove tecniche](VERIFICHE.md), poi segui i casi sotto. Se un caso passa, conserva il risultato e prosegui.

Leggi [regole del repository](../AGENTS.md), [indice](../docs/README.md), [roadmap](../docs/development_plan.md), [qualità del codice](../docs/code_quality.md) e [grammatica degli oggetti](../docs/object_grammar.md). Il [rapporto del 12 dicembre](../docs/support/pass_2026-12-12.md) contiene i risultati originali. Per vedere solo le modifiche di gioco usa `git diff 0da06a9..4cd7b5b`.

## Cosa preservare

La campagna finisce con l'Assenza del Registro. RunManager governa fasi e conseguenze, GameEvents trasporta eventi e intenti, la UI presenta i dati. Conserva questa divisione anche quando estrai una funzione. Mantieni mouse, tastiera, Movimento ridotto e IT/EN/ES. Lavora su main, preserva modifiche indipendenti e lascia il lavoro locale salvo nuova richiesta esplicita di pubblicazione.

## Ordine di lavoro

### 1. Integrità di profilo e percorso

Il precedente difetto di doppia corruzione è stato corretto. [SaveManager](../scripts/systems/save_manager.gd) recupera il profilo. [SaveSystem](../scripts/systems/run/save_system.gd) gestisce copie e scritture. [SaveContinueBoundary](../scripts/systems/run/save_continue_boundary.gd) prova il candidato su uno stato temporaneo prima di applicarlo alla partita.

- **Regressione da mantenere.** Principale e prima copia illeggibili, seconda valida. Provare anche due file JSON formalmente validi con checkpoint inutilizzabili. Continue deve recuperare la partita giusta. Dopo due riavvii l'Era 4 deve restare terminale.
- **Rischio da verificare.** Simulare in un profilo sacrificabile un errore di scrittura durante il gioco e un errore di rinomina. Controllare se il giocatore viene avvertito quando il progresso non è stato registrato. Oggi alcuni rami emettono solo un avviso nel log. Se manca un riscontro, aggiungerlo all'interfaccia tramite il flusso esistente e provarlo nelle tre lingue.
- **Esito richiesto.** Una copia utile resta recuperabile dopo il fallimento. Al successivo avvio il menu offre solo azioni coerenti con il profilo. Verificare anche la cancellazione intenzionale dei checkpoint a fine percorso.

### 2. Quietanza, Banco e ultimo bando

Segui [RunManager](../scripts/systems/run_manager.gd) da `_receipt_preview` a `_settle_ledger_at_run_end` e `_bando_gap`. Il [payload](../scripts/systems/run/betting_payload_factory.gd) alimenta [UIRoot](../scripts/ui/ui_root.gd), [Vessa](../scripts/ui/manifesto_verdict.gd) e la [fascia dell'arena](../scripts/ui/ritual_status_header.gd).

- Riprodurre una posta di 24 con 5 trattenuti e quota 30. A parità di condizioni della cattura sono 19 incassabili, 11 mancanti e 6 Denari. Confrontare i valori prima del clic, dopo l'incasso e dopo Continue.
- Provare quota raggiunta esattamente, scadenza superata, debito che attraversa lo zero, conto già chiuso, quietanza bloccata e ultima arena. Il rilancio conserva la posta e aumenta la Pressione. Il patto che raddoppia la posta resta distinto.
- Verificare che un cambio di stato non lasci in alto una vecchia anteprima. Confrontare il [Registro chiuso](../scripts/ui/betting_circle_ui.gd) e il fascicolo quando l'ultimo bando sostituisce il premio ordinario.

### 3. Ritmo e memoria

Il pass ha aggiunto brevi scambi in [arena_characters.gd](../scripts/content/arena_characters.gd) dopo quattro e otto prove nelle prime tre Ere. Verificare `_campaign_gesture_echo` e il [foglio di Nerio](../scripts/ui/seat_case.gd) su entrambe le scelte del posto. Nessun richiamo prima della scena di origine o dopo il congedo.

Se si incassa presto, il conteggio delle prove può restare fermo. Ripetere due percorsi brevi alla stessa soglia e confrontare con il caricamento dello stesso checkpoint. Distinguere la ripetizione indesiderata tra percorsi dalla ripresa fedele di una scena. Annotare se il giocatore capisce perché non avanza.

Nelle nove simulazioni, 222 percorsi su 391 erano privi di scene di campagna. Con acquisti e seme `1782373819` osservare in particolare i percorsi 14–24. Dopo il congedo restano 4–6 percorsi. Gli scambi brevi non entrano nel conteggio delle scene. I due successi sull'ultimo bando hanno lo stesso seme `777001`. Il bot ora decide sul netto. Raccogliere riscontri umani prima di intervenire su prezzi, quota o tetti delle Ere.

### 4. Leggibilità e audio

Controllare a 1280×720 e 1920×1080, poi nella finestra 960×540. Provare testi lunghi, focus, doppio clic, pressione ripetuta di Invio e Movimento ridotto durante il conteggio. Sul [bus audio](../scripts/audio/sfx_bus.gd) verificare cambi ravvicinati del Favore, trionfo, tumulto e stop durante il Silenzio. Ascoltare con cuffie e casse. Con audio disattivato l'esito deve restare comprensibile.

## Consegna attesa da Dot

Per ogni difetto indica commit, profilo isolato, seme quando disponibile, percorso, input, atteso, osservato e gravità. Aggiungi la prova che falliva, la correzione minima, i controlli rieseguiti e una cattura comparabile per i cambi visivi. Aggiorna il documento del dominio interessato. Riporta a parte le decisioni di bilanciamento e i risultati umani ancora mancanti. Il pass si conclude prima della preparazione Steam.

[Cloud handoff · 14 December 2026](HANDOFF_2026-12-14.md)
