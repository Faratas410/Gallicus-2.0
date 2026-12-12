# Gallicus Playtest Guide

## Prove isolate su Windows · 12 dicembre 2026

Aprire `PLAYTEST_GALLICUS.cmd` in un checkout importato con Godot 4.7.2
e Python 3. Scegliere 1–3 per le tre prove brevi e 4–6 per le campagne.
Ogni numero riutilizza la stessa cartella in `artifacts/playtest/`.
Usare un numero nuovo per una prima partita. Non avviare due copie sullo
stesso numero. La chiusura del gioco aggiorna `sessioni.txt` e, dopo almeno
un percorso concluso, `tempi.txt`. Annotare in `osservazioni.md` il commit,
le modifiche locali e i minuti di lettura del fascicolo separati dalle pause.

Prima del clic chiedere quanta Gloria e quanti Denari verranno registrati,
se il bando sarà chiuso e cosa accadrà alla posta col rilancio. Alla
ripresa chiedere quale scelta è stata ricordata. Confrontare il primo
momento di stanchezza con il tratto più lungo di solo rito e il tempo
successivo al congedo. Alternare mouse, tastiera e Movimento ridotto.
Registrare il contributo di musica e segnali con casse e cuffie. Riferire
separatamente durata attiva, lettura e tempo totale. Non suggerire ai
partecipanti la durata attesa.

## Tipi di sessione

### Run usability

Durata: 20-30 minuti.

Verifica comprensione del ritual loop, oggetti, feedback e route.

### Campaign

Obiettivo di prodotto: circa 10 ore di contenuto significativo, ancora da
verificare; non assumere che il candidato attuale raggiunga questa durata.
Consentire piu' sessioni, pause e resume; registrare tempo attivo e pause
separatamente, oltre a blocchi, aiuti, abbandoni e ripetizione percepita.

Verifica convergenza, Ere, Silenzi, contenuto e finale terminale.

Misura del tempo attivo (31 ottobre 2026): il gioco scrive in locale
`user://session_log.jsonl`, una riga per percorso chiuso con il tempo
trascorso dentro il percorso a finestra attiva (esclusi menu e fascicolo),
Era, chiusura, scene ascoltate e conto. Il file non viene inviato. Su Windows
si trova nella cartella dati utente di Godot del progetto (`%APPDATA%`).
Partire da un profilo pulito, poi riassumere la sessione con:

```powershell
python tools/session_timing_report.py <percorso di session_log.jsonl>
```

Il resoconto separa le campagne, riporta ore attive, minuti per Era, percorsi
con scene e di solo rito, Denari e chiusure. Pause fuori dal gioco, aiuti,
blocchi e abbandoni non sono nel file: annotarli a parte come sopra.

### Release

Usa export Windows su installazione pulita e copre checklist completa.

Per il candidato Steam installare anche dal client, fuori dal repository,
secondo `docs/steam_release.md`. Verificare avvio, aggiornamento e ripresa
dei save sulla build effettivamente distribuita.

## Setup

Annotare:

- build/commit;
- manifest/hash dell'export, modifiche locali incluse e, su Steam, BuildID e branch;
- tipo sessione;
- piattaforma e risoluzione;
- lingua;
- input;
- reduced motion;
- audio;
- profilo pulito o save esistente;
- ora inizio/fine.

## Regola moderatore

Le tre sessioni brevi CP-03 e le tre campagne complete di Release Lock
sono prove distinte. Smoke accelerati e osservazioni dell'agente non contano
come sessioni umane; la durata va misurata sulle prime campagne delle persone.

Non spiegare il gioco durante il primo tentativo. Se la persona si blocca:

1. annotare punto e durata;
2. chiedere cosa si aspettava;
3. offrire il minimo aiuto;
4. marcare l'intervento nel log.

## Percorso run

1. Avviare il gioco.
2. Individuare la soglia e iniziare.
3. Aprire il Registro.
4. Leggere e firmare una promessa.
5. Attraversare patto, gesto e rito.
6. Arrivare a quietanza/marchio/incisione.
7. Completare il fascicolo.
8. Ripetere per coprire le tre route.
9. Verificare continue, settings, Archivio e menu.

## Percorso campagna

1. Iniziare da profilo pulito.
2. Giocare senza conoscere le condizioni delle Ere.
3. Annotare quando cambia la percezione del Registro.
4. Interrompere e riprendere almeno una volta.
5. Raggiungere Silenzi e finale.
6. Verificare lo stato dopo l'Assenza.

## Domande

- Quando hai capito chi eri nell'arena?
- Quale oggetto stavi usando in ogni scelta?
- Hai distinto gesto, rischio e conseguenza?
- Quando hai percepito che il Registro ricordava?
- Hai notato cambiamenti senza vedere un'etichetta di Era?
- Quale momento sembrava ancora un normale bottone?
- Audio e motion chiarivano causa ed effetto?
- Hai mai creduto che il gioco fosse bloccato?
- Il finale sembrava intenzionale o un problema tecnico?

## Severita'

- `Critical`: crash, blocco, save corrotto, campagna non completabile.
- `Important`: rischio, oggetto, stato o route non comprensibile.
- `Optional`: polish, preferenza estetica, desiderio di varieta'.

## Decisioni

Ogni feedback riceve:

- `Accept`;
- `Defer`;
- `Reject`;
- `Needs Repro`.

Trascrivere tutto in `docs/playtest_feedback_log.md`.
