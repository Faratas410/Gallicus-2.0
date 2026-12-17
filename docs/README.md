# Gallicus 2.0 · Guida al progetto

**L'arena dimentica. Il Registro no.** In un percorso il giocatore decide quanto rischiare per la Gloria. Attraverso molti percorsi scopre che cosa gli altri ricordano delle sue scelte. La campagna di Gallicus 1.0 termina con l'Assenza del Registro.

## Da dove ripartire

Siamo al **Core Playable Candidate**. La campagna è già percorribile fino alla fine. La prossima decisione è se il rituale si capisce e invita a rigiocare senza che qualcuno lo spieghi. Il [piano attivo](development_plan.md) identifica il candidato, le prove mancanti e le condizioni per proseguire.

- **Per il redesign dopo la prima prova**, seguire il [mandato per Neon](Neon/README.md) e il [registro CP-03](playtest_feedback_log.md). Conservare il profilo 1 come evidenza.
- **Per CP-03 su Windows**, estrai il pacchetto e apri `AVVIA_CP03.cmd`. Scegli un profilo nuovo per ciascuna prova da 2–3 minuti.
- **Per giocare dai sorgenti**, apri [PLAYTEST_GALLICUS.cmd](../PLAYTEST_GALLICUS.cmd) e scegli un profilo dedicato. Per una prima esperienza evita i documenti sulla trama.
- **Per condurre CP-03**, prepara la build identificata, segui la [guida alle prove](playtest_guide.md) e registra le osservazioni nel [diario](playtest_feedback_log.md).
- **Per proporre una modifica**, parti dalla [direzione](direction.md), individua la decisione del giocatore che cambia e consulta il [registro delle decisioni](product_decisions.md).

## Mappa di lettura

| Domanda | Documento |
| --- | --- |
| Che cosa deve essere finito per Gallicus 1.0? | [Perimetro e criteri di completamento](design_skeleton.md) |
| Che cosa si vuole far provare? | [Esperienza del giocatore](player_experience.md) |
| Quali scelte offre il gioco? | [Game design](game_design.md) e [grammatica degli oggetti](object_grammar.md) |
| Come distinguere ritmo, durata e ripetizione? | [Ritmo della campagna](campaign_pacing.md) |
| Chi parla e cosa può raccontare? | [Contenuti](content_bible.md) ed [etica e rappresentazione](ethics_and_representation.md) |
| Come presentare un gesto? | [Direzione artistica](art_direction.md), [layout](layout_rules.md), [audio](audio_direction.md) e [regia](cinematic_direction.md) |
| Come integrare materiali, testo e suono? | [Produzione degli asset](asset_pipeline.md), [accessibilità e lingue](accessibility_localization.md), [crediti audio](audio_credits.md) |
| Come intervenire sul progetto? | [Regole locali](../AGENTS.md), [ciclo di lavoro](development_workflow.md), [qualità del codice](code_quality.md), [dati e salvataggi](data_schema.md) |
| Cosa verificare e consegnare? | [Test](testing.md), [checklist di rilascio](release_checklist.md) e [pubblicazione Steam](steam_release.md) |

## Autorità e aggiornamenti

Il [canon](canon/FOUNDATIONS.md) governa le regole secondo la [matrice delle responsabilità](canon/CANON_DEPENDENCY_MATRIX.md). Consulta [meccaniche](canon/MECHANICS_UNIFIED.md), [Registro](canon/REGISTRY_SYSTEM_SPEC.md), [architettura](canon/RUN_ARCHITECTURE_CANON.md), [interfaccia](canon/UI_CANON.md), [lore](canon/LORE_UNIFIED.md) e [glossario](canon/GLOSSARY_ENTITIES.md) per il dominio interessato. La [cronaca delle Ere](canon/REGISTRY_ERA_CHRONICLE.md) copre la lettura narrativa. Per le revisioni canoniche vale il [processo di modifica](canon/PROCESS_AND_FREEZE.md). `RunManager` governa il flusso, `GameEvents` trasporta gli eventi e la UI presenta lo stato e invia intenti.

I [contratti tecnici](contracts/) sono verificati anche dalla CI. Quando cambia un comportamento, aggiorna il documento del dominio e le prove correlate. Aggiorna il piano quando cambia una priorità o l'esito di un passaggio. Per i compromessi di prodotto conserva motivazione e criterio di riesame nelle decisioni. Una nota storica non autorizza nuove modifiche.

## Evidenze e storia

La [cronologia](support/cronologia_sviluppo_2026-12-16.md) conserva i precedenti resoconti e i pacchetti tecnici. Le [note di supporto](support/), le [verifiche puntuali](qa/) e l'[archivio](archive/INDEX.md) documentano i rispettivi candidati. Per una consegna identificare sempre revisione, modifiche locali e prove effettuate.
