# Gallicus Development Plan

## Direzione

La roadmap porta a Gallicus 1.0 pubblicato su Steam. Il ciclo di sviluppo
con Astra e' in `docs/development_workflow.md`; preparazione store, build
Steam e lancio seguono `docs/steam_release.md`. Le fasi sono gate produttivi,
non versioni distribuibili. Una fase e' chiusa solo quando i suoi criteri sono
verificati; il lavoro successivo non deve mascherare blocker precedenti.

29 ottobre: lettura dell'anima, rischi e criteri di progettazione in
`docs/support/anima_gallicus_2026-10-29.md`; il report resta una base di lavoro,
non un'accettazione umana del tono o del coinvolgimento.

## Stato corrente

12 dicembre 2026 · Core Playable Candidate. Recupero dei due backup,
quietanza netta, progressione leggibile, richiami del posto, ultimi fogli,
audio e crediti nel [pass locale](support/pass_2026-12-12.md). Le dieci ore
sono un obiettivo di contenuto significativo da misurare con persone.
Prima di modificare i tetti delle Ere o il prezzo dei servizi raccogliere
tre prove brevi CP-03 e almeno una prima campagna cronometrata.
Restano aperti checkpoint Linux sul candidato e accettazione umana.

### Cronologia precedente

3 novembre: patch 1 sui test di sigillo e movimento implementata nel candidato
locale, senza modifiche al runtime di produzione. Contratti statici limitati a
risorse, localizzazione, segnali e regressione degli anchor; input, lock,
risposte e movimento verificati da Godot e collegati alla CI esistente.
Perimetro, candidato e risultati in
`docs/support/patch_test_semantici_2026-11-03.md`. La patch 2 e' implementata localmente:
apertura unica dell'offerta completa, selezione diretta nel manager e firma
bloccata se il payload autorevole e' vuoto o invalido. Handoff e prove in
`docs/support/patch_offerta_autorevole_2026-11-03.md`.
Core Playable Candidate invariato; campagna umana cronometrata, checkpoint
Linux del candidato e gate di pubblicazione restano aperti.

29-30 ottobre: obiettivo delle dieci ore ripreso su richiesta dell'utente.
Primo pacchetto eseguito senza cambi di gameplay: baseline economica su 24
campagne simulate, mappa degli eventi e proposta per l'arco del posto in
`docs/support/baseline_economia_ritmo_2026-10-29.md`. La campagna dura sempre
42 percorsi, 29-32 dei quali senza scene; l'ultima Era non ha contenuto nuovo.
30 ottobre: scelta la variante C, implementata e verificata localmente: l'arco
del posto avanza di un passo per Era (caso 1, confronto 2, copia 3) con un
richiamo per passo; playbook 52/52 su Windows. Prossimo passo: le altre
decisioni del rapporto (lunghezza, contenuto dopo il congedo, racconti per chi
gioca prudente, usi dei Denari, scambio ripetuto) e una sessione umana
cronometrata. Checkpoint Linux e lettura umana dei richiami restano aperti.
30 ottobre, smontaggio dell'ultima Era implementato: Vessa chiude il conto,
Orvo l'ultimo bando con l'ultima strofa di Lauro, Nerio l'ultima copia, poi il
congedo; playbook 52/52 su Windows. Dettagli, numeri e limiti in
`docs/support/baseline_economia_ritmo_2026-10-29.md`.
L'ultimo bando chiede ora un gradino in meno su tutte le 7 arene (opzione B);
probabilita' reale e gradimento restano da misurare con persone.
31 ottobre: tutti e sei i racconti del posto vuoto sono garantiti dalla loro
Era (`seats` Era 1, `scraping` Era 2); nessuno stile simulato li perde.
Lo scambio sulla copia compare una sola volta e mai dopo il congedo.
Chiusura del pacchetto: lunghezza confermata a 42 percorsi contati, nessuna
nuova meccanica dei Denari prima della prova umana, simulatore senza errori di
chiusura, registro locale del tempo attivo pronto per la sessione cronometrata.
Prossimo passo, umano: almeno una campagna cronometrata da profilo pulito
secondo `docs/playtest_guide.md`; poi checkpoint Linux sul candidato.
1 novembre: audio esteso nella stessa raccolta gratuita Sabbia e Bronzo:
loop `racconto` (la lira di Lauro) per dialoghi e fogli del posto, sei cue per
racconto, posto vuoto, ultima Era e Banco. Dettagli in
`docs/audio_direction.md`; l'ascolto umano resta aperto. Rimossi anche i 30
MP3 legacy demoniaci, mai caricati dal runtime. Direzione approvata; aggiunti
tre strati Ombra che scuriscono arena, sigillo e SPINGI LA SORTE secondo il
rischio del percorso (famiglia del patto, Pressione, debito, Segni).

Proposta preparata per la ripresa: economia e ritmo prima dell'espansione,
con metodo e gate in `docs/support/prossimo_goal_10_ore_2026-10-29.md`.
La preparazione non riattiva l'obiettivo sospeso.

Revisione pre-commit del 29 ottobre: correzioni e perimetro del working tree,
con le decisioni ancora aperte, in
`docs/support/revisione_pre_commit_10_ore_2026-10-29.md`. L'obiettivo delle
dieci ore rimane in pausa; nessun gate umano e' chiuso dal commit.

29 ottobre: PR #541 unita; il lavoro sulle dieci ore e' stato revisionato a
partire dal merge `8a298b3`. Le prove
economiche precedenti il riequilibrio restano storiche e vanno rifatte; stato,
verifiche e gate aperti in `docs/support/sospensione_10_ore_2026-10-29.md`.

28 ottobre 2026: nuovo obiettivo richiesto, una campagna di circa 10 ore,
con revisione di economia, meccaniche, percorso e coerenza delle schermate.
L'espansione e' autorizzata dalla richiesta; i gate Linux e umani non sono
chiusi. Baseline, ipotesi e ordine di lavoro in
`docs/support/campagna_economia_2026-10-28.md`.
Le precedenti indicazioni di attendere CP-03 prima di espandere la campagna
restano requisiti di accettazione, non un divieto sul lavoro ora richiesto.
Prima correzione economica: il premio del bando non annulla il beneficio sul
debito della stessa quietanza; contratto runtime dedicato e confronto degli
stili in `docs/support/campagna_economia_2026-10-28.md`. Il traguardo delle
dieci ore e' ancora aperto: il contenuto esteso, le schermate e la durata
umana non sono ancora completati o accettati.

Primo caso giocabile: `Il posto misurato` collega il racconto del posto vuoto
al conto e alla Pressione. Due vie e rinvio, con registrazione nel profilo e
richiamo in Archivio; specifica e limiti in
`docs/support/campagna_economia_2026-10-28.md`. Il caso non dimostra ancora la
durata o il coinvolgimento della campagna da dieci ore.
Il seguito di ciascuna via racconta la stessa lacuna da due prospettive e
lascia un indizio diverso; le due scene restano una prima espansione locale.
Il confronto giocabile delle tracce consente di annotare la lacuna e conserva
la conclusione; non esaurisce l'indagine ne' certifica la durata del gioco.
Il seguito mostra due reazioni diverse alla traccia, in base alla scelta gia'
fatta; non identifica l'assente e non chiude l'indagine della campagna estesa.
Una nuova scelta permette di lasciare l'annotazione a Dima o pagare la copia per
Nerio, con riscontri e memoria distinti. La copia funge anche da prova per uno
sconto temporaneo sulla polizza; peso economico e interesse restano da valutare
con persone. Un breve scambio della prima arena puo' riprendere la
destinazione scelta; non modifica il rito o il rischio del sigillo.
L'obiettivo e' stato messo in pausa su richiesta il 29 ottobre. La campagna
integrata passa sul candidato con la priorita' dei racconti corretta; la
chiusura audio e' stata corretta e verificata localmente. Stato e prossime attivita' sono in
`docs/support/sospensione_10_ore_2026-10-29.md`; prove e dettagli economici in
`docs/support/campagna_economia_2026-10-28.md`.

26 ottobre 2026, recepiti i cinque commenti su Incasso/Rilancio: giudice unico,
Vessa al banco, carta compatta e lettering coerente entro i supporti.
Consegna locale in `docs/support/verdict_review_2026-10-26.md`; gate invariati.

26 ottobre 2026, recepiti i sette commenti sul Banco: marchio unico, carta
con margini interni, insegna leggibile, dorso in cuoio e lettering consumato.
Consegna locale in `docs/support/banco_review_2026-10-26.md`; gate invariati.

26 ottobre 2026, Banco e Incasso/Rilancio uniformati al Registro nel candidato
locale. Ricevute compatte, Vessa pixel art e oggetti della posta; handoff in
`docs/support/pixel_banco_verdict_2026-10-26.md`. Prossimo gruppo: Dettaglio
Segni e Fascicolo, poi ingresso e consultazione. Gate Linux e umani aperti.

26 ottobre 2026, seguito autorizzato dell'inventario: Patto, Gradinata e Rito
portati nella famiglia pixel art del Registro, con testi nativi e stessi
intenti/flow. Handoff in `docs/support/pixel_rituals_2026-10-26.md`.
Prossimo gruppo visivo: Banco e Incasso/Rilancio. Core Playable Candidate e
gate Linux/umani invariati; nessuna estensione automatica alla pubblicazione.

26 ottobre 2026, richiesta di uniformazione di tutte le schermate: inventario
visivo aggiornato rispetto a Registro e HUD approvati, con catture native e
galleria in `docs/support/ui_coherence_2026-10-26.md`. Primo gruppo da rivedere:
Patto, Gradinata e Rito; poi Banco e Incasso/Rilancio. Questa consegna e un
audit, senza modifiche runtime o chiusura dei gate Linux/umani.

26 ottobre 2026, seguito approvato dall'utente: fascia GDR Insegne dell'arena
integrata nel candidato locale. Dati reattivi, Segni consultabili, stessa
posizione nelle fasi attive, raccordo del Registro e della posta. Handoff
in `docs/support/hud_insegne_2026-10-26.md`; Core Playable Candidate e gate
Linux/umani invariati.

26 ottobre 2026, Registro compatto: rimossi scrollbar e preamboli ripetuti,
con termini completi e font invariato. Fascia GDR proposta come reference
separata, non integrata. File e verifiche nel seguito di
`docs/support/registry_volume_2026-10-26.md`; gate invariati.

26 ottobre 2026, seguito tipografico del Registro: scrittura Fondamento
Regular/Italic, seppia e grana statica leggera sulle pagine e durante la
firma. Font e licenza inclusi nel progetto; verifiche IT/EN/ES e dettagli
nel report `docs/support/registry_volume_2026-10-26.md`. Gate invariati.

26 ottobre 2026, autorizzazione in game: Registro volumetrico e firma a
inchiostro integrati nella schermata reale. Apertura proiettata, contratti
IT/EN/ES nativi, input e movimento ridotto; accettazione immediata del patto
ancora di RunManager. Consegna e verifiche in
`docs/support/registry_volume_2026-10-26.md`. Core Playable Candidate invariato;
prossimo passo: revisione del candidato in gioco e checkpoint Linux.
L'integrazione riguarda il Registro; Patto/Rito/Incasso non sono estesi
automaticamente dal consenso alla reference del libro.

26 ottobre 2026: approvata anche l'animazione volumetrica del Registro come
reference visiva. Preparata la proposta successiva del Patto, ancora da
valutare, in `docs/support/ui_reference_2026-10-25/patto-proposta-2026-10-26.png`;
decisione e limiti in `docs/art_direction.md`. Prosegue l'esplorazione delle
schermate, senza integrazione runtime o chiusura di gate produttivi.
Corretto nella stessa reference il bordo della copertina sinistra durante
l'apertura, eliminando la striscia di carta sporgente segnalata dall'utente.

25 ottobre 2026: approvata la reference UI pixel art teatrale, con Registro
frontale e firma a inchiostro. Corretto il ritaglio del bordo nell'animazione;
reference salvate in `docs/support/ui_reference_2026-10-25/`, decisione e limiti
in `docs/art_direction.md`. Prossimo passo visivo: usare questa base per la
revisione delle altre schermate, senza estendere automaticamente l'approvazione
al runtime. Stage Core Playable Candidate e gate Linux/umani invariati.
Raffinamento successivo: approvato il libro piu' volumetrico nella reference
statica e preparata la relativa animazione, approvata il 26 ottobre, in
`docs/support/ui_reference_2026-10-25/registro-volume.html`.

25 ottobre 2026: il lavoro locale del 22-24 ottobre e' stato portato su un ramo
e unito con `origin/main` (Godot 4.7.2, riequilibrio, audio). Su richiesta
dell'utente e' attiva una prova pixel art sul solo rito di giudizio; regole e
limiti in `docs/art_direction.md`, sezione "Prova pixel art - 25 ottobre 2026".
Prossimo passo: valutazione umana della prova in movimento, poi decisione se
estenderla a banco, gradinata e posta.

24 ottobre 2026, pass successivo all'audit richiesto dall'utente: uniformazione
di ambienti/cast, tipografia, fascia persistente, focus e animazioni; corretti
shake della UI e cancellazione degli effetti in Movimento ridotto.
Mandato e verifiche in `docs/support/art_unification_2026-10-24.md`.
Core Playable Candidate invariato; prossima accettazione: revisione umana del
candidato locale, commit manuale e checkpoint Linux. Nessun gate umano chiuso.

24 ottobre 2026: audit trasversale della direzione artistica sul working tree
locale, incluse le modifiche Incasso/Rilancio del 22 ottobre. Report e prove:
`docs/support/art_audit_2026-10-24.md`. Riprodotti shake dell'intera UI e
interruzione incompleta di Movimento ridotto; raccordo aperto fra cast,
ambienti, tipografia e HUD. Nessun runtime modificato da questo audit.
Prima dell'accettazione audiovisiva: correggere motion/accessibilita', poi
valutare una sequenza artistica comune preservando la scelta recente della
posta. Stage Core Playable Candidate, checkpoint Linux e gate umani invariati.

Motore del 20 ottobre 2026: il progetto passa a Godot 4.7.2 su richiesta di
Marco (`project.godot`, workflow CI, comandi di `docs/testing.md`, script
`.cmd` locali). Gli eseguibili e i template 4.6 non si usano più; i report in
`docs/support/` datati prima di questa data restano evidenze dei comandi 4.6.2
con cui furono prodotti. Export Windows: servono i template 4.7.2.

15 ottobre 2026: pass Manifesto 4-7 gia' integrato nel commit `b81a4fc`.
Verifica locale 720p/1080p con Godot 4.7.2 e renderer reale; corretti tab
dell'Archivio, righe sulle schede, checkbox duplicati e nota ES del banco.
Il driver smoke rilascia l'audio prima di uscire; nessuna regola di run cambia.
Report, prove e limiti: `docs/support/manifesto_visual_review_2026-10-15.md`.
Stage invariato: Core Playable Candidate. Prossimo passo: revisione umana
del candidato, commit manuale e checkpoint Linux; poi le sessioni CP-03.
La baseline tecnica/CI 4.6.2 resta invariata: 4.7.2 e' verificata localmente.
I paragrafi datati successivi conservano la sequenza storica delle consegne.

Pacchetto 3 Manifesto del 9 ottobre 2026: giudizio a due colonne, verbale
compatto e sigillo nativo stabile. Cera e tre incavi restano sul proprio
oggetto; il kit serve tipografia, supporti e comando ausiliario. Invio sui
due Button conserva la rispettiva richiesta, con lock precedente all'emissione.
Evidenze e limiti: `docs/support/manifesto_judgment_2026-10-09.md`.
Prossimo pacchetto di allora: Fascicolo, HUD e dettaglio Segni, poi integrato
con i pacchetti 4-7. Gate Linux e umani aperti.

Pacchetto 2 Manifesto del 9 ottobre 2026: Patto e Gradinata migrati al kit,
tavoletta di lettura con un solo gesto e risposte al margine basso dell'arena.
Conseguenze, tre scambi, lock e intenti restano degli owner esistenti.
Evidenze e limiti: `docs/support/manifesto_pact_crowd_2026-10-09.md`.
Passo successivo di questa consegna: Giudizio e sigillo, implementato sotto
lo stesso stage nel pacchetto 3.

Pacchetto 1 Manifesto del 9 ottobre 2026: Registro, banco e firma migrati
al kit presente, con superfici di lettura e selected distinto da signed.
Evidenze, file e limiti: `docs/support/manifesto_registry_2026-10-09.md`.
Core Playable Candidate invariato; revisione
umana del pass e checkpoint Linux sul candidato committato restano aperti.

Preparazione del 9 ottobre 2026 per le schermate rimanenti:
`docs/support/manifesto_remaining_screens_2026-10-09.md`. Usa il kit gia'
presente nel working tree e divide l'estensione in patch verificabili:
Registro/firma, patto/Gradinata, giudizio, fascicolo/HUD, menu/utility,
Archivio e raccordo narrativo finale. Pacchetti 1, 2 e 3 ora implementati
localmente. Prove visuali/runtime solo IT;
nessuna implementazione aggiunta da questa preparazione, nessun gate chiuso.

10 ottobre 2026 (decisione di Marco: pass UI comune ai giochi): pacchetti
4-7 del Manifesto implementati sul branch `claude/ui-pass` con PR verso main,
su mandato esplicito. Fascicolo/HUD/Segni, menu/impostazioni/crediti,
Archivio e prologo usano il kit; rimossa la scala hover 1.02 del menu;
terminale/Assenza esclusi. Verifica iniziale solo headless verde; merge
successivamente completato in `b81a4fc`, review locale il 15 ottobre. Report:
`docs/support/manifesto_atto_a_stampa_2026-10-10.md`.

9 ottobre 2026: primo nucleo del kit Manifesto implementato e verificato
localmente su main, HEAD di partenza `6f8088a`, working tree inizialmente pulito.
Posta e route del fascicolo condividono lo stesso componente di presentazione;
campionario navigabile in `tools/manifesto_kit_gallery.tscn`.
Consegna: `docs/support/ui_kit_2026-10-09.md`. Prossimo passo visuale:
revisione umana del kit nel campionario e nelle due schermate, poi migrazione
circostanziata di Registro, menu e Archivio usando la stessa libreria.
Core Playable Candidate invariato; checkpoint Linux e gate umani aperti.
I paragrafi datati sotto conservano la sequenza delle consegne precedenti.

Integrazione locale dell'8 ottobre 2026: il pass UI/editoriale `0fe2699` e i
tre commit remoti fino a `2e2ab6b` sono conciliati nel working tree su main.
Lauro, gesta e benchmark conservano le nuove regole; testi e composizione
mantengono il pass locale piu' recente. Evidenze e inventario:
`docs/support/merge_integration_2026-10-08.md`. Stage invariato: Core Playable
Candidate. Prossima azione: revisione e commit manuale del merge in GitHub
Desktop, poi checkpoint Linux sul candidato committato.

Identita' UI scelta: Manifesto del Verdetto, proposta 3 rifinita con azioni
basse e arena aperta. Prima applicazione alla decisione sulla posta:
`docs/support/manifesto_verdict_2026-10-08.md`. Estendere il linguaggio a
Registro, Gradinata, esito, menu e Archivio con composizioni proprie, senza
replicare ovunque la fascia della posta. Verificare la sequenza completa.

Base confermata dall'utente: adattamento con cera piu' spenta, avorio
sporco, nero d'inchiostro e incisioni asciutte; scritte come atti pubblici
del Registro. Prossima azione visuale per Astra: integrare l'adattamento
nella scelta sulla posta, poi raccordare le fasi esistenti con composizioni
proprie. Perimetro e prove in
`docs/support/astra_manifesto_handoff_2026-10-08.md`. Handoff preparato;
adattamento non eseguito da questa patch documentale, nessun gate chiuso.

Avvio circoscritto successivo: nuove catture della sequenza e progetto del
pass su materia, descrizioni e stati della decisione sulla posta in
`docs/support/manifesto_scope_2026-10-08.md`. Implementazione ancora da
eseguire; estensione alle altre fasi separata, nessun gate chiuso.

Implementazione successiva circoscritta a materia e stati della posta,
con raccordo colore dell'impronta nel fascicolo:
`docs/support/manifesto_material_2026-10-08.md`. Per richiesta dell'utente
le prove visuali e runtime di questo pass sono solo IT. EN/ES rinviate;
uniformazione delle altre fasi, accettazione umana e Linux restano aperti.

Prova artistica successiva: sequenza Registro -> sabbia -> sguardo alla
Gradinata -> portico, con geografia condivisa e UI campione disattivabile.
Consegna in `docs/support/spatial_sequence_2026-10-08.md`. Queste immagini
restano reference spaziali: l'utente esclude il loro realismo dal runtime.
Primo campione illustrato integrato nell'arena, con UI reale e confronto
720p/1080p: `docs/support/illustrated_arena_2026-10-08.md`. Prossimo passo:
valutare la mano del campione, poi applicarla a Registro, Gradinata, portico,
cast e superfici, verificandoli in sequenza. Nessuna chiusura di gate.

Banco amministrativo dell'8 ottobre 2026 implementato dopo approvazione dei
concept: gerarchia gameplay, colonna stabile, superfici sobrie e fascicolo
editoriale. Prove: `docs/support/counter_ui_2026-10-08.md`. Prossimo passo:
revisione in gioco della lettura e del carattere visivo, poi checkpoint Linux
sul candidato committato dall'utente. Core Playable Candidate invariato.


Pass editoriale dell'8 ottobre 2026: «La prima copia» riscritta e criterio
esteso alle undici scene, alle cinque presenze e agli scambi patto/gesto;
copy operativa e sei voci d'Archivio riviste, con adattamento IT/EN/ES.
Confronto, perimetro e prove in `docs/support/writing_pass_2026-10-08.md`.
Stage invariato: Core Playable Candidate. Prossimo passo sul contenuto:
lettura umana della sequenza e del filo posto/riga, poi verifica del ritmo
nel playtest. Il pass locale non chiude Content Lock, CP-03 o checkpoint Linux.

Pass locale dell'8 ottobre 2026: verifica del lavoro di ottobre, superfici
UI condivise in pietra lavorata, ritratti di Vessa/Orvo e cast illustrato
nell'Archivio. Il playtest diretto e' stato interrotto dall'utente; la
consegna usa le osservazioni gia' raccolte. Report e gate aperti in
`docs/support/claude_review_2026-10-08.md`. Stage invariato: Core Playable
Candidate. Prossimo passo: revisione umana della patch locale e checkpoint
Linux sul candidato che l'utente committera' manualmente.

Su richiesta successiva, i cinque ritratti sono ora sagome trasparenti
integrate nella pietra, con base sfumata e bordo del dialogo condiviso.
La verifica aggiunta riguarda solo composizione e contratti UI.

Rework di prodotto del 6 ottobre 2026, richiesto dall'utente: direzione unica
in `docs/direction.md`, audit e piano in
`docs/support/rework_audit_2026-10-06.md`. Primo pacchetto implementato:
lessico IT/EN/ES, Gloria e arena nel rail, tavola del Registro a tre livelli,
fascicolo con posta e patti per titolo, citazione del precedente Felix
Gallicus nei Silenzi. Nessuna regola, soglia o probabilita' cambiata; il
ritmo della campagna e la durata restano gate umani.

Arena attiva, 6 ottobre 2026, dopo il playtest "troppo passivo": il sigillo si
colpisce a rischio colpo per colpo, un Segno puo' salvare un sigillo una volta
per percorso, le attese sono piu' corte e i gesti hanno impatto. Il gesto e'
diventato tre scambi con la gradinata, che mostra cosa sta per fare, e il
favore della folla e' visibile e pesa su sigillo e quietanza. Diagnosi, scelta
e simulazioni in `docs/support/arena_attiva_2026-10-06.md`. Prossimo passo:
playtest umano su lettura degli scambi, peso del favore e ritmo dell'arena.
Economia di fondo, 7 ottobre 2026: i Denari di Vessa passano da un percorso
all'altro, premiano quietanza e trionfi, puniscono rivolte e cadute, e si
spendono al banco prima di aprire il Registro.

Racconti, 7 ottobre 2026 (otto con il bando): cinque scene illustrate in piu' (conto di Vessa,
sabbia, richiamo, posti in vendita, riga che resta) fra la prima copia e la
meta' della campagna, e dodici nuove voci dell'arena; canone in
`docs/canon/LORE_UNIFIED.md`, copy in `docs/content_bible.md`. Pannelli e libro
del Registro conservano offset rispetto agli anchor centrali; il successivo
pass banco definisce il campo sinistro (UI_CANON, Motion Contract).

Bando, scala e catena, 7 ottobre 2026 ("Perche' scommettere? Perche'
continuare?"): ogni percorso ha un bando di Gloria da chiudere entro un'arena,
la scala dei bandi paga i dieci racconti (quattro sul posto vuoto) e tre pagine di
patti, i sigilli retti di fila moltiplicano la posta. Canone in
`docs/canon/MECHANICS_UNIFIED.md`, numeri in `docs/support/motivazione_2026-10-07.md`.

Lauro il cantastorie, 7 ottobre 2026 ("Aggiungiamo un personaggio? Un
cantastorie, colui che racconta le gesta degli eroi"): uno storno della
gradinata canta in fondo al fascicolo la gesta del percorso e ricorda la gesta
piu' alta; due racconti suoi aprono la scala dei bandi e il filo del posto
vuoto. Scheda, prove e prompt del ritratto in
`docs/support/cantastorie_2026-10-07.md`.

Consegna precedente: tre scene illustrate, art di Nerio/Rugo/Dima e Registro
come terminale rituale impersonale. Specifica e prove in `docs/support/illustrated_dialogues_2026-09-12.md`.

Integrazione richiesta: tre Gufi, il gallo Rugo e la gallina Dima, dialoghi
brevi nel rito e schede nell'Archivio. Pacchetto e prove locali in
`docs/support/arena_cast_2026-09-12.md`; nessuna nuova fase o schema save.

Aggiornato il 12 settembre 2026. Astra e' il modello di sviluppo di riferimento;
questa consegna locale non chiude gate umani o Linux del gioco e della release.

Consegna corrente: **Campaign Coherence & Pre-Human Completion Pass**, richiesta
esplicitamente dall'utente oltre ai freeze storici. Spine percorsa tramite UI
reale fino all'Assenza, quattro checkpoint, identita' di chiusura coerente,
Archivio leggibile, ramp sonora e congedo terminale. Report e limiti in
questa consegna includono la correzione dell'epilogo: arena vuota, senza
esseri umani, coerente con la precisazione dell'utente. Dettagli in
`docs/support/campaign_completion_2026-09-12.md`. Prossimo passo sul prodotto:
checkpoint Linux del candidato committato manualmente e sessioni umane sulla
build consegnata; nessuna nuova espansione runtime necessaria a questo pass.

- Stage completato: **Foundation Reset**.
- Stage completato: **Object-First Interaction Pass**.
- Stage attivo: **Core Playable Candidate**.
- Loop rituale: operativo e coperto da smoke.
- Campagna: spine tecnica implementata localmente nella bonifica; durata,
  anti-farming e messa in scena completa ancora da validare.
- Pacchetto chiuso: **CP-01 - stabilita' e leggibilita' del loop esistente**.
- Pacchetto tecnico chiuso: **CP-02 - accessibilita', save ed export interno**.
- Pacchetto successivo: **CP-03 - validazione interna**, non autorizzato dal
  signoff tecnico e vincolato a tre sessioni umane con decisione go/no-go.
- Signoff CP-01: run lean Linux `32594244882` verde sul commit `047ed67`.
- CP-02: signoff tecnico chiuso sul commit `51eba5b`. La run lean Linux
  `33250711786` e la full `33250720906` hanno i tre job verdi; la full ha
  prodotto esattamente 289/289 PNG entro 600 secondi. Export e manifest
  commit-specifici sono in `artifacts/exports/cp02/51eba5b/`.
- Vincoli invariati: `RunManager` flow authority, `GameEvents` bus, UI reattiva.
- Verifica canonica: OF-07, OF-08 e OF-09 chiusi dal checkpoint Linux
  `32152390171`; OF-10, OF-11 e lo stage Object-First chiusi dalla run lean
  `32238429965` sul commit `8449766`.
- Runtime Windows: bonifica e revisione menu verificate localmente con profili
  isolati; i crash pre-bootstrap precedenti restano evidenza storica.
- Consegna precedente (8 settembre): coerenza UI/audio, ripresa del patto e prologo.
  17 raster e 31 audio originali riutilizzati; playbook di 55 passi e
  regressione AV di 66 condizioni, inclusi ingresso e ripresa reali.
  Report: `docs/support/consistency_fix_2026-09-08.md`; manifest ed EXE in
  `artifacts/exports/consistency_fix_2026-09-08/`. Il pass AV precedente resta
  documentato in `docs/support/av_pass_2026-09-06.md`.
- Cache fredda Windows nel pass precedente: un crash del motore, seguito da due import puliti
  riusciti senza workaround. Causa non isolata: anomalia aperta nel report AV.
- Questo candidato richiede nuovo checkpoint Linux e prove umane; non eredita
  il signoff CP-02. Il prodotto resta `DEVELOPMENT`.
- Steam: partner/AppID, stato store, review, data e prezzo non verificati.
  La preparazione documentale puo' procedere; non equivale a pubblicazione.

## Pass audiovisivo autorizzato del 6 settembre 2026

L'utente ha approvato le correzioni dell'audit e il prologo di otto secondi.
Il pacchetto locale corregge ritorno dal Silenzio, Cicatrici, score collegato
al payload effettivo, utility e testo IT/EN/ES. La prova AV include ingresso
reale, ripresa e controllo dei brani; report e consegna verificata in
`docs/support/consistency_fix_2026-09-08.md`. L'audit precedente rimane in
`docs/support/screen_audit_2026-09-08.md`. Nessun signoff umano o Linux viene
chiuso dal solo lavoro locale. Prossimo passo: checkpoint Linux del candidato
che l'utente committera', poi CP-03 con ascolto e comprensione del prologo.

L'utente richiede esplicitamente VFX/animazioni ImageGen, nuova soundtrack e
SFX, poi verifica runtime/CI e ottimizzazione non opprimente. Il pacchetto
integra i nuovi asset oltre al freeze operativo precedente, senza dichiarare
chiusi CP-03, durata, Content Lock o Audiovisual Lock. Comprende 17 raster,
31 asset audio originali, micro-sequenze piu' brevi e contratti AV nella CI.
Prove e limiti del candidato sono raccolti in `docs/support/av_pass_2026-09-06.md`.

## Protocollo di consegna compatto

Il lavoro procede in pacchetti verticali da uno a tre giorni. I pacchetti non
sono versioni di prodotto e non sostituiscono i gate degli stage.

Regole:

- un solo pacchetto runtime puo' essere attivo;
- una CI rossa di checkpoint o attivata da un percorso ad alto rischio blocca
  il pacchetto successivo;
- ogni pacchetto dichiara stage, comportamento, owner, contratti, test ed
  evidenze;
- UI, copy IT/EN/ES, feedback, focus, reduced motion e documentazione entrano
  nello stesso pacchetto quando pertinenti;
- asset e contenuti possono essere preparati in parallelo solo senza cambiare
  flow, dati o superfici runtime non ancora aperte;
- un helper condiviso nasce solo con almeno due consumer immediati;
- nessun gate e' chiuso senza prova Linux, visuale, audio o manuale richiesta;
- tra checkpoint una feature puo' diventare `implementata, in attesa di
  signoff cumulativo` dopo le verifiche locali mirate, liberando il pacchetto
  runtime successivo senza dichiarare una chiusura formale.

### Cadenza CI a checkpoint

La suite automatica lean non viene eseguita per ogni singola feature. Il marker
resta su `OF-11` fino al prossimo checkpoint programmato, `CP-03`.

- per feature: contratto specifico, import Godot quando pertinente, controllo
  visuale/audio rappresentativo, docs refs, mojibake e diff check;
- per checkpoint: `static_contracts`, `runtime_routes` con le quattro route e
  `CORE_CONTINUITY` in un solo runner, e `visual_stage` limitato allo stage
  corrente;
- per eccezione ad alto rischio: la suite lean parte subito se
  cambiano `RunManager`, `GameEvents`, save, contratti/run systems,
  `project.godot` o il codice/configurazione del workflow CI (non la sola
  documentazione del metodo di sviluppo);
- `workflow_dispatch` espone `lean` e `full`; il profilo completo resta
  manuale per `CP-03`, `CS-04`, Content Lock, Audiovisual Lock, Release Lock e
  per ogni modifica ad autorita' o save;
- un'eccezione ad alto rischio non sposta i checkpoint programmati.

Ordine dei pacchetti:

| ID | Stage | Deliverable |
| --- | --- | --- |
| `FR-01` | Foundation Reset | smoke deterministici e matrice Linux verde |
| `OF-01..03` | Object-First | quietanza, marchio, seconda incisione |
| `OF-04..11` | Object-First | soglia, Registro, promessa, firma, patto, gesto, sigillo, fascicolo |
| `CP-01..03` | Core Playable Candidate | stabilita', export interno e playtest go/no-go |
| `CS-01..04` | Campaign Spine | firma, Silenzi, Ere, Assenza e campagna accelerata |
| `CR-01..03` | Content & Readability | feedback, Archivio, matrice contenuti e Content Lock |
| `AV-01..05` | Audiovisual Lock | Media Vertical Slice, VFX, audio, musica e cinematiche |
| `RL-01..03` | Release Lock | accessibilita', export, campagne candidate |

### Pacchetto chiuso: FR-01

- Comportamento: rendere ripetibili i sei smoke senza derivare il seed
  dall'orologio.
- Owner: tooling CI; `RunManager` conserva flow e outcome authority.
- Contratti: ritual loop e validatore smoke.
- Implementazione: seed canonico iniettato dal runner, consumato solo in smoke
  mode e registrato nel log.
- Prove locali: validator, ritual-loop contract, runtime invariants, phase
  ownership, import Godot e mojibake verdi.
- Evidenza Linux 1: commit `92b97a1`, sei scenari verdi nella
  [matrice main](https://github.com/Faratas410/Gallicus-2.0/actions/runs/28535038016).
- Evidenza Linux 2: commit `ea03757`, sei scenari verdi nella
  [matrice PR](https://github.com/Faratas410/Gallicus-2.0/actions/runs/28617462882).
- Gate chiuso: 2026-07-02, due matrici canoniche consecutive verdi.

### Pacchetto chiuso: OF-01

- Comportamento: rappresentare l'incasso con la quietanza object-first.
- Owner: `RunManager` per flow e outcome; UI reattiva per presentazione e
  invio dell'intento `request_pyl_cashout`.
- Contratti: ritual loop, object grammar e brief quietanza esistenti.
- Vincoli: nessun nuovo manager, phase enum, payload o calcolo UI.
- Implementazione: texture unica, quattro stati Godot, copy
  IT/EN/ES, stato taken immediato e cue `registry_receipt_take`.
- Prove locali: static suite e import Godot verdi; `ROUTE_CASHOUT` ha prodotto
  un pass verde e due retry diagnostici fermati dal crash nativo Windows prima
  di `SMOKE:BOOT_OK`.
- Evidenza Linux: commit `c0f8254`, sei scenari verdi nella
  [matrice PR #535](https://github.com/Faratas410/Gallicus-2.0/actions/runs/28846986069).
- Evidenza visuale: artifact `of_01_receipt_visual_qa`, 18 catture
  viewport-only IT/EN/ES per normal, focus e disabled a 1280x720 e 1920x1080,
  digest `sha256:30a8872ec6b005b460c0ca111365234b843a3a96a7855e6e555ea59e622d2704`.
- Gate chiuso: 2026-07-07, PR #535 verde prima del merge.

### Pacchetto chiuso: OF-02

- Comportamento: trasformare il marchio in oggetto gameplay leggibile.
- Owner: `RunManager` per flow e outcome; UI reattiva per presentazione e
  invio degli intenti esistenti.
- Contratti: ritual loop, object grammar e brief object-first.
- Vincoli: nessun nuovo manager, phase enum, payload o calcolo UI.
- Implementazione: ferro-timbro object-first, copy IT/EN/ES
  `RICEVI IL MARCHIO`, stato registered immediato, cue
  `registry_condemnation_mark`.
- Prove locali: static suite, i18n, contract OF-01/OF-02,
  path/import e import Godot verdi; `ROUTE_CONDANNA` diagnostico Windows
  fermato da crash nativo prima di `SMOKE:BOOT_OK`.
- Evidenza Linux: commit `58be872`, sei scenari verdi nella
  [matrice PR #536](https://github.com/Faratas410/Gallicus-2.0/actions/runs/29003421266).
- Evidenza visuale: artifact `object_first_pyl_visual_qa`, 36 catture
  viewport-only, 18 quietanza e 18 marchio, IT/EN/ES per normal, focus e
  disabled/registered a 1280x720 e 1920x1080, digest
  `sha256:08a211c831a5c42e314d5d38201d9f8ad9a657f38394c979138ce383280cec1d`.
- Gate chiuso: 2026-07-09, PR #536 verde prima del merge.

### Pacchetto chiuso: OF-03

- Comportamento: trasformare la seconda incisione in gesto object-first
  leggibile senza cambiare flow, payload, reward, save o autorita'.
- Owner: `RunManager` per flow e outcome; UI reattiva per presentazione e
  invio dell'intento esistente.
- Contratti: ritual loop, object grammar e naming object-first.
- Vincoli: nessun nuovo manager, phase enum, payload, campo save o calcolo UI.
- Implementazione locale: tavoletta di cera object-first con cinque stati
  Godot, CTA canonica `RADDOPPIA`, stato sealed sincrono e cue
  `registry_second_incision`; intento `request_pyl_double` invariato.
- Prove locali: playbook statico completo e import Godot 4.6.2 verdi.
  `ROUTE_DOUBLE` e visual QA Windows restano diagnostici e si fermano sul
  crash nativo noto prima di `SMOKE:BOOT_OK`, senza parser error o missing
  resource.
- Evidenza Linux: commit `66fbdfb`, sei scenari e visual QA verdi nella
  [matrice PR #536](https://github.com/Faratas410/Gallicus-2.0/actions/runs/29122736504).
- Evidenza visuale: artifact `object_first_pyl_visual_qa`, 61 catture
  viewport-only: 18 quietanze, 18 marchi, 24 incisioni e schermata generale
  Push Your Luck. La matrice OF-03 copre IT/EN/ES, normal, focus, disabled e
  sealed a 1280x720 e 1920x1080; digest
  `sha256:ee1193ef9802f650b4e8bc41dcf819ef6dd2079ce31e6f19623bf0a0969164ab`.
- Gate chiuso: 2026-07-11, PR #536 verde e mergiata in `main`.

### Pacchetto chiuso: OF-04

- Comportamento: trasformare l'ingresso della campagna nella soglia
  object-first dell'arena, mantenendo il CTA `ENTRA NELL'ARENA` e il flow
  esistente.
- Owner: `RunManager` per avvio e transizione; menu reattivo per
  presentazione e invio dell'intento `request_new_run`.
- Contratti: object grammar, menu canonico, art direction e layout.
- Vincoli: nessun nuovo segnale, payload, campo save, manager o calcolo UI.
- Implementazione locale: soglia 5:2 in basalto, bronzo e sabbia con stati
  stabili normal, focus, pressed, crossed e disabled; CTA IT/EN/ES e brand
  Gallicus preservati; cue `arena_threshold_cross` e intento
  `request_new_run` invariato.
- Prove locali: playbook statico e import Godot 4.6.2 verdi; visual QA verde
  con 24 catture viewport-only IT/EN/ES a 1280x720 e 1920x1080. Lo smoke
  `BET_PRESENT` Windows resta diagnostico e ha riprodotto il crash nativo
  noto prima di `SMOKE:BOOT_OK` (`NATIVE_CRASH_BEFORE_BOOTSTRAP`).
- Evidenza Linux: commit `d14013f`, sei smoke e visual QA verdi nella
  [run 29211497525](https://github.com/Faratas410/Gallicus-2.0/actions/runs/29211497525).
- Evidenza visuale: artifact `object_first_visual_qa`, 85 catture viewport-only:
  24 soglie, 18 quietanze, 18 marchi, 24 incisioni e schermata generale Push
  Your Luck. La matrice OF-04 copre IT/EN/ES, normal, focus, disabled e crossed
  a 1280x720 e 1920x1080; digest
  `sha256:8ebb1d87621a2fa8a5513ef258a77cc09c9f3c7573c7e0ad5fd184abf1bfddab`.
- Gate chiuso: 2026-07-13, sette job verdi su `main` e artifact ispezionato.

### Pacchetto chiuso: OF-05

- Comportamento: trasformare apertura e consultazione delle offerte nella
  tavola object-first del Registro, mantenendo flow e selezione esistenti.
- Owner: `RunManager` per flow e dati delle offerte; UI reattiva per apertura,
  presentazione e invio degli intenti gia' esistenti.
- Contratti: object grammar, ritual loop, UI canon e localizzazione IT/EN/ES.
- Vincoli: nessun nuovo segnale, payload, campo save, manager o calcolo UI.
- Implementazione locale: tavola 3:2 chiusa/aperta in basalto, bronzo,
  calcare e cera, stati closed normal/focus/pressed/disabled e open, CTA
  `APRI IL REGISTRO` localizzata e cue `registry_table_open`. L'apertura resta
  presentazione UI-only; `request_place_bet` e le offerte sono invariati.
- Prove locali: playbook statico completo, i18n, motion, contratti object-first
  e import Godot 4.6.2 verdi. La matrice visuale locale produce 24 catture
  Registro IT/EN/ES, closed normal/focus/disabled e open a 1280x720 e
  1920x1080, tutte con dimensioni e layout verificati. `BET_PRESENT` Windows
  resta diagnostico e riproduce il crash nativo noto prima di
  `SMOKE:BOOT_OK` (`NATIVE_CRASH_BEFORE_BOOTSTRAP`, exit `0xC0000005`).
- Evidenza Linux: commit `b7d9e4b`, sei smoke e visual QA verdi nella
  [run 29291362204](https://github.com/Faratas410/Gallicus-2.0/actions/runs/29291362204).
- Evidenza visuale: artifact `object_first_visual_qa`, 111 catture
  viewport-only: 24 soglie, 24 tavole del Registro, 18 quietanze, 18 marchi,
  24 incisioni e tre schermate generali. Le 24 catture Registro coprono
  IT/EN/ES, closed normal/focus/disabled e open a 1280x720 e 1920x1080;
  artifact ispezionato e senza overflow distruttivi. Digest
  `sha256:142fffe8e158032b5d57e0702e964c2a3350a5cefc7ea36d280593e28d38443c`.
- Gate chiuso: 2026-07-15, sette job verdi su `main` e artifact ispezionato.

### Pacchetto chiuso: OF-06

- Comportamento: trasformare scelta e firma della promessa in un gesto su un
  cartiglio di cera integrato nelle due foglie del Registro.
- Owner: `RunManager` conserva selezione, flow e registrazione del patto; la UI
  mostra gli stati e invia l'intento esistente `request_place_bet`.
- Contratti: object grammar, ritual loop, UI canon, localizzazione IT/EN/ES e
  cadenza CI a checkpoint.
- Vincoli: nessun nuovo segnale, payload, campo save, manager, transizione o
  calcolo gameplay.
- Implementazione locale: coppia RGBA 4:1 blank/signed a silhouette identica,
  stati normal/focus/pressed/selected/signed/disabled a geometria stabile,
  CTA `FIRMA`/`SIGN`/`FIRMAR` e cue `registry_promise_sign`. Lo stato signed
  precede decision lock, cue ed emissione invariata di `request_place_bet`;
  non esiste `await` nel gesto.
- Prove locali: playbook statico completo, contratto checkpoint, import Godot
  4.6.2 e visual QA verdi. La matrice produce 30 catture OF-06 IT/EN/ES per
  normal, focus, selected, signed e disabled a 1280x720 e 1920x1080,
  ispezionate senza overflow o variazioni di geometria. `BET_PRESENT` Windows
  resta diagnostico e riproduce il crash nativo noto prima di
  `SMOKE:BOOT_OK` (`NATIVE_CRASH_BEFORE_BOOTSTRAP`, exit `124`).
- Evidenza Linux: commit `d115c60`, job `static_contracts`, sei smoke e visual
  QA verdi nella
  [run 29531241698](https://github.com/Faratas410/Gallicus-2.0/actions/runs/29531241698).
- Evidenza visuale: artifact `object_first_visual_qa`, 141 catture
  viewport-only: 24 soglie, 24 tavole del Registro, 30 promesse/firme,
  18 quietanze, 18 marchi, 24 incisioni e tre schermate generali. Le 30
  catture `03_promise_*` coprono IT/EN/ES, normal, focus, selected, signed e
  disabled a 1280x720 e 1920x1080; artifact ispezionato senza overflow
  distruttivi o variazioni di geometria. Digest
  `sha256:01e5b2be8d15b73831fd6f42a0d01b4fd4bd6a93cdfd267b83c6ef6554999f01`.
- Gate chiuso: 2026-07-16, otto job verdi su `main` e artifact ispezionato.

### Pacchetto chiuso: OF-07

- Comportamento: trasformare `MOSTRA IL PATTO` in una tavoletta sigillata di
  basalto, bronzo e cera che rende leggibile la convalida del patto.
- Owner: `RunManager` conserva flow e avanzamento rituale; la UI presenta gli
  stati ed emette l'intento invariato `request_ritual_advance("pact")`.
- Contratti: object grammar, ritual loop, UI canon, localizzazione IT/EN/ES e
  contratto object-first OF-07.
- Vincoli: nessun nuovo segnale, payload, campo save, manager, transizione o
  calcolo gameplay; il marker checkpoint resta `OF-09` fino al prossimo
  checkpoint programmato.
- Implementazione locale: tavoletta RGBA 5:2 senza testo, stati
  normal/focus/pressed/validated/disabled a geometria stabile, CTA
  `MOSTRA IL PATTO`/`SHOW THE PACT`/`MUESTRA EL PACTO` e cue
  `registry_pact_validate`. Lo stato validated precede decision lock, cue ed
  emissione dell'intento; non esiste `await` nel gesto.
- Correzione proporzioni e copy: controllo `320x128` nel pannello `660x390`,
  StyleBoxTexture senza margini nine-slice, soggetto all'89,1% della larghezza
  e all'82,8% dell'altezza del canvas. Titolo, corpo, CTA, `SEGNI` e stato del
  Registro sono localizzati integralmente in IT/EN/ES.
- Prove locali: contratto OF-07, import e runtime Godot 4.6.2, i18n, path,
  docs refs, mojibake e diff check verdi. Il WAV e' mono PCM16 44,1 kHz,
  dura 0,68 s e raggiunge al massimo -3 dBFS. Il selettore locale
  `--section=pact_tablet` produce 24 catture `04_pact_*` IT/EN/ES per normal,
  focus, validated e disabled a 1280x720 e 1920x1080; matrice ispezionata
  senza overflow o variazioni di geometria.
- Stato: chiuso dal checkpoint cumulativo OF-09 il 2026-08-18, run Linux
  `32152390171`, commit `3f1fd3b` e artifact ispezionato.

### Pacchetto chiuso: OF-08

- Comportamento: trasformare la scelta intermedia nel gesto pubblico davanti
  alla gradinata previsto dal rituale object-first.
- Owner: `RunManager` conserva flow, scelta e conseguenze; la UI resta
  presentazionale e invia soltanto gli intenti esistenti.
- Implementazione locale: tessere RGBA gemelle 3:2 `placa` e `provoca`, con
  silhouette coincidenti al 99,88%, controlli `336x224`, pannello `764x430` e
  stati normal/focus/pressed/selected/disabled senza scala. CTA, Pressione,
  registrazione e otto messaggi dinamici sono completi in IT/EN/ES.
- Runtime: selected precede il decision lock; i cue dedicati
  `arena_gesture_placa`/`arena_gesture_provoca` precedono gli intenti invariati
  `request_mid_choice_select(0/1)`. Doppia attivazione, emissione fallita e
  watchdog sono gestiti localmente senza `await` o calcolo gameplay.
- Prove locali: contratti OF-07/OF-08, import Godot 4.6.2, i18n, motion,
  ritual-loop, path, docs refs, mojibake e diff check verdi. I WAV durano 0,68
  s e 0,76 s, mono PCM16 44,1 kHz, con picco non superiore a -3 dBFS.
- Evidenza visuale: 24 catture `04_pact_*` e 36 catture `05_gesture_*`,
  IT/EN/ES a 1280x720 e 1920x1080, generate con i selettori locali e
  ispezionate senza overflow, fallback italiano, deformazioni o variazioni di
  geometria. Stato chiuso dal checkpoint cumulativo OF-09 il 2026-08-18, run
  Linux `32152390171`, commit `3f1fd3b` e artifact ispezionato.

### Pacchetto chiuso: OF-09

- Comportamento: trasformare il colpo sul sigillo nel gesto object-first della
  sequenza rituale: il sigillo su pietra riceve tre colpi e si chiude prima
  dell'avanzamento.
- Owner: `RunManager` conserva flow e giudizio; la UI mostra stati e invia
  soltanto l'intento invariato `request_ritual_advance("resolve")`.
- Implementazione locale: sigillo RGBA 5:2 in basalto, bronzo e cera rossa,
  stati normal/focus/pressed/strike_1/strike_2/resolved/disabled a geometria
  stabile, controllo `360x144`, CTA `COLPISCI` e cue
  `registry_judgment_seal_strike`/`registry_judgment_seal_resolve`.
- Checkpoint: OF-09 aggiorna il marker a `OF-09` e richiede job statico, sei
  smoke Linux e visual QA cumulativo prima di chiudere OF-07, OF-08 e OF-09.
- Nota correttiva: la run Linux `29571887908` su commit `5cc5f8d` ha lasciato
  verdi job statico e sei smoke; il solo rosso era `visual_qa_object_first`,
  causato dal capture cumulativo rimasto agganciato al vecchio
  `Btn_RESOLUTION_NEXT` dopo i tre colpi. La patch locale aggiorna soltanto il
  tool visuale e il contratto OF-09: dopo `Btn_RESOLUTION_STRIKE` attende
  direttamente `Phase_PUSH_YOUR_LUCK`.
- Verifica del fix: la run Linux `29900307187` su commit `1449506` ha lasciato
  verdi job statico e sei smoke e ha completato tutte le catture fino a
  `VISUAL_QA:OK`. Il conteggio CI della matrice patto includeva pero' anche
  `04_pact_signed.png`, ottenendo 25 file invece delle 24 varianti localizzate.
  La patch locale restringe `PACT_COUNT` a `04_pact_??_*.png` e aggiorna il
  contratto checkpoint senza cambiare capture, runtime o criteri del gate.
- Ispezione artifact: le catture EN/ES del sigillo mostravano in italiano la
  riga contestuale deterministica `Il gesto pesa poco. La folla resta ferma.`.
  Un capture locale con seed diverso ha confermato lo stesso fallback su una
  seconda variante. La patch locale traduce le righe al confine UI, completa
  nelle tre lingue l'intero pool `GESTURE_CHOSEN` (12 righe base e tre harsh)
  e lo rende obbligatorio nel contratto OF-09; flow e payload restano invariati.
- Vincoli: preservare flow, segnali, payload, save e autorita' di `RunManager`;
  nessun `await` o calcolo gameplay nel gesto.
- Gate chiuso: run Linux `32152390171` sul commit `3f1fd3b`, con
  `static_contracts`, sei smoke e `visual_qa_object_first` verdi. L'artifact
  `object_first_visual_qa` contiene 235 file, incluse 30 catture
  `06_judgment_*`, `06_resolve_ritual.png`, `07_push_your_luck.png`, 18
  quietanze, 18 marchi, 24 incisioni e `08_end_run.png`; digest
  `sha256:208f8b14eeb855df405455e0e8e7ab925db1b0b45e02aa8b950a9489a872ca03`.
- Cleanup dell'evidenza: l'ispezione ha rilevato un recentring tardivo del solo
  capture headless nel passaggio 1920x1080 -> 1280x720. Il tool e il contratto
  OF-09 sono corretti localmente; la matrice mirata IT/EN/ES e' centrata e
  leggibile e verra' riassorbita dal checkpoint cumulativo OF-11.

### Pacchetto chiuso: OF-10

- Comportamento: `END_RUN` e' un fascicolo fisico `1120x640` con stati open,
  updated e closed; le route sono linguette fisse `304x64`.
- Mapping: `meta.register_final` sceglie esclusivamente updated/closed;
  `meta.next_bet_enabled` resta l'unico owner della route successiva.
- Runtime: guardia, selected, lock, cue, intento invariato e watchdog, senza
  `await`, calcolo gameplay o accesso diretto a `RunManager`.
- Asset: tre dossier RGBA 7:4 e una linguetta RGBA 5:1, generati built-in e
  validati con silhouette stabile; cue procedurali update/close/route.
- Localizzazione: report finale, messaggi del Registro, titoli condanna,
  ultima voce e route sono tradotti al confine UI in IT/EN/ES.
- Prove locali: contratto OF-10 verde, import Godot 4.6.2 verde e 36 catture
  mirate `08_dossier_*` verdi; proporzioni, safe area, contrasto, wrapping e
  CTA verificati a 1280x720 e 1920x1080.
- Gate chiuso: run lean Linux `32238429965` sul commit `8449766`, con
  `static_contracts`, `runtime_routes` e `visual_stage` verdi. L'artifact
  `visual_qa_evidence` contiene esattamente 36 catture dossier IT/EN/ES alle
  due risoluzioni; digest
  `sha256:839f8d3e20e302037a78d432f1a007ecf634d69233869db2333cbc8786cc5adb`.

### Checkpoint chiuso: OF-11

- Il marker full-suite e' `OF-11`; il playbook include tutti i contratti
  Object-First e il consolidamento dello stage.
- La run `32158939715` ha prodotto e superato il QA cumulativo da 271 catture,
  digest `sha256:f44f7922cd1389d6c71ec48e382413423c6bde31f3d04107c7230260de6b2156`,
  ma quattro runner sono stati cancellati durante `apt-get update` prima di
  raggiungere Godot; non costituisce quindi signoff complessivo.
- Il gate lean usa tre job: playbook statico unico, quattro route nello
  stesso runner e 36 catture dossier stage-only. Il profilo `full` conserva
  la matrice storica da 271 immagini per uso manuale.
- Signoff: run Linux `32238429965` sul commit `8449766`; i tre job sono verdi,
  le quattro route riportano `status: ok` e l'artifact visuale e' stato
  contato e ispezionato in IT/EN/ES a 1280x720 e 1920x1080. Il digest dei log
  route e' `sha256:0da51ab069e3cee7a5be9e3a4ac499dcd167b0566c1c9dc3003bc010dbab7d0b`.
- OF-10, OF-11 e lo stage Object-First Interaction Pass sono formalmente
  chiusi; il pacchetto attivo diventa `CP-01`.

## 1. Foundation Reset

Status: **COMPLETE**.

Obiettivo: sostituire il framing di milestone intermedie con un sistema
documentale e tecnico orientato alla release finale.

Deliverable:

- documentation OS 1.0;
- roadmap unica e documenti di dominio coerenti;
- rimozione dei pacchetti milestone obsoleti;
- contratti e scenari CI con nomi semantici;
- stato reale del prodotto documentato.

Gate:

- riferimenti docs validi;
- static suite verde;
- Godot import verde;
- smoke `BET_PRESENT`, `FULL_RUN` e route principali verdi;
- nessun riferimento attivo alle milestone eliminate.

## 2. Object-First Interaction Pass

Dipendenza: Foundation Reset.

Status: **COMPLETE**.

Obiettivo: rendere ogni azione gameplay un gesto su un oggetto leggibile.

Ordine:

1. soglia dell'arena;
2. apertura e consultazione del Registro;
3. scelta e firma della promessa;
4. tavoletta del patto;
5. gesto davanti alla gradinata;
6. colpo sul sigillo;
7. quietanza, marchio e seconda incisione;
8. chiusura del fascicolo.

Deliverable:

- scheda object-first compilata per ogni azione;
- presentazione, copy, VFX e SFX associati;
- stessi intenti e segnali esistenti;
- utility UI mantenuta convenzionale e accessibile.

Gate:

- ogni azione compila la formula object-first;
- screenshot delle schermate critiche a 1280x720 e 1920x1080;
- nessuna regressione ai contratti del ritual loop;
- un tester identifica oggetto, gesto e conseguenza senza spiegazione.

## 3. Core Playable Candidate

Dipendenza: checkpoint Object-First `OF-11` chiuso.

Status: **CP-02 TECHNICAL SIGNOFF CLOSED; CP-03 LOCKED**.

Obiettivo: produrre una build interna completa, leggibile ed esportabile del
loop attuale prima di riaprire nuovi sistemi della campagna. Non e' una release
intermedia e non modifica la Definition of Done di Gallicus 1.0.

Ordine:

1. `CP-01` playbook completo, tre run consecutive, quattro route
   push-your-luck e tre linguette del fascicolo; correggere soltanto problemi
   Critical o Important di stabilita' e leggibilita';
2. `CP-02` save/continue, settings, IT/EN/ES, input, reduced motion ed export
   Windows x64 da profilo pulito, con volume SFX persistente e migrazione;
3. `CP-03` build interna e tre sessioni da 20-30 minuti con mouse, tastiera,
   due risoluzioni e audit IT/EN/ES; decisione go/no-go sulla campagna.

Vincoli:

- fino a CP-03 sono congelati nuovi sistemi di memoria, convergenza, Ere,
  Silenzi, cinematiche ed espansione contenuti;
- sono ammessi soltanto fix necessari a completare e rendere affidabile il
  loop gia' esistente;
- cambi di ownership, `GameEvents`, shape payload o schema save sono ammessi
  solo per blocker provati e richiedono il profilo CI `full` manuale; fix
  interni a `RunManager` che preservano questi contratti usano il gate lean.

Blocker tecnici registrati all'apertura e chiusi dal signoff CP-02:

- nessun `export_presets.cfg` Windows x64;
- reduced motion assente;
- volume SFX non regolabile.

Gate umano residuo, fuori dal signoff CP-02:

- nessun playtest corrente registrato; CP-03 richiede tre sessioni e una
  decisione go/no-go esplicita prima di qualunque lavoro di campagna.

Gate:

- menu, nuova run, continue e rituale completo fino al fascicolo;
- quattro route push-your-luck e tre route del fascicolo affidabili;
- settings, mouse, tastiera e reduced motion verificati;
- IT/EN/ES leggibili a 1280x720 e 1920x1080;
- export Windows avviabile fuori dall'editor da profilo pulito;
- nessun fatal error, soft lock, save corrotto, asset mancante o fallback.
- zero issue Critical e nessuna issue Important irrisolta al gate `CP-03`.

### Pacchetto chiuso: CP-01

- Comportamento: stabilizzare il loop esistente e verificare nello stesso
  processo tre run consecutive, le quattro route push-your-luck e le tre
  linguette finali.
- Owner: `RunManager` conserva flow e outcome; `GameEvents` resta il bus; la
  UI resta reattiva.
- Implementazione: il playbook canonico include tutti i contratti statici;
  `CORE_CONTINUITY` percorre tre run e usa `PROSSIMA SCOMMESSA`,
  `NUOVO PERCORSO` e `TORNA AL MENU`. La route next-bet raggiunge l'handler
  esistente senza introdurre un nuovo sistema di campagna.
- Signoff Linux: run lean `32594244882` sul commit `047ed67`, con
  `static_contracts`, `runtime_routes` e `visual_stage` verdi.
- Evidenza runtime: artifact `runtime_routes_logs`, digest
  `sha256:fffc177002b0e8d6e1a764a8f5cdec1aa5259f3e72eaafad340da1a58e8cfb86`.
- Evidenza visuale: artifact `visual_qa_evidence`, 36 catture del fascicolo
  IT/EN/ES a 1280x720 e 1920x1080, digest
  `sha256:f4242b4f6181ae8d5499f17d5ce5f74b8cec862a7f2586ffb53cb8059a3d1090`.
- Gate chiuso: 2026-08-22. Il runtime Windows headless resta diagnostico per
  il crash nativo noto prima di `SMOKE:BOOT_OK`; non invalida il signoff Linux.

### Pacchetto chiuso: CP-02

Status: **SIGNOFF TECNICO CHIUSO IL 2026-08-29; CP-03 NON AUTORIZZATO**.

- Profilo `v4`: SFX persistente e Reduced Motion con migrazione `v3 -> v4`,
  default e sanitizzazione coperti dal contratto runtime isolato.
- UI: opzioni IT/EN/ES, focus deterministico, `ui_accept`/`ui_cancel`, controlli
  dinamici focalizzabili e `Escape` limitato a Opzioni, Crediti e Archivio.
  `RunManager` conserva flow e outcome; la UI emette gli intenti esistenti.
- Motion: Reduced Motion rimuove drift, flicker, pulse, scale, traslazioni,
  shake e scrittura progressiva preservando stato, copy, focus e conseguenza.
  Anche il profilo standard elimina strobing rapido o ad alto contrasto.
- Audio: bus `SFX` runtime inviato a `Master`, volume persistente additivo nel
  payload `settings_changed`, dB specifici dei cue invariati.
- Save: risultato `ok/payload/source/reason`, recovery dal backup con
  rigenerazione del primario e quarantena conservativa dei file invalidi. Run
  schema `1`, Level 3 schema `2` e normalizzazione legacy restano invariati.
- Export: preset `Core Playable Candidate - Windows x86_64`, EXE singolo con
  PCK incorporato in `artifacts/exports/cp02/`; signing, icona e metadata finali
  restano al Release Lock. Viewport 1280x720, stretch `viewport`, aspect `keep`.
- Verifica introdotta: contratto runtime isolato, `KEYBOARD_FULL_RUN` con eventi
  tastiera reali e matrice `09_settings_*` da 18 catture. Il profilo `full`
  atteso passa da 271 a 289 immagini; il lean CP-02 produce soltanto le 18 nuove.
- Prove locali: playbook statico 42/42 e contratto CP-02 di migrazione,
  recovery, quarantena e normalizzazione verdi. Una copia `git archive` del
  commit `51eba5b` ha completato l'import; i primi due pass conservano la
  diagnostica della cache fredda Windows, mentre il terzo avvio e' pulito.
- Export Windows: `Gallicus_Core_Playable_Candidate.exe` e' un singolo PE32+
  x86-64 con PCK incorporato, senza PCK separato o console wrapper. Avvio con
  `APPDATA` nuovo e `KEYBOARD_FULL_RUN` validato fino al ritorno al menu;
  nessun CSV, Translation o resource mancante nel log dell'EXE.
- Artifact Windows sul commit `51eba5b`: 213827632 byte, SHA-256
  `176ab88288328c5093e87aeda4e733d4dad8ead4b30cc59fc4a9b82b74b615a1`.
  Manifest: `artifacts/exports/cp02/51eba5b/cp02_export_manifest_51eba5b.json`.
- CI Linux: run lean `33250711786` e full `33250720906` sullo stesso commit,
  entrambe con `static_contracts`, `runtime_routes` e `visual_stage` verdi. La
  full ha percorso otto scenari e prodotto 289/289 PNG in 456 secondi.
- Evidenza runtime full: artifact `runtime_routes_logs`, digest
  `sha256:3d3b7914eea00618883f215976a08fe81d7aa0735b1a65fe205f7c882569f786`.
- Evidenza visuale full: artifact `visual_qa_evidence`, digest
  `sha256:58d8f24c8733d85ec7e4ef623a4fd0d350bf1b5ba37cde044bf1a93854af4b3f`.
- Signoff tecnico CP-02 chiuso il 2026-08-29. Questa chiusura non autorizza
  CP-03, Campaign Spine, nuovi contenuti o Media Vertical Slice: servono ancora
  tre sessioni umane CP-03 e una decisione go/no-go esplicita.

## 4. Campaign Spine

Dipendenza: `CP-03` chiuso con decisione go.

Status: **IMPLEMENTATA LOCALMENTE, SIGNOFF VINCOLATO A CP-03**.

La bonifica autorizzata del 4 settembre ha implementato la spine prevista.
Le voci seguenti restano il piano di accettazione CS, non un invito a
riscrivere sistemi gia' presenti. Dopo CP-03 confrontare l'implementazione
con ogni gate e completare solo lacune e regressioni dimostrate.

Obiettivo: rendere completabile la campagna canonica da Era 0 ad Assenza senza
spostare autorita', alterare reward o mostrare al giocatore metriche interne.

Ordine:

1. `CS-01` firma comportamentale, coerenza, fissazione e isteresi come helper
   deterministici sotto l'autorita' di `RunManager`;
2. `CS-02` Silenzi, incremento monotono delle Ere e ramp invisibile di tre run;
3. `CS-03` Era 4, Assenza, persistenza terminale, resume e blocco definitivo
   della nuova run, senza New Game+;
4. `CS-04` smoke campagna accelerato, simulazione deterministica e playtest
   grezzo end-to-end.

Contratti:

- una versione save successiva a CP-02 persiste firma, contatore di stabilita'
  e stato della ramp, con default, migrazione e round-trip;
- `run_ended` conserva la shape e aggiunge `REGISTRY_SILENCE` e
  `REGISTRY_ABSENCE`, senza verdetto classificatorio;
- il port UI espone soltanto `can_start`/terminale, mai Era, firma o soglie;
- il Silenzio di Era 3 imposta `registry_era=4`, elimina il run save attivo e
  impedisce ogni nuova inizializzazione del Registro.

Gate:

- transizione deterministica Era 0 -> 4 e resume intermedio;
- Silenzio non farmabile, fissazione stabile e ramp di tre run verificata;
- nessuna ricompensa o probabilita' outcome alterata dall'Era;
- nuova run rifiutata dopo l'Assenza;
- campagna completabile con durata target di circa 10 ore, da misurare in
  sessioni umane; le simulazioni accelerate non attestano la durata.

## 5. Content & Readability

Dipendenza: `CS-04` verde.

Obiettivo: completare contenuto e comprensione della campagna funzionante prima
del lock audiovisivo.

Deliverable:

- feedback di stato, rischio e conseguenza per ogni gesto;
- Archivio, copy e matrice `path x Era x route` completi;
- ending dichiarati raggiungibili;
- IT/EN/ES allineate per ogni riga player-facing, comprese le righe dinamiche;
- rimozione di placeholder, fallback e semantica action/combat;
- varieta' sufficiente a evitare la stessa sequenza per tre run consecutive
  nella stessa Era.

Gate:

- campagne complete sui path rappresentativi;
- nessun overflow o fallback alle due risoluzioni;
- nessuna route ambigua o azione importante priva di conferma;
- checkpoint Content Lock `full` verde prima del congelamento del contenuto.

## 6. Audiovisual Lock

Dipendenza: Content Lock. La preparazione Media Vertical Slice resta disponibile
ma l'integrazione runtime inizia soltanto dopo la campagna funzionante.

Obiettivo: dare alla campagna un'identita' audiovisiva coerente e finita.

Deliverable:

- Media Vertical Slice integrata e validata come primo segmento;
- kit di oggetti rituali runtime-ready;
- background e variazioni graduali per il Registro;
- VFX e motion associati a gesti e conseguenze;
- sound set di pietra, cera, bronzo, carta, folla e respiro;
- musica e mix per le condizioni del Registro;
- intro, Silenzi, transizioni e finale come sequenze in-engine;
- rimozione o sostituzione degli asset con semantica action/combat.

Gate:

- nessun asset mancante o fuori mood nelle superfici finali;
- ogni effetto comunica stato o gesto;
- audio leggibile su speaker e cuffie;
- reduced motion preserva informazioni e tempi di input;
- budget performance rispettato alle risoluzioni target.

Il checkpoint Audiovisual Lock usa il profilo `full`; include performance,
mix, provenienza asset e verifica delle alternative reduced-motion.

## 7. Release Lock

Dipendenza: tutti gli stage precedenti.

Obiettivo: produrre una build Windows verificata e pronta per il lancio Steam.

Deliverable:

- navigazione completa mouse e tastiera;
- IT/EN/ES complete;
- crediti, licenze e metadata;
- export Windows x64;
- test clean install, clean profile e save migration;
- release notes e known issues non bloccanti;
- CI Linux e campagna manuale complete;
- candidato Steam identificato e installazione dal client verificata;
- pacchetto di lancio e responsabilita' secondo `docs/steam_release.md`.

Gate:

- sezioni prodotto di `docs/release_checklist.md` interamente verdi;
- almeno tre campagne complete su build candidate;
- nessun Critical o Important irrisolto;
- export avviabile fuori dall'editor;
- stato finale: `SIGNED FOR GALLICUS 1.0`.

## Percorso Steam

Questa sequenza accompagna gli stage del gioco senza sostituirne i gate.

| Quando | Consegna | Dipendenza |
| --- | --- | --- |
| Ora, durante CP-03 | stato partner/AppID, inventario diritti e bozze store | informazioni verificate; nessun nuovo sistema runtime |
| Appena materiali e survey sono pronti | review store e Coming Soon | decisioni commerciali e azioni autorizzate dal titolare |
| Dopo Content e Audiovisual Lock | candidato Steam e installazione dal client | build identificata, configurazione e prove di distribuzione |
| Al Release Lock | review build e preparazione lancio | gate prodotto, stato portale e tempi minimi verificati |
| Alla data confermata | pubblicazione e controllo build pubblica | signoff prodotto, approvazioni Steam e decisione del titolare |

Owner della procedura: `docs/steam_release.md`. La firma del prodotto e
`PUBLISHED ON STEAM` sono stati distinti. Una pagina Coming Soon non chiude
CP-03; l'avvio dell'EXE locale non prova la distribuzione Steam.

## Prossimo step operativo

1. Usare il candidato del 12 dicembre per le prove isolate della guida.
   Identificare commit, diff e profilo. Tenere separati tempo attivo, lettura
   del fascicolo e pause. Registrare anche i casi di abbandono.
2. Ottenere un nuovo checkpoint Linux `full` sul commit candidato, con gli
   otto scenari e le prove visuali previste in `docs/testing.md`. Le run
   storiche CP-01 e CP-02 conservano valore soltanto per i rispettivi commit.
3. Condurre tre sessioni umane CP-03 da 20-30 minuti sulla build aggiornata,
   registrare problemi e decisione go/no-go. Preparare le sessioni puo'
   procedere durante la verifica Linux; chiudere il gate richiede entrambe
   le evidenze, senza trasformare uno smoke in un playtest umano.
4. Con decisione go, validare la spine gia' presente: durata, anti-farming,
   contenuto e messa in scena; completare Campaign Spine, Content Lock,
   Audiovisual Lock e Release Lock in ordine. Nessuna nuova espansione e'
   autorizzata dal solo cambio di modello o da questo aggiornamento docs.
5. Preparare intanto inventario asset/diritti e materiali store secondo il
   percorso Steam. AppID, prezzo, data, attribuzioni e stato portale restano
   dati da confermare, non valori da inventare. Il lancio segue tutti i gate.

## Bonifica autorizzata del 4 settembre 2026

L'utente ha richiesto il fix completo dell'audit e la sostituzione delle
immagini con ImageGen. La richiesta autorizza questo lavoro tecnico oltre al
freeze precedente; non costituisce signoff CP-03, Campaign Spine, Content
Lock o Audiovisual Lock. Implementati: ending/path corretti, firma persistente,
isteresi, ramp, Silenzi, guardia terminale, tema originale con 15 raster,
layout e localizzazione, import rigoroso e regressioni semantiche.
Prove e file sono in `docs/support/bonifica_2026-09-04.md`.

Il 5 settembre la revisione del menu ha portato i raster originali a 16 e
corretto la ripresa; evidenze in `docs/support/menu_identity_2026-09-05.md`.
Il prossimo passo corrente e' nella sezione precedente. Crediti e
attribuzioni audio sono sospesi su richiesta durante lo sviluppo; il gate
release resta aperto e deve essere risolto prima della pubblicazione.
