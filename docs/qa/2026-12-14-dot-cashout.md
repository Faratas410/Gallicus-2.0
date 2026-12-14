# Gallicus 2.0 · verifica della Quietanza

Base: `27945bf`, consegna del 14 dicembre. Nessuna modifica alle regole di gioco o ai salvataggi.

Il validatore prima accettava i token dell’incasso e della fine della corsa ovunque nel log, anche in ordine inverso. Ora per `ROUTE_CASHOUT` richiede la richiesta, il marcatore esatto `END_RUN` e l’uscita di smoke nell’ordine osservato in gioco. `END_RUN_FINAL` da solo non sostituisce `END_RUN`.

Verifiche Linux (Godot 4.7.2, profili isolati):

- `python -B scripts/ci/test_headless_smoke_validator.py`: PASS, inclusi due casi negativi per ordine errato e marcatore finale al posto di `END_RUN`.
- `python -B scripts/ci/run_headless_smoke.py --scenario ROUTE_CASHOUT --godot-bin /usr/local/bin/godot`: PASS in runtime, diagnostica locale.
- Import Godot, CP02 (migrazione, recupero, quarantena e normalizzazione) e audit runtime (menu, Continue e feedback dell’autosalvataggio) superati sullo stesso sorgente di gioco. Le scritture fallite nell’audit sono iniettate nel profilo di test.
- `git diff --check`: PASS. Windows, CI canonica, giudizio umano e rilascio non verificati da questa consegna.
