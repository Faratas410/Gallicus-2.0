# Gallicus - Direzione del prodotto

Gallicus è una campagna rituale finita. Rischiare davanti alla gradinata deve
dare piacere e lasciare tracce che altri possono leggere. Questa promessa di
prodotto guida layout, copy, UI e contenuto. Le regole appartengono ai
documenti in `docs/canon/`. La verifica con persone è descritta in
[Esperienza del giocatore](player_experience.md).

Audit dei gap rispetto a questa direzione:
`docs/support/rework_audit_2026-10-06.md`.

## Anima

> **L'arena dimentica. Il Registro no.**

Gallicus è un gioco d'azzardo rituale sulla propria definizione.

Nell'arena si scommette. Il soggetto firma una promessa, si espone alla
gradinata e mette alla prova il sigillo. Può guadagnare Gloria, perdere parte
della posta o portare sul corpo il costo del patto. Il **Registro**, un apparato
antico servito da Gufi amministratori, raccoglie gli atti e cerca di stabilire
chi ha davanti.

Ogni percorso chiede **quanto rischi per la Gloria?** Da un percorso all'altro
emerge un'altra domanda. **Chi diventi a forza di ripeterlo?**

Prima di te c'è stato **Felix Gallicus**. Ha fatto tutto correttamente e il
Registro non è riuscito a chiuderlo. Sulla gradinata Dima tiene con una zampa
un posto vuoto. Il legame fra quel posto e il precedente resta un'allusione.
Il giocatore incontra Felix ai margini della propria storia.

Nell'ultima Era Vessa chiude il conto, Orvo annuncia l'ultimo bando e Nerio
fa un'ultima copia. Dima lascia il posto e Rugo smette di chiamare. Il rito
continua spogliato fino al quarto Silenzio. Nell'Assenza cessa la
classificazione e l'arena resta vuota. La fine deve far avvertire la perdita
di quell'apparato e lasciare al giocatore il senso di ciò che altri ricordano.

## Tre strati, tre voci

| Strato | Cosa contiene | Chi parla | Come parla |
| --- | --- | --- | --- |
| Gradinata | sabbia, folla, gloria, segni sul corpo, il posto vuoto, le gesta | Rugo, Dima, Lauro, la folla | frasi brevi e concrete, memoria dei passi; Lauro in versi |
| Amministrazione | quote, copie, bandi, archivio | Nerio, Vessa, Orvo | precisione da ufficio, mai giudizio |
| Registro | firma, classificazione, Silenzio | il terminale | righe di stato maiuscole e rare |

Il giocatore e Felix restano senza battute. Il Registro emette righe di
stato amministrative. Le voci degli abitanti danno calore e mistero. La
precisione del Registro dà peso agli atti che conserva.

## Fantasia del giocatore

**Il piacere di rischiare.** La cera tiene, la posta cresce e la quietanza
dà una via concreta per fermarsi. Il piacere atteso sta nel decidere se quella
somma merita un altro colpo o un'altra arena. Il bando rende concreta la
tentazione. Chiede una quota entro una scadenza, offre Denari e apre gradini
con racconti e pagine di patti. I racconti del posto possono arrivare più
tardi anche a chi gioca con prudenza.

**Il peso di essere ricordati.** Lo stesso gesto può lasciare un Segno sul
corpo, una variazione nel conto di Vessa, una strofa di Lauro e una traccia
che il Registro classifica. Lauro canta tre versi a partire da fatti del
percorso e ricorda la gesta più alta. Dima riconosce i passi e custodisce il
posto. Ogni memoria ha un oggetto, una voce o una conseguenza propria.

**Il significato della fine.** Nell'ultima Era il soggetto decide dove va il
conto e quale memoria affidare alla copia. Le altre memorie possono restare
a chi le ha vissute. L'atto conclusivo del Registro è smettere di rispondere.
Il giocatore deve poter riconoscere quella cessazione e raccontare cosa
significa per lui.

Le condizioni della scelta sono visibili. Firma comportamentale, soglie,
convergenza e nomi delle Ere restano interni. I cambiamenti si percepiscono
attraverso materia, suono, tono e voci.

## Loop

```text
bando di Orvo e banco di Vessa -> apri il Registro -> firma una promessa -> scambi con la gradinata
-> colpisci il sigillo (ancora, o alza la mano) -> incassa la posta / rilancia
```

L'arena alterna scelta, rischio e responso. Il percorso riunisce al massimo
sette arene e chiude con il fascicolo. La campagna alterna questi percorsi
con mutamenti del Registro, racconti e scelte sulle tracce. Il [game design](game_design.md)
descrive le leve e il ritmo delle decisioni.

Ogni schermata concentra l'attenzione su un gesto o una rivelazione. Una
breve attesa dà peso alla firma o lascia leggere una conseguenza. Quando la
conseguenza è già chiara, una conferma ripetuta interrompe il ritmo. La
tavoletta del patto, automatica dopo il primo percorso, è il caso di
riferimento. L'indicazione storica di circa 10–15 secondi per arena dopo
il primo percorso era un'ipotesi. L'obiettivo di circa 10 ore di contenuto
significativo richiede misure con persone. [Ritmo di campagna](campaign_pacing.md).

## Regole di stile UI

Valgono per ogni superficie gameplay e utility.

1. **Una superficie, un oggetto.** Titolo, stato, gesto e conseguenza vivono
   sullo stesso oggetto (tavola, tavoletta, sigillo, fascicolo). Niente card
   dentro card.
2. **Tre livelli di testo.** Titolo (maiuscolo, breve), corpo (frase naturale),
   nota (dettaglio o numero). Mai piu' di tre livelli nella stessa superficie.
3. **Numeri con unita'.** `+6 Gloria`, `Pressione +2`, mai valori nudi o
   separati da barre verticali.
4. **Colore con significato.** Nel Manifesto, nero per il Registro, avorio
   per condizioni e risultati, cera rossa per esposizione e impegno, inclusi
   posta e rilancio. Bronzo circoscritto agli oggetti che lo richiedono;
   verde ossidato per l'anomalia. Focus, blocco e conferma hanno anche segni
   grafici: lo stato non dipende mai dal solo colore.
5. **Maiuscole solo per titoli e comandi.** Frasi narrative e valori in forma
   naturale.
6. **Accenti nativi.** `È`, `più`, `così`: mai apostrofi al posto degli accenti
   nel testo player-facing.
7. **Comando = verbo del gesto.** `FIRMA`, `COLPISCI`, `ALZA LA MANO`,
   `MOSTRA UN SEGNO`, `LASCIA CEDERE`,
   `PRENDI LA QUIETANZA`, `RICEVI IL MARCHIO`, `RILANCIA`. Non `CONTINUA` o `CONFERMA` quando esiste
   un gesto specifico.
8. **Un posto per ogni informazione persistente.** Il rail in basso porta il
   bilancio, sempre nello stesso ordine e in ogni fase del percorso: posta,
   Pressione, Favore, Segni, conto in Denari e arena (su sette); sotto, lo
   stato della folla e la catena. Ogni valore spiega al passaggio del mouse
   cosa fa. Bando, Gradinata e Segni condividono la colonna destra con il
   dettaglio dietro i numeri, anche durante la scelta del patto e il banco
   (decisione di Marco, 21 ottobre 2026). Nella decisione
   sulla posta il numero domina la fascia rossa sinistra; la quietanza
   ripete l'importo da incassare. Le altre fasi conservano composizioni
   proprie secondo UI_CANON e layout_rules, senza replicare la fascia.

## Lessico unico

| Parola | Significa solo | Non usare per |
| --- | --- | --- |
| Patto / promessa | cio' che firmi nel Registro | esiti o premi |
| Posta | gloria in gioco nell'arena corrente | gloria gia' incassata |
| Gloria | valore guadagnato dal percorso | punteggio astratto |
| Pressione | rischio corrente della gradinata | escalation, difficolta' |
| Favore | quanto la gradinata ti sostiene nel percorso | punteggio, reputazione |
| Denari / conto | cio' che Vessa ti deve o ti chiede, fra un percorso e l'altro | Gloria, punteggio |
| Banco | dove si spendono i Denari, a Registro chiuso | negozio, shop |
| Bando | la quota di Gloria del percorso, bandita da Orvo | missione, quest, obiettivo |
| Gradino / scala | il progresso dei bandi chiusi nella campagna | livello, rank |
| Catena | i sigilli che reggono di fila, moltiplicano la posta | combo, streak |
| Segno / cicatrice | costo persistente sul corpo | equipaggiamento, malus generico |
| Marchio | scelta di chiudere accettando la perdita della posta | condanna del Registro |
| Condanna | registrazione avversa del Registro | errore, morte, achievement |
| Percorso | una partita dal primo patto al fascicolo | run, partita |
| Fascicolo | il riepilogo scritto di un percorso | game over |
| Gesta / strofa | cio' che Lauro canta di un percorso | punteggio, record, achievement |

Parole escluse dal testo player-facing: morte, uccidere, nemico, combattimento,
run, escalation, opzione, conferma.

## Cosa resta fermo

- `RunManager` resta l'unica autorita' del flow, `GameEvents` il bus, la UI
  reagisce ai payload.
- Nessuna modalità endless o New Game+. Conto, bando, catena e gesta restano
  parte del rituale. I casi possono estendere la campagna se conservano
  scelta, costo leggibile e le voci del mondo. La catena vale solo dentro
  un percorso e si spezza a ogni cedimento. Un Segno mostrato la fa
  ripartire dal sigillo salvato.
- Il Registro non diventa personaggio; Felix non appare.
- Firma, Ere e soglie del Silenzio non diventano contatori visibili.
- Il timing del sigillo non influenza l'esito: conta solo quante volte si
  sceglie di colpire.

## Come si usa

Ogni patch player-facing indica quale regola di questo documento applica o
corregge. Se una patch richiede di cambiare l'anima, il lessico o le regole di
stile, aggiorna prima questo documento e il canon pertinente, poi il codice.
