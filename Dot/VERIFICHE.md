# Verifiche per Dot

[Incarico e priorità](README.md) · [Piano dei test](../docs/testing.md) · [Guida alle sessioni](../docs/playtest_guide.md)

## Ripartire da una copia pulita

Dalla radice del progetto in PowerShell, con Python 3 e Godot 4.7.2 console. Adegua il percorso del binario alla macchina. I binari e la cartella locale `artifacts/` sono esclusi da Git. I comandi creano una nuova cartella per conservare i risultati precedenti.

```powershell
git status -sb
git rev-parse HEAD
$godot = (Resolve-Path '.\tools\godot\Godot_v4.7.2-stable_win64_console.exe').Path
& $godot --version
$qa = "artifacts/dot-$(Get-Date -Format yyyyMMdd-HHmmss)"
New-Item -ItemType Directory -Path $qa | Out-Null
python scripts/ci/run_testing_playbook.py --godot-bin $godot --output-dir "$qa/playbook" --scenario FULL_RUN --scenario KEYBOARD_FULL_RUN --scenario CORE_CONTINUITY --scenario BET_PRESENT --scenario ROUTE_CASHOUT --scenario ROUTE_DOUBLE --scenario ROUTE_CONDANNA --scenario ROUTE_REGISTER_FINAL
```

Controllare il codice di uscita e `testing_playbook_summary.json`. Il playbook include l'import. In caso di problemi di cache, ripetere l'import con `python scripts/ci/run_godot_import.py --godot-bin $godot`. Usare i runner Python, che isolano i profili dei test. Alcuni contratti GDScript cancellano o corrompono appositamente i dati del loro profilo.

## Controlli mirati dopo una correzione

| Area | Comando dalla radice |
|---|---|
| Migrazione, copie ed errore di scrittura | `python scripts/ci/run_cp02_runtime_contract.py --godot-bin $godot` |
| Menu, selezione, firma e Continue | `python scripts/ci/run_audit_runtime_contract.py --godot-bin $godot` |
| Bando e quietanza | `python scripts/ci/test_bando_ladder_contract.py` e `python scripts/ci/test_ledger_economy_contract.py` più il caso runtime di liquidazione nel runner campagna |
| Campagna, conto, richiami, tempo e riavvio finale | `python scripts/ci/run_campaign_runtime_contract.py --godot-bin $godot --output-dir "$qa/campaign"` |
| Controlli visivi e movimento | `python scripts/ci/run_art_uniformity_contract.py --godot-bin $godot` |
| Audio e dialoghi | `python scripts/ci/run_av_runtime_contract.py --godot-bin $godot` |
| Traduzioni | `python scripts/ci/test_i18n_contract.py` e reimport delle risorse compilate se cambiano i CSV |

Per confrontare le tre strategie ripetere la matrice con gli stessi parametri del pass.

```powershell
python -I tools/run_economy_matrix.py --godot-bin $godot --output-dir "$qa/netto" --workers 2 --seat witness --copy keep
python -I tools/economy_baseline_report.py "$qa/netto/summary.json" --output-dir "$qa/report"
python scripts/ci/check_docs_active_refs.py
python scripts/ci/test_no_mojibake.py
git diff --check
```

## Prove con persone

Aprire [PLAYTEST_GALLICUS.cmd](../PLAYTEST_GALLICUS.cmd) su Windows. Gli slot 1–3 sono per prove brevi da 20–30 minuti, gli slot 4–6 per campagne distinte. Riprendere lo stesso numero dopo una pausa. Usare un numero nuovo per una prima partita. I dati in `artifacts/playtest/` rimangono locali.

Prima della conferma chiedere quanta Gloria e quanti Denari verranno registrati. Alla ripresa chiedere quale decisione è stata ricordata. Registrare il primo momento di stanchezza e distinguere tempo attivo, lettura del fascicolo, pause e aiuti. Trascrivere osservazioni e decisioni nel [registro dei playtest](../docs/playtest_feedback_log.md). Le circa dieci ore sono un obiettivo da verificare.

## Stato delle prove precedenti

Il pass del 12 dicembre ha superato localmente 52 passi del playbook durante lo sviluppo, otto scenari, nove simulazioni e controlli mirati successivi. La revisione finale ha superato 39 test Python e la verifica dei riferimenti. Il selettore dei profili è stato provato anche con avvio simulato. Il primo compito tecnico è rieseguire la verifica integrale sul commit ricevuto. Tenere separati esito locale, CI Linux sul commit, approvazione umana e pubblicazione.
