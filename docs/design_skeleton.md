# Gallicus Design Skeleton

## Promessa

Gallicus e' un gioco rituale e narrativo in cui il giocatore e' il soggetto
portato davanti a un apparato che registra promesse, rischio e irreversibilita'.
Non controlla un avatar in combattimento: firma, espone gesti, accetta segni e
costringe il Registro a produrre una classificazione.

La prima campagna completa ha come obiettivo circa 10 ore di contenuto
significativo, da verificare con sessioni umane.

## Forma del prodotto

- Piattaforma di release: Windows x64.
- Distribuzione di riferimento: Steam, con pagina store e build verificate.
- Superficie automatica canonica: CI Linux.
- Lingue di release: italiano, inglese e spagnolo.
- Struttura: campagna finita attraverso Ere `0..4`.
- Fine canonica: Assenza del Registro.
- Dopo la fine non esiste New Game+ che riattivi il Registro.

## Unita' giocabile

Il ciclo rituale di una singola run e':

```text
soglia -> Registro -> firma -> patto -> gesto pubblico
-> rito di giudizio -> incasso/condanna/rilancio -> fascicolo
```

Il ciclo tecnico sottostante resta:

```text
menu -> new run -> bet -> pact ritual -> intermediate choice
-> resolve ritual -> push your luck -> END_RUN
```

## Arco della campagna

1. Il Registro integro osserva e classifica.
2. Le scelte ripetute formano una firma comportamentale nascosta.
3. La firma converge con isteresi e modifica il tono amministrativo.
4. I Silenzi fanno avanzare il Registro attraverso quattro Ere.
5. Materiali, offerte, linguaggio e suono mostrano il deterioramento senza
   esporre numeri o nomi di Era.
6. Il Silenzio terminale conduce all'Assenza del Registro e chiude il gioco.

## Stato reale e priorità

Il gioco comprende il ciclo del singolo percorso, salvataggio e ripresa, Archivio, Segni, temi dell'arena, scommesse, Banco e bandi. La campagna comprende la vicenda del posto vuoto, la firma nascosta, i Silenzi e l'Assenza persistente. Le prove automatiche documentano la possibilità di arrivare alla fine. La [roadmap](development_plan.md) distingue implementazione, verifiche sul candidato e accettazione umana.

**Core Playable Candidate** è lo stage attivo. CP-03 richiede una decisione sulla comprensione del rituale. Dopo il go, Campaign Spine verifica la campagna esistente, Content & Readability il significato delle scelte, Audiovisual Lock la resa sul lungo periodo e Release Lock la build candidata. Le [decisioni di prodotto](product_decisions.md) indicano quali ipotesi richiedono osservazioni prima di intervenire.

## Pilastri

La [prova dell'esperienza](player_experience.md) cerca tre effetti osservabili. La persona sa spiegare perché rischia, riconosce le tracce di una scelta e capisce quando la campagna è finita. I seguenti principi sostengono questi effetti.

- **Atto fisico:** il player manipola oggetti credibili, non menu astratti.
- **Conseguenza leggibile:** rischio e costo sono comprensibili prima del gesto.
- **Memoria:** ogni atto lascia una registrazione, un segno o un'assenza.
- **Convergenza nascosta:** il sistema osserva senza mostrare una build statistica.
- **Finalita':** la campagna tende a una conclusione, non a una farm infinita.
- **Autorita' unica:** flow, eventi e UI rispettano gli owner esistenti.

## Non obiettivi

- action combat o nemici real-time;
- controllo diretto di Felix;
- power scaling tradizionale;
- economy aggiuntive non canoniche;
- modalita' endless o stagionale;
- campagne marketing continuative non collegate a un deliverable di lancio.

Pagina store, capsule, screenshot, trailer rappresentativo e pubblicazione
Steam sono consegne del prodotto. Seguono `docs/steam_release.md` e possono
essere preparati senza anticipare l'apertura degli stage runtime.

## Definition of Done 1.0

Gallicus 1.0 e' finito quando:

- una nuova persona completa la campagna senza guida live;
- la durata della prima campagna e' prossima a 10 ore in sessioni umane, senza
  affidarsi a ripetizioni o attese artificialmente allungate;
- ogni azione critica ha feedback visivo, audio e testuale;
- Ere, Silenzi e Assenza rispettano il canon e persistono correttamente;
- nessun contenuto player-facing usa fallback o placeholder;
- IT/EN/ES sono complete e leggibili;
- save, continue, settings, route finali e stato terminale sono affidabili;
- export Windows, CI Linux e release checklist sono verdi;
- non restano fatal error, path mancanti o blocker noti.

La firma del prodotto precede il lancio. La consegna su Steam e' conclusa
quando store e build hanno superato le rispettive review, la pubblicazione
e' effettiva e la build pubblica e' stata installata e verificata dal client.
Il workflow di sviluppo con Astra e' in `docs/development_workflow.md`.
