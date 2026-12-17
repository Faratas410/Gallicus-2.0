# Guida al playtest di Gallicus

## Ordine delle prove

1. Condurre tre sessioni umane CP-03, ciascuna da 2–3 minuti, su una build interna identificata. Raccogliere le osservazioni e il risultato del checkpoint Linux `full` sul commit candidato per la decisione go/no-go.
2. Con decisione go, cronometrare almeno una prima campagna umana da profilo pulito fino all'Assenza del Registro per il percorso verso `CS-04`.
3. Al Release Lock servono almeno tre campagne umane complete sulle build candidate e le altre prove di release.

La [roadmap](development_plan.md) definisce i gate. La [mappa delle verifiche](testing.md) descrive i controlli tecnici e il [registro](playtest_feedback_log.md) raccoglie sessioni, riscontri e decisioni.

## Avvio rapido dalla build CP-03

Estrarre tutto lo ZIP in una cartella scrivibile. Aprire `AVVIA_CP03.cmd` accanto a `Gallicus.exe`, selezionare un profilo nuovo con 1, 2 o 3. Per riprendere scegliere lo stesso numero. Il [launcher dell'export](../tools/AVVIA_CP03.cmd) conserva dati e orari di processo in `Profili/Prova-N/` accanto all'eseguibile. Ogni profilo si usa da una sola istanza alla volta. Un'altra estrazione in una cartella nuova offre tre profili puliti senza cancellare i precedenti.

Il file `sessioni.txt` registra apertura e chiusura del processo. Per misurare il giro usare il cronometro del moderatore. L'avvio diretto dell'EXE usa invece il profilo ordinario.

## Preparare la sessione

- Identificare commit, diff locale incluso, tipo di build, sistema e risoluzione. Per un export conservare manifest e SHA-256. Per Steam registrare anche BuildID e branch.
- Assegnare un codice al partecipante e registrare familiarità con il gioco, lingua di lettura, input, Movimento ridotto, casse o cuffie, ora d'inizio e fine. Partire da un profilo pulito per ogni primo tentativo. Conservare il profilo per le prove di ripresa.
- Per il checkout Windows già importato con Godot 4.7.2 e Python 3, aprire `PLAYTEST_GALLICUS.cmd`. Gli slot 1–3 sono per le prove brevi e 4–6 per le campagne. Scegliere uno slot nuovo alla prima partita, lo stesso alla ripresa. Ogni slot ha la propria cartella in `artifacts/playtest/` e si usa da una sola istanza alla volta.
- Il launcher del checkout aggiorna `sessioni.txt`, prepara `osservazioni.md` e genera `tempi.txt` quando è disponibile un log di percorsi conclusi. Per il gate dell'export avviare anche l'EXE fuori dall'editor da profilo isolato. Per la prova di distribuzione seguire [la procedura Steam](steam_release.md).

## Moderare il primo tentativo

Consegnare il gioco e dire «Inizia e gioca come faresti da solo». Lasciare che la persona scelga cosa leggere, saltare o provare. Tenere riservate durata attesa, condizioni delle Ere, risultati delle scelte e significato del finale. Annotare prima ciò che fa da sola, poi fare domande a un passaggio naturale. Per una previsione, usare «Che cosa ti aspetti se lo fai?» e annotare la risposta prima del gesto.

Se si blocca, segnare punto e durata. Chiedere che cosa stava cercando di fare e che cosa si aspettava. Se serve, offrire il minimo aiuto, riportare le parole usate e annotare ciò che cambia dopo l'intervento. Registrare uno stop o un abbandono con l'ultimo punto raggiunto e la motivazione riferita, se disponibile.

## CP-03 · Tre prove brevi

La prima prova serve a capire se la persona trova la prossima azione, capisce la posta e vuole continuare. Preparare lingua e comandi prima di partire. Cronometrare dal primo input su Nuova partita, includendo il prologo. Lasciare libera la scelta di saltarlo. Non spiegare il rito e non accelerarlo.

| Quando | Cosa annotare |
| --- | --- |
| Primo minuto | Primo gesto autonomo, primo dubbio e tempo fino alla firma |
| A due minuti | Ultimo passaggio raggiunto senza aiuto e scelta che la persona sta cercando di fare |
| Entro tre minuti | Alla prima pausa naturale, annotare se si è visto il responso, cosa si rischia e se la persona vuole fare un altro giro |

A tre minuti segnare il punto raggiunto anche se il percorso è incompleto. Il gioco resta aperto. Registrare a parte l'eventuale prosecuzione volontaria. Se la persona non arriva al bivio, registrare il blocco o il tempo assorbito dai passaggi precedenti. Evitare di attribuirle un giudizio sul rilancio.

Per le **tre prove** usare preferibilmente tre primi ingressi indipendenti. Ripetizioni della stessa persona vanno identificate come tali. Al termine chiedere soltanto «Che cosa stavi cercando di fare?», «Cosa potevi perdere?» e «Giocheresti ancora? Perché?». Le domande di dettaglio sotto servono per approfondire dopo il giro.

Completare separatamente i controlli su mouse e tastiera, 1280×720 e 1920×1080, Movimento ridotto, ripresa, fascicolo e audit delle lingue. Non forzare queste verifiche dentro i tre minuti.

### Cosa osservare durante il percorso

| Momento | Osservazione o domanda neutra |
| --- | --- |
| Soglia e prologo | Come inizia? Dopo l'ingresso, «Chi pensi di essere qui? Che cosa vuoi fare adesso?» |
| Registro e firma | Quale oggetto usa per capire e confermare la promessa? «Che cosa ti aspetti che cambi dopo la firma?» |
| Patto, Gradinata e Rito | Quale segnale collega all'azione? «Cosa ti ha fatto scegliere quel gesto? Cosa è cambiato dopo?» |
| Posta | Prima della scelta, «Che cosa succederebbe con ciascuna opzione che vedi?» Se utile, chiedere cosa si aspetta per Gloria, Denari e bando prima di leggere l'effetto. Registrare previsione e risultato, incluso il motivo attribuito a un'opzione bloccata. |
| Fascicolo e ripresa | «Dove cercheresti quello che è successo? Da dove pensi di riprendere?» Annotare ciò che la persona trova e ciò che riconosce dopo Continua. |
| Fine dei 2–3 minuti | Annotare se la persona avvia un altro percorso di sua iniziativa. «Quale scelta rifaresti volentieri? C'è stato un punto in cui avresti smesso?» Annotare il momento indicato e il motivo. |

Registrare le route e le linguette effettivamente attraversate. La copertura del gate comprende incasso, rilancio, condanna e Registro finale, oltre a scommessa successiva, nuovo percorso e ritorno al menu dal fascicolo. Per il Registro finale osservare il fascicolo quando si chiude questa route e verificare la disponibilità delle azioni. Se una route non emerge nel primo tentativo, completare la copertura con una prova mirata e indicare come è stata raggiunta. Classificare come non osservate le route che restano scoperte. Gli [scenari smoke](testing.md#smoke-runtime) danno la prova tecnica delle transizioni.

### Confrontare IT, EN ed ES

Sulla stessa build aprire gli stessi stati comparabili a 1280×720 e 1920×1080. Per ciascuna delle sei combinazioni segnare le schermate ispezionate e gli ingombri reali. Passare da menu e Opzioni a Registro e firma, Patto, Gradinata, Rito, posta, fascicolo e Archivio quando disponibili. Controllare copy dinamico, coerenza dei termini, fallback, clipping, focus e segnali equivalenti con audio disattivato. Per la lettura, chiedere a chi conosce la lingua di spiegare l'effetto che si aspetta dal testo. Annotare differenze nella comprensione e distinguere lingua, dimensione e stato mostrato. Il riferimento lessicale è [Accessibilità e localizzazione](accessibility_localization.md).

### Decisione go/no-go

Riassumere le tre sessioni, il checkpoint Linux `full` del candidato, l'avvio dell'export da profilo pulito, la copertura dei percorsi e l'audit delle lingue. Registrare un **go** esplicito quando sono documentati i gate CP-03 e ci sono zero `Critical` e zero `Important` irrisolti. Se una condizione fallisce, registrare **no-go**, motivazione, owner e prova da ripetere. Se manca evidenza, lasciare il gate aperto e indicare la prova mancante. La decisione va nel [registro](playtest_feedback_log.md) e nella [roadmap](development_plan.md).

## Prima campagna umana cronometrata

Partire da profilo pulito e lasciare la persona giocare attraverso più sessioni se preferisce. Fare almeno una chiusura con ripresa e conservare lo stesso profilo fino all'Assenza. Alla ripresa, chiedere «Da dove ti aspetti di ripartire? C'è qualcosa che il gioco ha tenuto da prima? Da cosa lo capisci?» Registrare la prima traccia riconosciuta e il suo contesto. Durante i cambiamenti del Registro chiedere «Che cosa è cambiato? Che cosa te lo fa pensare?» e lasciare emergere i Silenzi e il finale senza anticiparli. Dopo il finale chiedere «Che cosa pensi sia successo? Cosa proveresti ora?» Osservare menu, disponibilità della nuova partita e Archivio, poi verificare lo stato a un nuovo avvio dello stesso profilo.

Per ciascuna sessione segnare inizio e fine, minuti di lettura del fascicolo, pause, aiuti, blocchi e ultimo percorso raggiunto. `user://session_log.jsonl` è locale e raccoglie una riga per percorso chiuso. L'attivo in gioco misura il tempo nel percorso con la finestra attiva ed esclude menu e fascicolo. Una pausa con finestra in focus può sovrapporsi a quel conteggio, quindi annotarla con inizio/fine e riportare l'eventuale correzione a parte. Registrare il tempo di un percorso interrotto negli appunti e indicare fino a dove arriva il log. Su Windows il file è nella cartella dati utente di Godot. Con il launcher si trova nello slot sotto `Godot/app_userdata/Gallicus/`.

Per ricalcolare il rapporto dalla radice del progetto, questo esempio usa lo slot 4 (`campagna-1`). Sostituire il nome con quello della campagna osservata.

```powershell
python tools/session_timing_report.py "artifacts/playtest/campagna-1/Godot/app_userdata/Gallicus/session_log.jsonl"
```

Il report indica tempo attivo, percorsi e tempi per Era, percorsi con scene e di solo rito, conto e chiusure. Nei risultati riportare a parte tempo totale delle sessioni, attivo registrato, lettura del fascicolo e pause. Confrontare il primo segnale di stanchezza con il tratto più lungo di solo rito e con i minuti dopo il congedo. Alla fine di ogni sessione chiedere quando la persona avrebbe continuato spontaneamente, quale scelta ha trovato gratificante, quando ha iniziato a ripetersi e che cosa ha pesato tra lettura, ripetizione, movimento e audio. Riportare l'apparecchio di ascolto e raccogliere riscontri sia su casse sia su cuffie nel pass di ascolto.

L'obiettivo di prodotto è circa 10 ore di gioco significativo, da valutare sulle prime campagne umane. Riportare i tempi individuali e la mediana delle campagne concluse con la numerosità del campione. Conservare separatamente dati e motivi delle campagne interrotte. Usare [l'esperienza attesa](player_experience.md) e [l'analisi di ritmo](campaign_pacing.md) per collegare i riscontri a ipotesi verificabili.

## Classificare e decidere

- `Critical` per crash, blocco, save corrotto o campagna non completabile.
- `Important` per rischio, oggetto, stato o route non comprensibile.
- `Optional` per polish, preferenze estetiche o desiderio di varietà.

Registrare nel [registro](playtest_feedback_log.md) osservazione, severità, owner e decisione `Accept`, `Defer`, `Reject` o `Needs Repro`. Legare ogni correzione al retest pertinente. Usare [le decisioni di prodotto](product_decisions.md) per valutare eventuali interventi su ritmo, economia o presentazione in base ai risultati.
