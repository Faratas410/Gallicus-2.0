# Gallicus 1.0 · Piano di sviluppo

## Stato corrente

**17 dicembre 2026 · Core Playable Candidate · CP-03 aperto.** Il gioco arriva all'Assenza del Registro. Manca una decisione umana sul rituale di base. La priorità è capire se una persona sa perché rischiare, riconosce le conseguenze e sceglie spontaneamente di riprovare.

| Evidenza | A cosa si riferisce | Cosa resta da fare |
| --- | --- | --- |
| Foundation Reset e Object-First Interaction Pass | FR-01 e OF-01…11 chiusi, compresi OF-06, OF-09 e OF-11 | Riprovare la comprensione senza aiuti sul candidato attuale |
| CP-01 e CP-02 | Stabilità e firma tecnica storiche. Export CP-02 su `51eba5b` | Identificare e provare l'eseguibile destinato alle persone |
| [CI completa Linux](https://github.com/Faratas410/Gallicus-2.0/actions/runs/49088206065) | `b86d12f`, otto scenari e 289 catture. Il job di gioco è passato al secondo tentativo dopo un arresto in importazione | Conservare il log se l'arresto si ripete. Il risultato appartiene a questo commit |
| [Consegna successiva](qa/2026-12-14-dot-cashout.md) | Base locale di questa revisione `bb8a694`. Dopo `b86d12f` sono cambiati documenti e validatore dell'incasso. Codice di gioco invariato | Eseguire il profilo completo sul commit scelto per CP-03 |
| Campagna, contenuti e presentazione | Implementati in misura sufficiente per percorrere la campagna in simulazione | Mancano prove umane registrate, accettazione CS-04 e chiusure successive |

## Prossimo step operativo

1. **Preparare CP-03.** Identificare commit, diff, manifest e hash dell'export Windows x64. Avviare fuori dall'editor su profilo pulito. `PLAYTEST_GALLICUS.cmd` esegue il progetto dai sorgenti con Godot. Registrare separatamente questa prova e quella sull'eseguibile esportato.
2. **Verificare il candidato.** Sullo stesso commit eseguire il checkpoint Linux `full` tramite `workflow_dispatch`. Conservare esiti di `static_contracts`, `runtime_routes` e `visual_stage`. Seguire il [piano dei test](testing.md) per input, ripresa, lingue e accessibilità.
3. **Osservare tre sessioni da 2–3 minuti.** Verificare il primo giro dalla firma al responso e alla scelta sulla posta. Annotare anche i passaggi non raggiunti. Completare a parte mouse e tastiera, 1280×720 e 1920×1080, IT/EN/ES, movimento ridotto e ripresa. Usare la [guida](playtest_guide.md). Raccogliere anche abbandoni e aiuti nel [registro](playtest_feedback_log.md). La preparazione può procedere mentre gira la CI.
4. **Registrare la decisione.** Per il go servono le prove tecniche e umane richieste, con esito esplicito. Se il giocatore si blocca, fraintende una scelta decisiva o perde progressi, classificare il problema, correggerlo e ripetere il tratto interessato prima di decidere. In assenza di prove CP-03 resta aperto. Con no-go si torna al nucleo. Con go si passa alla campagna.

## Ordine di lavoro

Le sette attività organizzano il lavoro dentro gli stage esistenti. I criteri di chiusura restano cumulativi.

| Ordine | Attività | Risultato che permette di avanzare |
| --- | --- | --- |
| 1 | Riallineamento documentale completato | Una direzione, uno stato verificabile e [decisioni aperte](product_decisions.md) separate dai vincoli |
| 2 | **Prossimo passo · Validazione del nucleo · CP-03** | Tre prove brevi e decisione go sul rituale |
| 3 | Validazione della campagna · CS-01…04 | Prima campagna umana cronometrata da profilo nuovo, ripresa e finale verificati. Individuare dove si perde interesse |
| 4 | Revisione del gameplay | Confrontare scelte, rischio, spesa e ripetizione con le osservazioni. Correggere i problemi dimostrati e riprovare prima di attribuirli alla durata |
| 5 | Evoluzione della campagna · CR-01…03 | Dopo CS-04 verificare come si percepiscono le Ere e i ricordi. Completare i contenuti necessari e ottenere il Content Lock |
| 6 | Rifinitura audiovisiva · AV-01…05 | Verificare chiarezza e fatica sull'intero arco, poi Audiovisual Lock |
| 7 | Preparazione commerciale · RL-01…03 | Release Lock, verifiche della build distribuita e percorso Steam autorizzato |

Se emerge un difetto di progressione durante la prima campagna, riportarlo al criterio CS interessato e verificarlo di nuovo. Se la prova sostiene il comportamento corrente, conservarlo. La quarta attività non impone un riequilibrio. Prima di ritoccare prezzi o tetti delle Ere servono le tre prove brevi e almeno una prima campagna cronometrata.

## Criteri di accettazione

### Core Playable Candidate

La sequenza resta CP-01 (playbook, tre percorsi consecutivi, quattro percorsi di prova sulla posta e tre uscite dal fascicolo), CP-02 (salvataggi, impostazioni, input, movimento ridotto, tre lingue ed export), CP-03 (prova interna e decisione). Verificare menu, nuova partita, Continua, offerta e firma, rituale fino al fascicolo, persistenza del volume, migrazione e leggibilità alle due risoluzioni. Per il go servono zero errori fatali, blocchi, salvataggi corrotti, risorse mancanti o testi di ripiego. Chiudere tutti i problemi Critical e Important.

Il piano originario congelava la campagna. Le autorizzazioni successive hanno già portato nel gioco firma, Silenzi, ultime scene, finale e materiali audiovisivi. Si prova ciò che esiste. Fino alla decisione si dà priorità alla stabilità e alla leggibilità del ciclo presente. Una nuova espansione richiede una decisione esplicita sul problema da risolvere.

### Campaign Spine

Dopo il go di CP-03, verificare i quattro pacchetti già implementati sulla stessa campagna. L'[analisi del ritmo](campaign_pacing.md) distingue percorsi, evidenze e tempo umano.

| Pacchetto | Cosa deve funzionare | Prova di chiusura |
| --- | --- | --- |
| CS-01 | Firma comportamentale, coerenza, fissazione e isteresi sotto `RunManager` | Ripetere campioni deterministici, controllare migrazione, valori predefiniti e salvataggio con ricarica |
| CS-02 | Silenzi, passaggio monotono delle Ere e transizione graduale invisibile su tre percorsi | Verificare che gli abbandoni non anticipino il Silenzio e che l'Era non alteri ricompense o probabilità di esito |
| CS-03 | Ripresa intermedia, passaggio dall'Era 3 allo stato 4 e Assenza persistente | Verificare che il gioco elimini il salvataggio del percorso al termine e che il Registro resti chiuso al riavvio. Nessun New Game+ |
| CS-04 | Percorso completo da un profilo pulito | Confrontare prova automatica accelerata, simulazione deterministica e prima campagna umana cronometrata con il riferimento di circa dieci ore significative. Checkpoint Linux `full` |

La firma, il contatore di stabilità e lo stato della transizione persistono nel salvataggio. `run_ended` mantiene il contratto per `REGISTRY_SILENCE` e `REGISTRY_ABSENCE` senza emettere un giudizio sul soggetto. La UI riceve la disponibilità a iniziare e lo stato terminale. Firma, soglie ed Ere restano interne.

### Content & Readability

Dopo CS-04, completare Archivio, testi e matrice `percorso × Era × esito`. Verificare che ogni finale dichiarato sia raggiungibile. Controllare sulle campagne rappresentative che la stessa sequenza non si ripeta per tre percorsi consecutivi nella stessa Era.

Per il **Content Lock** servono il checkpoint `full`, feedback di stato, rischio e conseguenza per ogni gesto e conferma delle azioni importanti. Verificare le tre lingue, incluse le righe dinamiche, a entrambe le risoluzioni. Eliminare percorsi ambigui, testi provvisori, tagli, ripieghi e richiami impropri al combattimento.

### Audiovisual Lock

Dopo il Content Lock verificare il segmento di riferimento (Media Vertical Slice), poi l'intera campagna. Confrontare quanto è già in scena con [arte](art_direction.md), [audio](audio_direction.md) e [regia](cinematic_direction.md).

- Oggetti rituali, ambienti e variazioni del Registro devono rispettare l'identità approvata. Controllare completezza, provenienza e assenza di segnali da combattimento.
- Verificare il legame tra gesto, effetto e conseguenza. Il movimento ridotto deve conservare informazioni e tempi di input.
- Ascoltare su casse e cuffie pietra, cera, bronzo, carta, folla e respiro insieme alla musica. Osservare la fatica su più percorsi e le differenze fra condizioni del Registro.
- Controllare introduzione, Silenzi, transizioni e finale nel motore. Chiudere con budget prestazionali rispettati alle due risoluzioni, prove di ascolto, immagini ispezionate e checkpoint `full`.

### Release Lock

Richiede le fasi precedenti, [checklist di prodotto](release_checklist.md) completata, CI Linux `full`, almeno tre campagne complete su build candidate e nessun Critical o Important aperto. Provare mouse e tastiera, IT/EN/ES, installazione pulita, nuovo profilo e migrazione. L'export Windows x64 deve avviarsi fuori dall'editor. Verificare crediti, licenze, metadati, note di rilascio, problemi residui non bloccanti e installazione del candidato Steam identificato dal client.

La firma `SIGNED FOR GALLICUS 1.0` riguarda il prodotto. Il lancio ha una procedura distinta.

## Percorso Steam

Questa sequenza accompagna gli stage del gioco senza sostituirne i gate.

| Quando | Consegna | Dipendenza |
| --- | --- | --- |
| Ora, durante CP-03 | stato partner/AppID, inventario diritti e bozze store | informazioni verificate; nessun nuovo sistema runtime |
| Appena materiali e survey sono pronti | review store e Coming Soon | decisioni commerciali e azioni autorizzate dal titolare |
| Dopo Content e Audiovisual Lock | candidato Steam e installazione dal client | build identificata, configurazione e prove di distribuzione |
| Al Release Lock | review build e preparazione lancio | gate prodotto, stato portale e tempi minimi verificati |
| Alla data confermata | pubblicazione e controllo build pubblica | signoff prodotto, approvazioni Steam e decisione del titolare |

La [procedura Steam](steam_release.md) distingue Coming Soon, installazione dal client e `PUBLISHED ON STEAM`. Pagamenti, invii, pubblicazioni e lancio richiedono le rispettive autorizzazioni.

## Come tenere aggiornato il piano

Per ogni pacchetto aggiornare la riga di stato e il passo successivo. Archiviare risultati dettagliati e prove datate a parte. Il [ciclo di sviluppo](development_workflow.md) governa la consegna, la [checklist](release_checklist.md) governa la firma. I checkpoint CP-03, CS-04, Content Lock, Audiovisual Lock e Release Lock richiedono il profilo completo. Intervenire su responsabilità, `GameEvents`, struttura dei messaggi o salvataggi durante CP solo per blocchi dimostrati. Ripetere il profilo `full` manuale sulle modifiche ai contratti, oltre ai controlli del dominio. Per le correzioni interne che li preservano seguire la mappa in [Testing](testing.md).

La [cronologia](support/cronologia_sviluppo_2026-12-16.md) conserva le prove di Foundation Reset, Object-First e CP-01/02 e le autorizzazioni che hanno ampliato la campagna.
