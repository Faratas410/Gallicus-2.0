# Ritmo della campagna

**Domanda di prova** · Quando il gesto è ormai familiare, che cosa spinge a firmare ancora?

Questo documento è per chi osserva. Le Ere e le soglie sono strumenti interni. Evitare di anticiparle a chi gioca. La [guida alle prove](playtest_guide.md) definisce le sessioni e il [registro](playtest_feedback_log.md) conserva i risultati.

## Tre misure da tenere separate

| Misura | Come leggerla |
| --- | --- |
| Percorsi giocati | Contare le partenze e distinguere quelli conclusi, quelli interrotti e le riprese. Continua riprende lo stesso percorso. |
| Evidenze del Registro | Un percorso deve aver superato almeno due arene e registrato una decisione valida. La chiusura anticipata può comparire nel diario senza far avanzare il conteggio. Le quattro Ere giocabili possono terminare per convergenza o esaurimento. I minimi teorici sono 8, 7, 6 e 5. I tetti sono 12, 11, 10 e 9. Il totale di 26–42 riguarda le evidenze. Era 4 è lo stato terminale. |
| Tempo della persona | Riportare tempo attivo, lettura del fascicolo, pause, aiuti e interruzioni. Documentare ciò che manca nei log. Le ore di una simulazione accelerata non stimano la durata umana. |

Fonti per il conteggio e la persistenza · [Specifica del Registro](canon/REGISTRY_SYSTEM_SPEC.md), [selezione delle evidenze](../scripts/systems/run_manager.gd), [calcolo dell'evoluzione](../scripts/systems/run/registry_evolution.gd), [schema dei dati](data_schema.md). Il riferimento di prodotto resta **circa dieci ore di gioco significativo** nella prima campagna. Le durate più brevi o più lunghe sono risultati da spiegare. Evitare di compensare aggiungendo attese o ripetizioni.

## Cosa sappiamo dalle prove automatiche

La [matrice del 12 dicembre](support/pass_2026-12-12.md) confronta tre strategie sugli stessi semi 424242, 1782373819 e 777001, con testimonianza e custodia. La ripetizione del 13 dicembre sul codice di Dot ha dato gli stessi riepiloghi economici. Le tre cifre di ogni serie seguono l'ordine dei semi indicato.

| Strategia | Percorsi giocati | Denari prima della chiusura del conto | Ultimo bando chiuso |
| --- | --- | --- | --- |
| Bando con acquisti | 43 / 45 / 44 | 6 / 11 / 26 | 1 su 3 |
| Bando senza acquisti | 43 / 45 / 44 | 302 / 269 / 216 | 1 su 3 |
| Prudente senza acquisti | 43 / 42 / 42 | 166 / 190 / 192 | 0 su 3 |

Le nove campagne hanno raggiunto l'Assenza in 391 percorsi. In 222 mancava una scena di campagna. Nel conteggio delle scene sono esclusi i brevi scambi con la gradinata. I due successi sull'ultimo bando sono entrambi sul seme 777001. Tre semi condivisi limitano ciò che si può dedurre sulla difficoltà. Un saldo alto può dipendere dalla strategia imposta al simulatore. Per capire se un servizio conviene, osservare anche a quale opportunità rinuncia chi conserva i Denari.

Per riprodurre la matrice usare le [istruzioni di Dot](../Dot/VERIFICHE.md) e registrare commit, versione di Godot, semi, strategia, scelte del posto e risultati. I [dati di ottobre](support/baseline_economia_ritmo_2026-10-29.md) precedono la revisione dell'incasso netto. Per confronti causali ripetere sullo stesso insieme di condizioni.

## Dove osservare il ritmo

| Momento | Segnale da raccogliere | Prima verifica se manca |
| --- | --- | --- |
| Prima firma e prima quietanza | La persona prevede il guadagno e sa cosa espone rilanciando | Controllare se distingue posta, trattenuta e accredito prima di cambiare il rischio |
| Gesto ormai noto | La persona legge qualcosa di diverso o anticipa sempre lo stesso comando | Annotare tre percorsi consecutivi con offerte, risposta, motivo e tempo di attesa |
| Tratto centrale | Un ricordo modifica il modo di leggere la scelta successiva | Confrontare con il tratto 14–24 del seme 1782373819 con acquisti, il più lungo senza scena nella matrice. Verificare anche gli scambi brevi |
| Posto di Dima e copia | La persona collega la scelta a qualcuno o a un costo preciso | Dopo la ripresa chiedere che cosa è rimasto della decisione senza suggerire personaggi o risposte |
| Ultimo bando e chiusura del conto | La persona sa cosa può ancora ottenere e cosa ha perso valore | Separare comprensione delle condizioni, difficoltà del bando e utilità degli acquisti |
| Congedo e Assenza | La persona riconosce che il mondo si sta svuotando e sa quando la campagna è finita | Nei 4–6 percorsi dopo il congedo osservati in simulazione cercare il primo momento in cui la persona pensa di avere già finito |

Le finestre osservate in simulazione sono punti di confronto. Non annunciare un numero di percorsi o una scena attesa. Se la persona smette, conservare l'ultimo gesto, il motivo dichiarato e ciò che si aspettava dopo.

## Come decidere dopo la prova

1. Ricostruire la prima campagna includendo gli intervalli senza scene. Annotare fatti separati dalle interpretazioni e collegarli al candidato.
2. Confrontare un tratto desiderato e uno faticoso della stessa partita. Verificare se cambiano alternative, informazioni, conseguenze o solo il tempo necessario a ripetere un gesto.
3. Se la decisione è interessante ma il gesto pesa, intervenire prima su tempi e leggibilità. Se si capisce tutto ma la scelta è sempre obbligata, verificare gli incentivi. Se la conseguenza esiste e nessuno la nota, seguire la traccia fra gesto e risposta del mondo.
4. Registrare la decisione, l'alternativa scartata e la prova da ripetere. Una prima campagna orienta l'indagine. Per la firma restano richieste almeno tre campagne complete sulle build candidate.

Consultare le [decisioni di prodotto](product_decisions.md) prima di intervenire su durata, economia o progressione.
