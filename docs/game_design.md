# Gallicus · Game design

## Fantasia centrale

Il giocatore firma per esporsi, misura quanto tenere in posta e sceglie
quando fermarsi. Il Registro trae una lettura dagli atti compiuti. La
[direzione](direction.md) definisce la promessa. Le reazioni da osservare
sono descritte in [Esperienza del giocatore](player_experience.md).

## Loop di run

Un percorso comprende fino a sette arene. L'indicatore in alto mostra l'arena corrente. Scelta, costo e conseguenza cambiano in momenti distinti.

| Momento | Cosa decide la persona | Cosa legge prima di agire | Cosa resta dopo |
| --- | --- | --- | --- |
| Soglia e bando | Entrare nel percorso e valutare quanto spingersi per la quota di Orvo | Gloria richiesta e ultima arena utile | Il bando orienta le decisioni fino alla scadenza o all'incasso |
| Banco | Conservare i Denari o spenderli prima di aprire il Registro | Prezzo, effetto e copertura delle voci disponibili | Cambiano il conto e le condizioni del rischio. La polizza vale per l'arena corrente alle condizioni dichiarate |
| Registro e firma | Indicare una delle due offerte e poi vincolarsi con la firma | Famiglia del patto, condizioni del sigillo, guadagno dichiarato e costo se cede | La firma accettata rende il patto irrevocabile. La tavoletta lo attesta e passa da sola dopo il primo percorso concluso |
| Gradinata | Abbassare lo sguardo o sfidare la folla | Intento annunciato e prezzo esatto di entrambe le risposte | Cambiano Favore, Pressione, posta condizionata o Segni. Il Favore continua a pesare nelle arene successive |
| Sigillo | Dare il primo colpo. Quando regge e un altro colpo è disponibile, colpire ancora o alzare la mano | Premio aggiuntivo, rischio e costo. Con la cera incrinata e un Segno già presente si può scegliere di mostrarlo una volta per percorso | Il responso arriva a ogni colpo. Un altro colpo può aumentare la posta o far cedere il sigillo. Mostrare un Segno può salvare la posta al prezzo indicato |
| Quietanza, marchio o rilancio | Chiudere e incassare, accettare il marchio se l'incasso è bloccato, oppure esporsi a un'altra arena quando il rilancio è disponibile | Netto della quietanza, Denari e rapporto con il bando. Il blocco indica la causa e il rilancio mostra la Pressione aggiunta | L'incasso registra il netto, il marchio chiude perdendo la posta e il rilancio la lascia esposta. Alcuni esiti del patto chiudono direttamente il percorso |
| Fascicolo | Leggere che cosa resta e scegliere se iniziare un altro percorso | Esito, gesta e prossimo bando o racconto in palio quando applicabili | Il fascicolo restituisce il fatto accaduto. Il nuovo percorso riparte con la memoria di profilo prevista dalle regole |

**Colpire ancora e rilanciare sono due decisioni.** Colpire ancora mette alla
prova lo stesso sigillo. Alzare la mano chiude i colpi dell'arena. Rilanciare
arriva dopo il responso e apre l'arena successiva conservando la posta in
gioco. Il sigillo ammette al massimo tre colpi. L'istante di pressione del
comando è ininfluente per l'esito.

Regole della posta, delle famiglie dei patti e del colpo aggiuntivo nel
[canon delle meccaniche](canon/MECHANICS_UNIFIED.md), sezioni «Loop rivisto»
e «Arena attiva». Anteprima e liquidazione della quietanza nel
[canon del flusso](canon/RUN_ARCHITECTURE_CANON.md) e nel
[pass locale del 12 dicembre](support/pass_2026-12-12.md).

### Esempio di scelta alla Quietanza

Nel [caso di regressione](../scripts/ci/quietanza_ui_contract.gd) ci sono 24 Gloria in posta. La folla ne trattiene 5. Fermarsi registra 19 Gloria e accredita 6 Denari. Al bando da 30 mancano 11 Gloria. Chi rilancia può ancora inseguire la quota se la scadenza lo permette, esponendo di nuovo la posta.

La verifica tecnica confronta l'anteprima, il ritorno con Continua e il saldo dopo l'incasso. In una prova umana interessa anche il motivo della scelta. Fermarsi pur sapendo di perdere il bando è diverso dal credere di avere già raggiunto la quota.

## Loop di campagna

```text
percorso -> evidenza -> firma comportamentale -> convergenza o esaurimento
-> Silenzio -> mutazione del Registro -> nuovo percorso
```

Il Registro considera i percorsi con almeno due arene superate e una decisione valida.
Alla convergenza della firma o al raggiungimento del tetto di evidenza
dell'Era arriva un Silenzio. I cambiamenti si percepiscono nei materiali,
nelle righe di stato, nell'ambiente e nei rapporti con gli abitanti. I nomi
delle Ere, la firma e le soglie restano interni.

Il filo del posto vuoto introduce scelte su denaro, Pressione e custodia
delle tracce. Il caso, il confronto e la copia si aprono in Ere diverse.
La copia precede la possibile chiusura del conto. Nell'ultima Era seguono
la chiusura del conto, l'ultimo bando, l'ultima copia e il congedo. L'ultimo
bando concede tutte e sette le arene, riprende la quota del gradino
precedente secondo le regole e lascia la strofa anche se mancato. Dopo il
congedo resta il rito senza Banco o bandi fino al quarto Silenzio. L'Assenza
chiude la campagna e cessa la classificazione.

Condizioni e soglie sono nel [canon del Registro](canon/REGISTRY_SYSTEM_SPEC.md).
Le scelte sul posto e sull'ultima Era sono nel [canon delle meccaniche](canon/MECHANICS_UNIFIED.md).
Il senso del congedo è nel [canone narrativo](canon/LORE_UNIFIED.md).

## Sistemi

| Leva | Cosa cambia nella decisione |
| --- | --- |
| Posta e Gloria | La posta è la Gloria ancora esposta. La quietanza registra la Gloria netta dopo trattenuta e bonus, secondo le condizioni del percorso. Un sigillo che regge aggiunge alla posta. Uno che cede ne toglie di norma metà, tutta nella famiglia Hybris, oltre ai costi del patto. |
| Pressione | Cresce con il rilancio e con alcune risposte alla folla. Pesa sul rischio del sigillo e contribuisce alla quietanza. |
| Favore | Resta lungo il percorso. Alto sostiene il primo colpo del sigillo. Basso riduce la quietanza e può bloccarla. Il trionfo della gradinata paga Denari e riporta il Favore a +4. La rivolta può imprimere un Segno. |
| Denari | Il conto di Vessa passa fra percorsi finché è aperto. Quietanza, bando e trionfo alimentano il saldo. Rivolta, marchio ed esiti avversi specifici lo riducono. Il Banco permette di intervenire su Favore, Pressione e copertura della posta. |
| Segni | Tracce di costi sul corpo che modificano le condizioni delle arene successive. Un Segno già presente può essere mostrato alla gradinata quando la cera si incrina e la scelta è disponibile. |
| Bando e scala | La quota e la scadenza danno una ragione per mettere altro in gioco. Una quietanza valida paga anche quando manca il bando. Finché il conto è aperto il bando ordinario chiuso paga Denari e fa avanzare la scala se incompleta. |
| Catena | I sigilli d'arena retti di fila valgono ×1, ×1,5, ×2 e ×3 dal quarto. I colpi della stessa arena condividono l'anello. Un cedimento spezza la catena. Un Segno mostrato la fa ripartire dal sigillo salvato. |

La promessa (Bet) è l'offerta con rischio e conseguenza. Il patto è il
vincolo dopo la firma. I Path sono famiglie interpretative derivate dagli
atti. Condanne e Archivio conservano registrazioni consultabili. La firma
comportamentale è il profilo interno e multidimensionale con cui il
Registro legge quelle scelte.

## Regole di scelta

- Mostrare l'alternativa, il costo e la destinazione del risultato prima
  dell'atto. Una scelta bloccata indica la causa in termini di gioco.
- Una stessa azione può essere sensata o rischiosa in base alla posta, alla
  catena, alla gradinata, al conto e alla distanza dal bando. Il giocatore
  deve poter riconoscere che cosa è cambiato dal giro precedente.
- L'incertezza del sigillo e il mistero del Registro convivono con comandi
  espliciti. L'esito usa le condizioni di gioco dichiarate. Le Ere possono
  orientare le offerte eleggibili senza alterare di nascosto le probabilità.
- La firma confronta le decisioni effettivamente aperte. Ripetere una
  condotta produce memoria e classificazione. Il costo di un'opzione
  indisponibile resta spiegato nella presentazione.

## Object-First

Le azioni gameplay seguono la [grammatica degli oggetti](object_grammar.md).

```text
intento -> oggetto -> gesto -> feedback -> registrazione
```

Un comando può usare un pulsante tecnico. Oggetto, stato e conseguenza gli
danno significato nell'arena. Volume, lingua, risoluzione, ritorno e uscita
usano convenzioni accessibili.

## Progressione

La scala dei bandi apre racconti e tre pagine di patti. I racconti del posto
arrivano anche nelle Ere previste quando la scala avanza più lentamente.
Il conto, l'acclamazione del prossimo percorso e la gesta più alta sono
tracce persistenti previste dalle rispettive regole. Segni e condanne
cambiano l'evidenza disponibile. Il Registro modifica tono e struttura,
mentre l'Archivio conserva le memorie definite. La progressione riguarda
possibilità di scelta, conoscenza e classificazione, con i costi del Banco
descritti nel canon.

## Durata e ritmo

Aprire, leggere, scegliere e firmare ricorrono in ogni arena. La gradinata
propone uno scambio ordinario, tre nell'ultima arena utile di un bando ancora
aperto e nell'arena speciale. Ogni colpo aggiuntivo è facoltativo quando
disponibile. Dopo il primo percorso, la tavoletta del patto attesta la firma
senza chiedere di nuovo un gesto. A fine percorso il fascicolo dà tempo per
leggere che cosa è rimasto e apre la possibilità di tornare.

Un gesto frequente deve restare breve e leggibile anche dopo molte arene.
La ripetizione acquista senso quando cambia il costo, la ragione per agire o
la memoria che il gesto lascia. Pressione e posta possono rendere familiari
i comandi e diversa la decisione. Una transizione fra Ere sposta l'atmosfera
e le possibilità, mentre i nomi delle Ere restano interni.

La prima campagna mira a circa 10 ore di contenuto significativo, obiettivo
richiesto il 28 ottobre 2026. Durata, varietà e affaticamento richiedono
misurazione umana. [Ritmo di campagna](campaign_pacing.md),
[baseline di ottobre](support/campagna_economia_2026-10-28.md).

## Non obiettivi

- combat, nemici o controlli avatar real-time;
- build, equipaggiamento o skill tree;
- missioni giornaliere o loop infinito;
- personificazione morale del Registro;
- Felix come guida, boss o modello da imitare.

## Verifica

- I cambi di regola aggiornano `docs/canon/MECHANICS_UNIFIED.md`.
- I cambi di flusso aggiornano `docs/canon/RUN_ARCHITECTURE_CANON.md`.
- Le modifiche player-facing compilano la scheda object-first. Quelle
  visibili richiedono QA visuale.
- Per le modifiche alla campagna scegliere i controlli su salvataggi, determinismo e integrazione secondo [Testing](testing.md). Per CS-04 resta richiesta la campagna completa.

## Stato della spine tecnica

Il candidato implementa firma persistente, isteresi, ramp, Silenzi e Assenza
con guardia al riavvio. La prova accelerata verifica la raggiungibilità.
Restano da verificare con persone tensione, ripetizione, percezione della
fine e durata. CP-03 è il prossimo gate umano. Il
[piano di sviluppo](development_plan.md) riporta i gate e le
[decisioni di prodotto](product_decisions.md) riuniscono i punti aperti.
