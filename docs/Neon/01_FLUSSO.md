# Un banco davanti all'arena

[Mandato](README.md) · [Sceneggiatura](02_SCENEGGIATURA.md) · [Revisione](03_REVISIONE.md)

## Quattro immagini di partenza

Le immagini 01–04 allegate alla consegna sono una riproduzione dai sorgenti della base con profilo isolato italiano a 1280×720. Il dialogo è stato saltato dallo strumento dopo la prima battuta. Queste immagini documentano stati possibili. Non ricostruiscono i clic della persona.

| Stato della base | Cosa interrompe la lettura | Cambio di regia |
| --- | --- | --- |
| 01 · Titolo | Logo metallico enorme, slogan e tre pulsanti chiari competono con l'ingresso. «IMPOSTAZIONI» va a capo dentro la parola | Ridurre il titolo a insegna sotto l'arco. Un solo invito vicino al banco. Utilità tipografiche allineate sul margine inferiore, con spazio per le altre lingue |
| 02 · Dialogo | Ritratto a tutta altezza, pannello nero, sei interventi, comando Ascolta e salto prima di vedere la prima decisione | Nerio rimane al bordo del banco. Prima frase contestuale accanto alle pagine già leggibili. La conversazione estesa resta accessibile su richiesta |
| 03 · Registro chiuso | Il bando è scritto due volte. Tre offerte da 3, 3 e 5 Denari occupano metà schermo con conto a zero. La copertina richiede un altro gesto | All'ingresso il volume si apre nel passaggio dalla soglia. Il bando diventa una riga. Banco consultabile prima della firma, con saldo e indisponibilità comprensibili |
| 04 · Offerte | Fondo, HUD, cornici e stoffe hanno quasi la stessa intensità. Le due promesse sembrano uguali | Allineare premio, rischio e conseguenza. Quando coincidono, far emergere visivamente il primo elemento diverso. Nel campione è il Segno |

## Percorso principale

```text
Soglia ── entra ──► libro aperto ── indica ──► promessa selezionata
   │                    ▲                            │
   │                    └──── cambia pagina ─────────┤
   └─ continua ──► fase salvata                      └─ firma
                                                       ↓
           fascicolo ◄── incassa o Marchio ◄── posta ◄── rito ◄── gradinata
                │                                │          ↳ altro colpo consentito
                └─ nuovo percorso / menu         └─ rilancia → nuova arena
```

Il diagramma mostra il caso ordinario. Presentare ciascuna azione solo se la fase la consente. Restano valide le chiusure anticipate, la scommessa successiva dal fascicolo e le uscite terminali. Una scena di campagna interviene solo quando ne esistono i presupposti.

## Primo ingresso, da realizzare per primo

**Soglia.** Tenere il portico e la luce della successiva inquadratura. Il titolo lascia vedere il banco e la costa del libro. La copertina è il punto su cui agisce «Entra nell'arena». Il primo input è sufficiente ad avviare il passaggio, conservando il gesto di apertura e il blocco durante il movimento. Se esiste una partita proporre Continua con contesto affidabile. Non cancellare i progressi per un clic. Se il profilo è terminale rispettare le sole uscite previste.

**Banco.** Usare il tempo di apertura già necessario a ricevere l'offerta per presentare Nerio. Rendere il passaggio interrompibile visivamente e immediato con Movimento ridotto. L'offerta diventa utilizzabile soltanto a dati validi e movimento concluso. Niente conto alla rovescia. Aggiungere un modo chiaro di consultare il Banco prima della firma, richiuderlo e tornare alla stessa offerta. Se il contratto tecnico richiede il volume chiuso per gli acquisti, la linguetta Banco lo richiude e la riapertura riusa l'offerta autorevole. Verificare che un acquisto aggiorni la previsione e non rigeneri le pagine.

**Domanda al centro.** Il seguente esempio usa i valori della cattura 04. Renderli dai dati effettivi. La seconda metà della frase in ogni colonna deve poter cambiare altezza con la lingua.

```text
Arena 1/7                  Bando · Incassa 10 Gloria entro l'arena 4
                                                        Banco · 0 Denari

                         Quale promessa firmi?
       VIA DELLA PRUDENZA                   GIURAMENTO A CATENA
       Regge spesso                         Regge spesso
       Se regge   +2 Gloria in posta        Se regge   +2 Gloria in posta
       Se cede    perdi metà posta          Se cede    perdi metà posta

       OSSA INCRINATE                       MARCHIO DEL DEBITO
       Le prossime scommesse                Le prossime scommesse
       diventano più rischiose.             pesano di più.

                 Scegli una pagina per esaminare la firma.
```

I testi del Segno devono coincidere con il suo effetto reale. Se non c'è differenza meccanica non insinuarne una. Evitare righe senza informazione come «Oggi niente sposta il sigillo» nella prima lettura. Lasciare consultabili regole, valori e modificatori prima di accettare.

**Firma.** Lo sguardo parte dal titolo, poi confronta le due colonne e trova la conseguenza. Il focus indica dove si trova il cursore. La selezione aggiunge un segnalibro e il nome della promessa alla sola firma attiva. Primo clic o Invio seleziona. Un secondo atto deliberato sulla firma conferma. Frecce e Tab permettono di rivedere la scelta. Il movimento del mouse non impegna il soggetto. Nessuna firma al rilascio del comando di entrata, al doppio clic sulla pagina o alla chiusura del dialogo. Attendere la conferma di RunManager prima di mostrare inchiostro definitivo e patto. Se la proposta è vuota o non valida, fermare la firma e mostrare la via di recupero realmente disponibile.

## Dal patto al nuovo giro

| Momento | Oggetto e azione | Risposta e informazione che resta |
| --- | --- | --- |
| Patto | La pagina firmata diventa la tavoletta. Al primo giro resta il riconoscimento previsto | Impronta, nome, premio e costo. Nei giri successivi rispettare l'avanzamento già previsto |
| Gradinata | La folla chiede un gesto. Una riga di dialogo richiama la situazione, le alternative mostrano i relativi costi | Il cambiamento di Favore o Pressione compare sull'oggetto interessato. Nessun popup che chieda di confermare la reazione |
| Rito | Sigillo al centro, stato della cera, posta, costo e beneficio del prossimo colpo in prossimità della mano | Dopo il responso distinguere altro colpo sullo stesso sigillo, alzare la mano ed eventuale uso di un Segno. Non suggerire una prova di tempismo |
| Posta | Quietanza con netto e Denari. Seconda incisione con ciò che rimane esposto e aumento della Pressione | Con 24 in posta e trattenuta 5 leggere 19, scarto di 11 da quota 30 e +6 Denari nel caso di prova. Dopo Continua e all'accredito i numeri devono coincidere |
| Blocco | Spiegare perché la quietanza non è disponibile. Il Marchio indica perdita e chiusura quando ammesso | Nessun comando di Condanna sull'incasso aperto. Non mostrare rilancio se non consentito. Esporre l'esito finale previsto per la settima arena |
| Fascicolo | Ricevuta breve subito leggibile, dettaglio e gesta consultabili. Mostrare una sola volta la destinazione dei valori | Distinguere prossimo patto, nuovo percorso e ritorno al menu. Non preselezionare un impegno. Osservare se nasce il desiderio di ripartire |

## Continuità del mondo

- **HUD.** Arena, posta e obiettivo rimangono orientamenti. Pressione, Catena, Favore, Segni e conto guadagnano evidenza quando incidono sulla decisione. Conservare accesso ai dettagli e rendere visibili i modificatori rilevanti senza passaggio del mouse. Un salvataggio fallito ha priorità sui decori.
- **Banco e Archivio.** Usare lo stesso tavolo, con un foglio diverso. Prima dell'acquisto esplicitare saldo, prezzo, durata e incompatibilità. Dopo, aggiornare conto e condizioni. Nell'Archivio separare fatti, racconto di Lauro e tracce del posto. Indicare ritorno e conservare il focus.
- **Conversazioni e fogli.** Una voce breve può affiancare la decisione. Un atto che spende, rinvia o sceglie la custodia richiede il focus esclusivo e il consenso già previsto. Rientrare nel punto corretto, senza attraversare due input o spostare la selezione.
- **Ere e Silenzi.** Ridurre progressivamente elementi del banco e suoni ambientali sulle transizioni già esistenti. Non rivelare le soglie. Dopo la chiusura del conto eliminare le promesse di spesa e premio economico. Dopo il congedo conservare il rito residuo. L'Assenza resta terminale anche dopo riavvio.
- **Utilità.** Impostazioni, accessibilità, crediti, conferme e avvisi usano gli stessi caratteri e materiali. Conservare comandi convenzionali, ritorno da tastiera, mute, persistenza, recupero e spazio per i testi lunghi. Non offrire una partenza da un checkpoint invalido.

## Luce, materia e suono

Proposta da provare nel motore. Un'unica resa illustrata da portico a fascicolo. Conservare la grana e la lavorazione dei personaggi. Ridurre la quantizzazione aggressiva su fondale e metallo, limitare le alte luci e controllare il dithering sui mezzi toni. Provare la stessa inquadratura con e senza il trattamento di `pixel_scene.gd`. Individuare dove si perde leggibilità prima di cambiare gli asset.

| Funzione | Campione iniziale | Uso |
| --- | --- | --- |
| Ombra del portico | `#292722` | Quinte e fascia di servizio |
| Legno | `#594738` | Piano e supporti, senza cornici dorate ripetute |
| Carta | `#E7D7B5` | Pagine dove si confrontano i valori |
| Inchiostro | `#271F1A` | Testo su carta, cifre allineate |
| Ceralacca | `#923C32` | Solo il gesto impegnativo o un pericolo concreto |
| Ottone opaco | `#B29461` | Accento della materia. Il focus ha anche profilo e forma visibili |

Titolo e nomi possono avere carattere inciso. Valori, comandi e descrizioni richiedono lettere nitide e stabili. Verificare a 720p e 1080p che il testo non attraversi bordi e che il cambio lingua non spezzi una parola. Il dettaglio più luminoso della scena deve servire la decisione.

Mantenere una base di aria e gradinata dalla soglia alla firma. Carta per la selezione, cera per la conferma, un solo impatto leggibile per il responso. Evitare ripartenze musicali a ogni pannello e segnali di premio prima dell'esito. Lasciare respiro fra le frasi. Con audio spento e movimento ridotto conservare la stessa comprensione e i medesimi comandi.
