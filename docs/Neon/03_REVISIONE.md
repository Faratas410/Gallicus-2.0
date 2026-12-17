# Consegna di Neon e revisione di Codex

[Mandato](README.md) · [Flusso](01_FLUSSO.md) · [Sceneggiatura](02_SCENEGGIATURA.md)

## Dove intervenire

Partire da [qualità del codice](../code_quality.md), [workflow](../development_workflow.md) e [test](../testing.md). Seguire un ingresso reale dal menu alla prima firma prima di modificare i componenti. Conservare una cattura continua con audio e indicazione degli input. Le quattro immagini allegate mostrano una riproduzione separata a 1280×720 in italiano. La cattura automatica salta il resto del prologo dopo la prima battuta. Non ricostruisce le azioni della persona.

| Percorso | Punti di ingresso nel progetto | Controllo di regressione |
| --- | --- | --- |
| Soglia e ritorno | `scripts/ui/main_menu.gd`, `ui_root.gd`, `pixel_scene.gd` nella stessa directory | Partita nuova, Continua e stato terminale portano alla destinazione corretta. Impostazioni resta leggibile. Nessun input del menu seleziona il patto |
| Parole e memoria | `scripts/ui/opening_prologue.gd`, `seat_case.gd` e `scripts/content/` con `campaign_dialogues.gd`, `arena_characters.gd`, `cantastorie.gd` | Mettere in scena ogni variante con il suo prerequisito. Nessuna risposta implicita alle scelte del posto. Verificare chiusura, salto e ritorno in una scena incompleta |
| Libro e firma | In `scripts/ui/` seguire `ritual_status_header.gd`, `betting_circle_ui.gd`, `registry_volume.gd`, `registry_signature_overlay.gd` | La pagina indicata e il patto firmato coincidono anche cambiando idea. Tenere premuto Invio e fare doppio clic non devono provocare un secondo impegno. Verificare focus dopo Banco, opzioni e annullamento |
| Esito e continuità | `scripts/ui/manifesto_verdict.gd`, `ui_root.gd` e percorso autorevole in `scripts/systems/run_manager.gd` | Confrontare prima e dopo a parità di stato e scelta. Una sola applicazione di premio, perdita, Marchio e avanzamento quando previsti. Ricontrollare dopo il caricamento |
| Atmosfera | Confrontare il compositing di `pixel_scene.gd` e `assets/ui/official/ritual_aging.gdshader` con il risultato nell'EXE | Parole, focus e rischio restano distinguibili in scala di grigi e con movimento ridotto. Ascoltare su diffusori e in cuffia, poi ripetere a volume zero |

Il flusso appartiene a RunManager. GameEvents trasmette gli eventi. La UI presenta dati reali e inoltra intenzioni. Aprire il libro, vedere una battuta, scegliere una pagina e firmare sono eventi distinti. Evitare nuovi flag di salvataggio per lo stato visivo del foglio.

## Cosa deve provare l'automazione

1. **Ingresso reale.** In `tools/visual_qa_capture.gd` il percorso con `_dismiss_opening_overlays` usa il salto. In `tools/registry_volume_capture.gd` la preparazione chiude il prologo e apre il volume. Aggiungere una cattura prima di questi aiuti. Con il solo ingresso dal titolo, entrambe le offerte devono essere leggibili e raggiungibili. Nessuna firma fino alla conferma.
2. **Lettura.** In `scripts/ci/illustrated_dialogue_contract.gd` distinguere il vecchio avvio automatico a sei battute dalla lettura estesa. Spostare sul percorso volontario le verifiche di attivazione, protezione iniziale di mezzo secondo, navigazione, salto, interruzione e riapertura. Una lettura interrotta non vale come completata. Conservare il controllo del contenuto previsto e delle varianti. Aggiungere il percorso senza lettura e verificarne la ripresa. Documentare ogni differenza attesa prima di aggiornare le immagini di confronto.
3. **Esiti.** Eseguire i contratti mirati di presentazione, dialoghi, audio, localizzazione, salvataggi e percorsi toccati indicati in [Testing](../testing.md). Provare anche un patto diverso dall'esempio del brief. I dati dei patti possono cambiare. Verificare che la scelta mostri la conseguenza giusta prima della conferma e che il gioco applichi quella promessa.

Per la regressione integrata del pacchetto completo usare Godot 4.7.2 e una directory di risultati nuova. Dalla radice del progetto, ad esempio in PowerShell

```powershell
python scripts/ci/run_testing_playbook.py --godot-bin ".\tools\godot\Godot_v4.7.2-stable_win64_console.exe" --output-dir "artifacts/neon-retest-01" --scenario FULL_RUN --scenario KEYBOARD_FULL_RUN --scenario BET_PRESENT --scenario CORE_CONTINUITY --scenario ROUTE_CASHOUT --scenario ROUTE_DOUBLE --scenario ROUTE_CONDANNA --scenario ROUTE_REGISTER_FINAL
```

Separare l'esito locale dal checkpoint Linux completo sul commit candidato. Il verde di `8633875` vale solo per la base.

## Revisione e prova umana

Neon consegna diff, base e stato locale, elenco di modifiche alle aspettative dei test, log con casi falliti o non eseguiti, stringhe prima/dopo nelle tre lingue e prove del [mandato](README.md). Identificare la build Windows con manifest e SHA-256. Tenere separati salvataggi di prova e profilo originale.

Codex rilegge il diff, ripete i percorsi modificati e confronta ingresso, selezione, firma, risposta e ritorno nello stesso ordine. Per ogni problema annota stato iniziale, comando, atteso, osservato e prova. Restituire a Neon i casi in cui una scena interrompe ancora la scelta, una battuta anticipa un fatto impossibile, il focus sparisce o una promessa diverge dal risultato.

Sul nuovo candidato seguire la [guida CP-03](../playtest_guide.md). Tre profili puliti, 2–3 minuti per prova. Nessun suggerimento sul libro. Cronometrare dal via, annotare prima azione, esitazione, firma, risposta e decisione sulla posta. Segnare anche le uscite precoci. Nessun timer aggiunto al gioco.

Dopo la prova chiedere «Cosa ti ha fatto scegliere quella pagina?», «Cosa è cambiato dopo la firma?» e «Quale frase o gesto ti è rimasto?». Se la persona si ferma prima, chiedere «Cosa pensavi di poter fare qui?». Registrare le parole prima di interpretarle. Ripetere a parte la matrice di accessibilità, lingue e risoluzioni. Una schermata più sobria da sola non risolve il problema di comprensione.

Aggiornare il [registro](../playtest_feedback_log.md). Una questione Important o Critical aperta impedisce il go. La decisione umana su CP-03 e la valutazione della campagna intera restano separate.
