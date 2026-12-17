# Gallicus · Mandato di redesign per Neon

**Terza passata · CP-03 aperto.** Riparti dalla [revisione della seconda passata](06_REVISIONE_PASSATA_2.md) e dal codice su `main`. Correggi prima la firma e la ripresa, poi rifinisci il primo giro. Conserva il [confronto delle 25 sequenze](05_CONFRONTO_25_SEQUENZE.md) e usa la [prima revisione](04_REVISIONE_NEO.md) per controllare le regressioni. La base indicata sotto identifica la prova originale.

17 dicembre 2026 · CP-03 · Base `86338750a911e64dcc452f5df230a3db006bd60a` · Windows x64, Godot 4.7.2.

**Neon implementa il nuovo flusso e la revisione della sceneggiatura. Codex revisiona il risultato. Il giocatore giudica il nuovo ingresso.** Questo pacchetto contiene specifiche e riferimenti per il lavoro. Il gioco alla base indicata è ancora quello provato.

## Il problema da risolvere

Per confrontare il nuovo ingresso con la base, aprire in ordine [menu](prima/01-menu.png), [dialogo](prima/02-dialogo.png), [registro](prima/03-registro.png) e [offerte](prima/04-offerte.png). Le immagini provengono da una riproduzione separata in italiano a 1280×720.

Nel profilo 1 il giocatore ha percepito tre direzioni diverse. Ha descritto l'intro come una «premium landing page», i dialoghi come una rottura del gioco e la scelta come «fried iper saturato». La conseguenza più importante è «non si capisce nulla di quello che bisogna fare».

L'eseguibile è rimasto aperto dalle 12:36:01,50 alle 12:36:44,98. Sono 43,48 secondi di processo. Il checkpoint conservato è `BET_OFFER`, arena 1, senza patto attivo né arene superate. La finestra dei due minuti non è stata raggiunta. Il checkpoint non dice se il libro fosse aperto, quale comando abbia tentato la persona o perché abbia chiuso. L'esperienza del rilancio e la durata della campagna restano da valutare. Vedere il [registro](../playtest_feedback_log.md).

Il [checkpoint Linux](https://github.com/Faratas410/Gallicus-2.0/actions/runs/50041620603) è verde su questa base. Il problema umano resta aperto con gravità Important.

## Obiettivo del primo giro

Dopo l'ingresso, la persona vede due promesse sullo stesso libro. Distingue cosa guadagna e cosa rischia di portarsi dietro. Sceglie e firma. Sente la risposta della gradinata e decide fin dove spingersi. Alla fine sa cosa ha incassato e quale traccia rimane. Il criterio più utile è la capacità di spiegare una scelta concreta con parole proprie.

La direzione proposta è **un unico luogo che cambia con il gesto**. L'arco della soglia, il legno del banco e la luce sul foglio restano riconoscibili. L'arena vive oltre il banco. Un personaggio può entrare nell'inquadratura senza sequestrare l'interazione. Il mondo perde elementi quando il Registro si spegne.

## Ordine di consegna

| Passo | Cosa costruire | Evidenza da consegnare a Codex |
| --- | --- | --- |
| 1 · Ingresso | Titolo, Continua, arrivo al banco, prime parole, offerte, selezione, firma e risposta del patto | Sequenza continua, da profilo nuovo, a 720p. Ripetere con tastiera e con una partita salvata prima della firma |
| 2 · Rito | Gradinata, colpi, resa del rischio, quietanza, Marchio, rilancio e fascicolo | Due giri consecutivi, uno con incasso e uno con rilancio. Aggiungere il caso bloccato e il ritorno al menu |
| 3 · Campagna | Banco, Archivio, richiami, posto, Ere, chiusure, Silenzi e Assenza. Applicare la revisione delle 25 sequenze | Confronto tra due scelte del posto, ripresa a metà, ultimo bando riuscito e mancato, riavvio terminale |
| 4 · Coerenza | Opzioni, crediti, errori, tre lingue, input, movimento ridotto, suono e passaggio all'EXE | Confronti alle due risoluzioni, prove tecniche e build pulita con hash, profili e limiti dichiarati |

Il primo passo è la prima unità da rendere giocabile. I passi successivi completano lo stesso mandato. Conservare una revisione identificabile di ogni passaggio per poter correggere la direzione senza rifare tutte le schermate.

## Leggere in ordine

1. [Flusso e regia](01_FLUSSO.md) per schermate, gerarchia e interazioni.
2. [Sceneggiatura](02_SCENEGGIATURA.md) per battute, varianti e continuità.
3. [Applicazione e revisione](03_REVISIONE.md) per dipendenze, prove e consegna.

## Confini

Riprogettare presentazione, sequenza percepita, testo e tempi di lettura dell'intera esperienza. Riaprire le precedenti reference dove confliggono con la leggibilità osservata. Conservare il patto fra giocatore e sistema descritto da [meccaniche](../canon/MECHANICS_UNIFIED.md), [flusso](../canon/RUN_ARCHITECTURE_CANON.md) e [lore](../canon/LORE_UNIFIED.md). La [grammatica degli oggetti](../object_grammar.md) dà priorità alla comprensione.

Nessun cambiamento implicito a probabilità, prezzi, premi, durata delle Ere, accesso alle scene, salvataggi o identità dei personaggi. Se una soluzione richiede una nuova regola, descrivere il caso e separare quella decisione dalla modifica di presentazione. Lasciare disponibile il candidato iniziale e usare profili distinti. Rispettare [AGENTS.md](../../AGENTS.md) e le autorizzazioni Git del progetto.
