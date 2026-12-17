# Gallicus CP-03 · Esito della terza passata

17 dicembre 2026 · Base `5a9b91d` · Windows x64, Godot 4.7.2 · CP-03 ancora aperto (in attesa di revisione Codex, CI Linux canonica e tre prove umane da 2–3 minuti).

[Mandato](README.md) · [Flusso](01_FLUSSO.md) · [Sceneggiatura](02_SCENEGGIATURA.md) · [Revisione Passata 2](06_REVISIONE_PASSATA_2.md) · [Confronto 25 sequenze](05_CONFRONTO_25_SEQUENZE.md)

## 1. Anomalie Important risolte

1. **Doppio clic sulla firma (`double_click = true` a 200 ms).**
   - In `scripts/ui/betting_circle_ui.gd`, `_input(event)` intercetta e consuma sia la pressione `double_click = true` sia il successivo rilascio (`_swallow_double_click_release`) su pagine (`Btn_Select_*`) e pulsanti di firma (`Btn_Sign_*`) prima del segnale `pressed`.
   - Una conferma deliberata successiva (`double_click = false`) sulla promessa già selezionata invia regolarmente una sola richiesta.
   - **Prova automatizzata:** in `scripts/ci/audit_runtime_contract.gd` è stato aggiunto il caso esatto di Codex (clic singolo su destra → attesa 210 ms → pressione+rilascio con `double_click = true`, verificando zero `request_place_bet` e zero `bet_placed`), seguito da conferma singola deliberata.
2. **Ripresa incoerente da Continua dopo passaggio al Banco.**
   - In `scripts/ui/betting_circle_ui.gd`, `_preserved_selection_for_banco` e `_returning_from_banco` vengono azzerati in `open()`, `close()`, `set_offers()` e sui segnali `request_show_main_menu`, `run_started`, `run_ended`.
   - La selezione è conservata esclusivamente nel rientro diretto dal Banco (`_on_open_book_pressed`) o da `Ascolta` sulla stessa offerta autorevole.
   - **Prova automatizzata:** in `scripts/ci/audit_runtime_contract.gd` sono coperti entrambi i percorsi paralleli (`Registro → Banco → Menu → Continua` e `Registro → Menu → Continua`), verificando `selected_bet_id == &""` al rientro.

## 2. Chiarezza della scelta (`SCEGLI → FIRMA`) e proporzioni 1080p

- All'apertura del Registro entrambe le pagine mostrano **`SCEGLI`** (EN `CHOOSE`, ES `ELEGIR`) e il suggerimento inferiore recita **`Scegli una promessa.`** (`Choose a promise.` / `Elige una promesa.`).
- Dopo la selezione di una pagina, solo quella mostra **`FIRMA`** (`SIGN` / `FIRMAR`) con segnalibro in ceralacca (`#923C32`) e suggerimento **`<Nome> — Conferma con FIRMA.`**, mentre l'altra rimane **`SCEGLI`**.
- I corpi tipografici di `BettingCircleUI` (titoli, intestazioni, testo pagina, `SCEGLI`/`FIRMA`, testata, `BANCO` e prompt) scalano ora proporzionalmente con `_ui_scale_factor` fra 1280×720 e 1920×1080.
- Aggiornati `assets/i18n/it.csv`, `en.csv`, `es.csv` (e `.translation`) e `scripts/ci/test_promise_signature_object_contract.py`.

## 3. Rifinitura artistica e soglia del menu

- **Targhe della gradinata e fascia voci (`scripts/ui/ritual_pixel_object.gd`, `scripts/ui/ritual_pixel_stage.gd`):** aggiunta base pergamena opaca (`#E7D7B5`) dietro l'area di lettura delle targhe (`tile >= 2` e `tile == 0`) e supporto opaco bordato per `AudienceParchment`, eliminando la trasparenza del fondale dietro le scritte.
- **Soglia del menu (`scripts/ui/main_menu.gd`):** l'insegna `GALLICUS` è stata portata sotto la chiave d'arco (`460×116`), lasciando aperta la vista centrale dell'arena assolata, con l'invito `ENTRA NELL'ARENA` ancorato alla soglia inferiore e le utilità (`ARCHIVIO`, `IMPOSTAZIONI`, `CREDITI`) allineate al margine basso.

## 4. Sequenza continua dello stesso ramo (`artifacts/neon-pass3-dopo/`)

Tutte le catture sono state rigenerate sul diff finale (Godot 4.7.2, profilo isolato, seed `1782373821`, scelta destra `Via della prudenza` confermata sulla destra):

- Menu: `artifacts/neon-pass3-dopo/01-menu-720p.png`, `01-menu-1080p.png`
- Offerte iniziali senza selezione (`SCEGLI` / `SCEGLI`): `04-offerte-nessuna-scelta-720p.png`
- Selezione destra (`SCEGLI` / `FIRMA` su `Via della prudenza`): `04-offerte-scelta-destra-720p.png`, `04-offerte-scelta-destra-1080p.png`, `04-offerte-en-720p.png`, `04-offerte-es-720p.png`
- Firma destra (`PATTO FIRMATO · VIA DELLA PRUDENZA` con penna sulla pagina destra): `05-firma-destra-720p.png`
- Gradinata opaca: `06-gradinata-720p.png`
- Rito di giudizio (`COLPISCI` singolo): `07-rito-720p.png`
- Posta / Quietanza / Rilancio (Vessa dipinta al banco): `08-posta-720p.png`

## 5. Regressione e build Windows CP-03

- **Playbook completo (`artifacts/neon-pass3-retest-01/testing_playbook_summary.json`):** **60/60 PASS** (46 contratti statici, import Godot 4.7.2, CP-02, audit con i nuovi test doppio clic e Continua, uniformità artistica, contratti AV/personaggi/dialoghi, campagna completa di 50 percorsi fino a `REGISTRY_ABSENCE`, 8/8 scenari smoke).
- **Audio:** verificate tutte le transizioni di partitura e cue tramite `av_runtime_contract` e `test_av_asset_contract`; l'ascolto umano dal vivo su diffusori/cuffia resta da completare insieme alle sessioni umane CP-03.
- **Build Windows x64:**
  - Percorso: `artifacts/exports/neon-cp03-p3/Gallicus_Neon_CP03_Pass3.exe`
  - Dimensione: `220.165.528` byte
  - SHA-256: `EA2290AA16BD050D387B830C0B46C9877475D016E19E1AB4B08CC8A931C32A99`
  - Verifiche sull'EXE: `KEYBOARD_FULL_RUN` (`--exported-game`, profilo isolato) **PASS**, `inspect_export_assets.gd` **PASS** (`PACK_ORIGINAL_IMAGES=56`, `PACK_ORIGINAL_AUDIO=50`, `PACK_INSPECTION_OK`).

## 6. Limiti e gate aperti

- **CP-03 non è dichiarato superato.** Restano richiesti: revisione indipendente di Codex, checkpoint CI canonico Linux (`full`) sul commit candidato e tre prove umane da 2–3 minuti su profili puliti (incluso ascolto audio diretto e verifica EN/ES interattiva).
