# Gallicus · Revisione indipendente della terza passata

Base locale `5a9b91d`, 12 file tracciati modificati e nuovo documento 07. Godot 4.7.2, Windows x64, EXE `Gallicus_Neon_CP03_Pass3.exe`, SHA-256 `EA2290AA16BD050D387B830C0B46C9877475D016E19E1AB4B08CC8A931C32A99`.

**Raccomandazione.** Procedere alla prova breve in italiano su profilo pulito. Entrambi i problemi di firma della seconda passata risultano risolti nelle prove mirate. CP-03 resta aperto.

## Catture della terza passata

- Segui il ramo italiano a 720p dal [menu](passata-3/01-menu-720p.png) alle [offerte](passata-3/04-offerte-nessuna-scelta-720p.png), alla [scelta destra](passata-3/04-offerte-scelta-destra-720p.png) e alla [firma](passata-3/05-firma-destra-720p.png). Prosegui con [gradinata](passata-3/06-gradinata-720p.png), [rito](passata-3/07-rito-720p.png) e [posta](passata-3/08-posta-720p.png).
- Confronta [menu](passata-3/01-menu-1080p.png) e [scelta a 1080p](passata-3/04-offerte-scelta-destra-1080p.png). Le immagini in [inglese](passata-3/04-offerte-en-720p.png) e [spagnolo](passata-3/04-offerte-es-720p.png) documentano il difetto di aggiornamento segnalato sotto.

## Standard tecnici

- Doppio clic sulla firma e sulla pagina destra, secondo clic marcato dal sistema a circa 200 ms. Nessuna richiesta e nessuna accettazione. La conferma successiva ha emesso una sola richiesta e una sola accettazione dello stesso ID.
- Registro e Banco verso il menu tramite GameEvents, poi Continua. Entrambi ripartono senza selezione. Anche chiudendo il processo dal Banco e caricando il profilo in un nuovo processo, il primo Invio seleziona senza firmare.
- Tab raggiunge entrambe le firme, Banco e Ascolta. Con movimento normale e ridotto, la destra sopravvive al ritorno diretto dai due pannelli. Maiusc+Tab sposta il focus lasciando intatta la scelta.
- **Localizzazione parziale al cambio lingua con libro aperto.** Selezionare una promessa in IT e invocare il gestore del menu `_on_language_selected` con 1, poi 2. Titolo e intestazione passano a EN ed ES. Il suggerimento resta «VIA DELL'HYBRIS — Conferma con FIRMA.» e il bando conserva «0 di 10 Gloria entro l'arena 4.». In EN resta anche BANCO. Le catture di Neo confermano la mescolanza. Selezionando la lingua dal menu prima di iniziare, i due percorsi risultano tradotti. La prova richiama il gestore direttamente e non dimostra l'accessibilità delle impostazioni durante la scelta.
- In `scripts/ui/betting_circle_ui.gd` controllare `_refresh_localized_text`, `_update_selection_prompt` e `_render_banco`. In `scripts/ui/ritual_status_header.gd` il corpo proviene da `bando_body.text`. Rigenerare anche il testo formattato alla fonte, preservando scelta e focus. Aggiungere una prova con e senza selezione, senza riaprire il libro, e aggiornare le catture localizzate.

## Aderenza al mandato

Le 11 immagini di Neo mostrano un ingresso più libero e il passaggio da SCEGLI a FIRMA. Nel ramo documentato la Via della prudenza resta a destra fino all'inchiostro. Il testo del Registro cresce a 1080p. Le targhe sono più leggibili. La gradinata appare poco popolata e il sigillo conserva un contrasto marcato. Valutare durante il gioco se distraggono dalla decisione. L'ascolto, il ritmo e la comprensione spontanea richiedono una persona.

## Evidenze e ripresa

Sessione GameForge `72f35510c28e4601`, directory `temporanei/review`. Prove sul pacchetto con `probe.gd` e `lingueMenu.gd`. Per le lingue usare i log menu-en, menu-es e menu-switch. Il primo tentativo con il solo SaveManager non attivava il cambio lingua. Nessun profilo originale usato.

Ripetuti 46 controlli statici, verifica diff e codifica, KEYBOARD_FULL_RUN sull'EXE e ispezione del pacchetto con 56 immagini e 50 audio. Il riepilogo di Neo in `artifacts/neon-pass3-retest-01` riporta 60 passaggi riusciti. La campagna completa e gli altri scenari non sono stati ripetuti in questa revisione. Restano il checkpoint Linux sul commit candidato, l'ascolto e tre prove umane da 2–3 minuti con registrazione nel diario.
