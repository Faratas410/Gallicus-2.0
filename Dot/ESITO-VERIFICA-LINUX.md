# Gallicus 2.0 | Esito verifica Linux

Base: `32398b1`. Questa consegna è su un ramo di revisione, non su main.
Nessun cambio a bilanciamento, condizioni di avanzamento o pubblicazione.

| Problema | Correzione | Prova mirata |
|---|---|---|
| Autosalvataggio fallito senza avviso in gioco | La fascia dell'arena segnala l'errore in IT/EN/ES e lo azzera a una scrittura riuscita. | Scrittura temporanea e rinomina finale bloccate a turno in un profilo isolato; copia recuperabile conservata. Audit e CP-02 superati. |
| Il Bando sostituiva i 19 netti con i 24 di posta durante la Quietanza | La fascia conserva l'anteprima della scelta attiva; non la mostra per un Bando scaduto o una Quietanza bloccata. | Seme `1782373819`: 24 − 5 = 19, quota 30, 11 mancanti e 6 Denari. Stesso dato dopo Continua e accredito di 6 all'incasso. |
| Ricordo ripetuto a soglia ferma in due percorsi distinti | La risposta viene ricordata per soglia separatamente dalle scene; Continua mantiene il ricordo del suo checkpoint. | Due percorsi brevi, semi `1782373819` e `1782373820`; quattro prove in entrambi. Test mirato e controllo del ricordo di Nerio superati. |

La base pulita ha superato 60 controlli su 60, inclusi otto scenari, e la
campagna automatica è arrivata all'Assenza del Registro in 50 percorsi:
31 privi di scene, sei dopo il congedo. Non sono dati di playtest umano.
Sul ramo sono stati verificati i contratti mirati, la geometria dei testi
a 960×540, 1280×720 e 1920×1080 e le reazioni del bus audio, incluso lo stop
durante il Silenzio. Queste prove sono headless e non sostituiscono resa
a schermo, ascolto, prova Windows o il checkpoint CI canonico.

Per rieseguire: [VERIFICHE.md](VERIFICHE.md); il runner campagna include
ora entrambi i nuovi contratti di regressione.
