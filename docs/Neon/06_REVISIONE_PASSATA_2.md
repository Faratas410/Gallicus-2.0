# Gallicus · Revisione indipendente della seconda passata

Base locale `525110b`, 21 file tracciati modificati e nuovo confronto editoriale 05. Windows, Godot 4.7.2. SHA-256 dell'EXE `AEC5479BFF9DF1120AB70A2A8859BE27801F51850B7F68060BE3192BB4AC1554`. CP-03 aperto.

## Riferimenti per la terza passata

La revisione descrive il diff rispetto a `525110b`. Il codice esaminato è incluso nello stesso commit di questo documento. Riparti da quel commit, preservando il lavoro locale. Gli script di diagnosi e i log GameForge citati in fondo sono locali. I casi da riprodurre sono descritti qui sotto.

- A 720p confronta [menu](passata-2/01-menu-720p.png), [dialogo](passata-2/02-dialogo-720p.png), [Banco](passata-2/03-banco-720p.png), [offerte iniziali](passata-2/04-offerte-nessuna-scelta-720p.png), [destra selezionata](passata-2/04-offerte-scelta-destra-720p.png) e [firma sinistra](passata-2/05-firma-720p.png). Le ultime due immagini mostrano scelte diverse.
- Prosegui con [gradinata](passata-2/06-gradinata-720p.png), [rito](passata-2/07-rito-720p.png) e [posta](passata-2/08-posta-720p.png). A 1080p verifica [menu](passata-2/01-menu-1080p.png) e [Registro](passata-2/04-offerte-1080p.png).
- Dopo le due correzioni, rendi esplicito il passaggio da SCEGLI a FIRMA. Rifinisci l'ingresso, il contrasto delle targhe e il sigillo. Verifica la continuità audio dal titolo alla posta. Mantieni il perimetro del [mandato](README.md) e consegna le prove secondo il [piano di revisione](03_REVISIONE.md).

## Standard tecnici

1. **Important · Continua cambia il significato di Invio.** Nel pacchetto esportato, scegliere destra, aprire Banco, emettere `GameEvents.request_show_main_menu`, premere Continua e poi Invio. Osservato `DOUBLE_OR_DIE` già selezionato al rientro e un evento `bet_placed` al primo Invio. Senza passare dal Banco la scelta è vuota e Invio seleziona soltanto. Riprodotto anche tramite RunManager. Il test usa la transizione di sistema nello stesso processo. Non dimostra persistenza su disco né l'accessibilità da un pulsante di menu in quella fase. In `scripts/ui/betting_circle_ui.gd` la variabile `_preserved_selection_for_banco` è impostata alla riga 426 e consumata alla riapertura a 784. Limitarla al ritorno diretto dal Banco per la stessa offerta. Invalidarla all'uscita dal percorso e all'apertura di una nuova sessione. Aggiungere i due casi paralleli e il riavvio a freddo senza modificare i salvataggi.
2. **Important · Doppio clic sulla firma.** Sul pulsante destro, inviare pressione e rilascio, attendere 200 ms e ripetere con `double_click=true` sulla seconda pressione. Osservato un patto concluso per `P3_CROWD_FEAST`. Sulla pagina lo stesso gesto lascia la scelta aperta. La soglia temporale di 120 ms in `_submit_offer_index` non distingue un doppio clic riconosciuto dal sistema da due azioni separate. Consumare il secondo clic della coppia prima del segnale pressed, incluso il rilascio. Verificare anche la conferma successiva deliberata. In `audit_runtime_contract.gd` la seconda pressione dopo 160 ms simula la conferma ordinaria. Aggiungere un caso distinto con il flag di doppio clic, controllando sia la richiesta sia l'accettazione.

## Aderenza al mandato

- **Prima scelta.** Ingresso senza scelta, Tab fra firme, Banco e Ascolta anche con movimento ridotto. La destra resta attiva al ritorno diretto da entrambi. Maiusc+Tab sposta il focus conservando la scelta. Conferma singola e nome del patto corretto nella prova di firma destra.
- **Chiarezza.** La prima azione è ancora etichettata FIRMA su entrambe le pagine. Usare SCEGLI sulla pagina libera e FIRMA solo su quella scelta, con indicazione esplicita nella lingua corrente. A 1080p controllare la dimensione relativa delle scritte e l'ampio spazio vuoto del foglio.
- **Regia.** Il fondale del Registro e quello della firma sono coerenti. La composizione del menu rimane pressoché invariata. Nella gradinata le targhe lasciano trasparire il fondo e tre righe di voci si contendono lo spazio. Rendere opaca la zona di lettura e tenere una sola reazione principale. Verificare in movimento il raccordo con i personaggi e il suono. La cattura 04 mostra una selezione destra e la 05 una firma sinistra. Fornire una sequenza continua dello stesso ramo. La prova strumentale non indica uno scambio di ID.
- **Testo.** Tutti i 25 ID sono nel documento. Cambiano entry e call rispetto alla prima passata. Tutte le 126 battute distinte hanno valori nei tre CSV. La presenza delle chiavi non certifica resa e naturalezza in scena. Restano da verificare EN ed ES a schermo e l'ascolto.

## Evidenze e ripresa

Sessione GameForge `f57d0f9c3df44fbc`, directory `temporanei/review`. Usare `probe.gd` con i log keys, sign e page, `resume.gd` per reduced e `resume3.gd` con c-bank e c-normal per Continua. Il primo tentativo di ripresa cercava RunManager nel nodo errato. Sono validi i confronti successivi. Nessun profilo utente coinvolto.

Controlli indipendenti superati sui 46 test statici, diff, codifica, tastiera dell'EXE e ispezione del pacchetto con 56 immagini e 50 audio. Il riepilogo di Neo in `artifacts/neon-pass2-retest-02` riporta 60 passaggi riusciti. La revisione ha ripetuto i casi mirati sul pacchetto e non l'intera campagna. Dopo le correzioni ricostruire l'EXE e ripetere le verifiche interessate. Linux completo e tre prove umane da 2–3 minuti rimangono separati.
