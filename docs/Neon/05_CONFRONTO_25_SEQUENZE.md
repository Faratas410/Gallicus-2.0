# Confronto editoriale completo · Tutte le 25 sequenze

[Mandato](README.md) · [Flusso](01_FLUSSO.md) · [Sceneggiatura](02_SCENEGGIATURA.md) · [Revisione Passata 1](04_REVISIONE_NEO.md)

Questo documento registra l'audit completo di tutte le 25 sequenze di `scripts/content/campaign_dialogues.gd`, con motivazione esplicita sia per le sequenze riscritte/asciugate sia per quelle confermate. Ogni chiave è sincronizzata in `assets/i18n/it.csv`, `en.csv` ed `es.csv`.

## Tabella editoriale delle 25 sequenze

| # | ID | Stato | Funzione narrativa e informazione nuova | Rapporto col gesto e decisione editoriale |
| --- | --- | --- | --- | --- |
| 1 | `entry` | **Riscritta** | Introduce l'attrito fra la voce di Rugo e la copia di Nerio senza citare oggetti non ancora visti. | Al banco Nerio dice *«Due promesse. Ho posto per una firma.»* in striscia non bloccante. Aprendo `ASCOLTA` si parte direttamente da Rugo (nessuna ripetizione della frase di Nerio) e il riferimento fisico è esplicito: *«La gola mi bruciava per tre giorni.»* (EN: *«My throat burned for three days.»*, ES: *«La garganta me ardió durante tres días.»*). |
| 2 | `first_strophe` | **Confermata** | Presenta Lauro, la sua variazione poetica e la cresta di Rugo; pronuncia il motto una sola volta. | Arriva al gradino 1 del bando dopo almeno un percorso reale: il motto (*«L'arena dimentica. Il Registro no.»*) ha finalmente peso perché il giocatore ha già firmato e incassato. |
| 3 | `ledger` | **Rivista** | Introduce il saldo di Vessa, il debito e la distinzione fra Denari e voce. | Tagliata la spiegazione ridondante di Dima a favore della domanda diretta *«E la voce, quanto valeva?»* (EN: *«And a voice, how much was it worth?»*, ES: *«¿Y la voz, cuánto valía?»*). |
| 4 | `sand` | **Rivista** | Mostra il passaggio della prima fila da sabbia sotto i passi a sabbia in pugno e monete. | Resa visiva immediata (*«Guarda la prima fila: raccoglie sabbia a piene mani.»*), tagliata la chiosa finale ridondante di Rugo per ritmo più secco (5 battute). |
| 5 | `call` | **Rivista** | Riprende la gola e la cresta di Rugo davanti al richiamo di Orvo e alla tacca senza atto. | Chiarito il riferimento fisico (*«Questa tacca nella cresta viene da allora.»*) e asciugato il ritmo della prima e quinta battuta senza ripetere `entry`. |
| 6 | `seat_kept` | **Confermata** | Apre l'arco del posto vuoto: zampa di Dima, abitudine di chi chiudeva i bandi, calore della pietra. | Ritmo già essenziale (6 battute), prerequisito dell'Era 1 o gradino 4, non anticipa nessuna identità. |
| 7 | `seats` | **Confermata** | Vessa misura la fila con il righello; Dima ferma il righello al posto accanto; Nerio lascia bianco. | Prepara direttamente il foglio del caso del posto senza anticipare l'esito della scelta. |
| 8 | `seat_case_recall` | **Confermata** | Richiamo breve (3 battute) che precede il foglio decisionale del posto misurato. | Essenziale: righello che si avvicina, posto vuoto, copia che si ferma. Costo e alternative restano sul foglio (`seat_case.gd`). |
| 9 | `seat_reserved_followup` | **Confermata** | Mostra ricevuta pagata e foro sul margine dopo la riserva a 6 Denari. | Prepara il riconoscimento della piega nelle scene successive senza alcuna conclusione sull'identità. |
| 10 | `seat_witness_followup` | **Confermata** | Una voce dalla prima fila segnala che il foglio era più lungo; la gradinata copre il resto. | Distinta nettamente dalla ricevuta pagata; coerente con il costo in Pressione della testimonianza. |
| 11 | `footstep` | **Confermata** | Dima riconosce la pausa sul gradino; Nerio distingue le righe. | Lascia convivere lettura percettiva e lettura documentale senza forzare un verdetto. |
| 12 | `middle` | **Confermata** | Cambio di tavoletta, solco che ritorna e battuta chiave di Dima (*«Sì, lo vedo. Ma ti stavo parlando del posto.»*). | Snodo di metà campagna (Era 2) già asciutto e ben ancorato al contrasto fra supporto e persona. |
| 13 | `scraping` | **Rivista** | Una sola raschiatura, stato macchina `COPIA RESPINTA / Riga già iscritta`, nome che resta. | Tagliata la seconda spiegazione di Nerio sul fallimento della raschiatura (5 battute): lo stato del Registro basta a reggere lo stupore. |
| 14 | `seat_inquiry_recall` | **Confermata** | Nerio ha la copia col margine bianco, Dima porta la propria traccia, Rugo osserva. | Breve invito al confronto (3 battute) che apre il foglio `inquiry` senza suggerire la risposta. |
| 15 | `seat_receipt_after_inquiry` | **Riscritta** | Ritorno sul foro della ricevuta ripiegata da mano ignota dopo l'indagine. | Adottata la versione asciutta in 5 battute da `02_SCENEGGIATURA.md` (*«L'avevo lasciata aperta.»* / *«Guarda dove l'hanno piegata. Proprio sul foro.»*). |
| 16 | `seat_voice_after_inquiry` | **Riscritta** | La prima fila si stringe per fare posto a Dima senza rivelare nomi. | Adottata la versione asciutta in 5 battute da `02_SCENEGGIATURA.md` (*«Quando sono arrivata si sono stretti tutti.»* / *«Ti hanno fatto posto.»*). |
| 17 | `open_strophe` | **Rivista** | Lauro interrompe il verso dove manca la rima; il fascicolo aperto sostiene il dubbio. | Eliminate le spiegazioni ridondanti (*«Perché non finisce»*, *«Non viene perché manca la chiusura»*) lasciando il silenzio e la pausa a parlare. |
| 18 | `slope` | **Confermata** | Affiancamento delle pendenze, stato `CONFRONTO IN CORSO / Corrispondenza parziale`, fascicoli separati. | Coerente con il rifiuto del Registro di certificare l'identità dell'assente. |
| 19 | `seat_copy_recall` | **Confermata** | Il Registro scrive meno; scelta fra copia anche per Nerio o custodia solo a Dima prima del Silenzio. | 3 battute asciutte che introducono il foglio `copy` lasciando prezzo e sconto sul foglio. |
| 20 | `seat_copy_for_nerio` | **Confermata** | Nerio copia la lacuna; due tracce restano disponibili senza inventare il foglio mancante. | 4 battute precise, nessuna attribuzione indebita. |
| 21 | `seat_copy_for_dima` | **Confermata** | Dima tiene l'annotazione accanto al posto; il fascicolo di Nerio resta privo di copia. | 4 battute simmetriche alla variante pagata. |
| 22 | `final_ledger` | **Confermata** | Vessa chiude il libro dei conti; il banco si svuota; la cifra attende destinazione sul foglio. | 5 battute essenziali che precedono il foglio `L'ULTIMA CIFRA` (varianti attivo / zero / debito gestite su `seat_case.gd`). |
| 23 | `final_bando` | **Confermata** | Annuncio basso e finale di Orvo; Lauro annuncia l'ultima strofa anche senza bando. | 4 battute secche che marcano lo smontaggio dell'apparato. |
| 24 | `final_copy` | **Confermata** | Resta un solo foglio; Dima e Lauro interrompono l'elenco rivendicando memoria viva e canto. | 5 battute che aprono `L'ULTIMO FOGLIO` solo con le memorie realmente acquisite. |
| 25 | `departure` | **Confermata** | Nerio allinea l'ultima pila, Dima toglie la zampa (*«No. Tolgo la zampa.»*), Rugo resta senza chiamare. | Conservata l'originale rispetto alla variante alternativa per non alleggerire il distacco. Nessuna spiegazione dopo l'ultima battuta; il quarto Silenzio e l'Assenza restano distinti. |

## Riepilogo stringhe riviste in Passata 1 + Passata 2 (IT / EN / ES)

- **`entry` (companion al banco)**: IT *«Due promesse. Ho posto per una firma.»* · EN *«Two promises. I have room for one signature.»* · ES *«Dos promesas. Tengo sitio para una firma.»*
- **`entry` (beat 1, Rugo)**: IT *«E di me, quand'Orvo mi copriva la voce, che cosa ti arrivava?»* · EN *«And of me, when Orvo drowned out my voice, what reached your desk?»* · ES *«¿Y de mí, cuando Orvo tapaba mi voz, qué te llegaba?»*
- **`entry` (beat 2, Nerio)**: IT *«La firma.»* · EN *«The signature.»* · ES *«Solo la firma.»*
- **`entry` (beat 3, Rugo)**: IT *«La gola mi bruciava per tre giorni.»* · EN *«My throat burned for three days.»* · ES *«La garganta me ardió durante tres días.»*
- **`entry` (beat 4, Nerio)**: IT *«Per quello non c'era una riga.»* · EN *«There was no line for that.»* · ES *«Para eso no había ninguna línea.»*
- **`call` (beat 3, Rugo)**: IT *«Chiamavo sopra tutti. Questa tacca nella cresta viene da allora.»* · EN *«I called over everyone. This notch in my comb comes from back then.»* · ES *«Llamaba por encima de todos. Esta muesca en la cresta viene de entonces.»*
- **`seat_receipt_after_inquiry` (beat 3, Dima)**: IT *«Guarda dove l'hanno piegata. Proprio sul foro.»* · EN *«Look where they folded it. Right across the pinhole.»* · ES *«Mira dónde la doblaron. Justo sobre el agujero.»*
- **`seat_voice_after_inquiry` (beat 3–4, Dima / Rugo)**: IT *«Quando sono arrivata si sono stretti tutti.»* / *«Ti hanno fatto posto.»* · EN *«When I arrived, they all shifted closer together.»* / *«They made room for you.»* · ES *«Cuando llegué se apretaron todos.»* / *«Te hicieron sitio.»*
