# CHANGELOG

## 2026-12-28 — Aggiornamento di sicurezza di nokogiri e test sui colori

- `Gemfile.lock`: `nokogiri` da 1.19.7 a 1.20.0. Motivo: tre vulnerabilità segnalate da `bundler-audit`
  (GHSA-6hw9-9f4r-6qjx, GHSA-gqcm-cgjr-rj43, GHSA-m2m9-x8hc-cr69).
- `spec/requests/log_mails_spec.rb`: controlla nella pagina i colori ai valori di soglia, che ora stanno nella vista,
  e il trattino quando manca l'IP più insistente.

## 2026-12-28 — IP più insistente su due righe

- `app/views/log_mails/summary.html.erb`: nell'ultima colonna l'IP sta sopra e i suoi tentativi sotto, per leggerli meglio.
  I tentativi sono gialli oltre 50 e rossi oltre 100.
- `app/helpers/log_mail_helper.rb`: un solo metodo, `severity_color`, per tutti i colori della tabella; le soglie stanno
  nella vista. Motivo: i metodi per tentativi e IP bloccati avevano la stessa logica.
- `config/locales/it.yml`: `top_ip_attempts` sostituisce `top_ip_value` e distingue "1 tentativo" da "2 tentativi".
- Test: colori ai valori di soglia e nuovo testo della colonna.

## 2026-12-28 — Ritocchi all'interfaccia e colori nel riassunto

- `app/helpers/log_mail_helper.rb` (nuovo), usato in `summary.html.erb`: tentativi e IP bloccati centrati e colorati per
  gravità. Tentativi: giallo oltre 100, rosso oltre 500. IP bloccati: giallo oltre 50, rosso oltre 100.
  Motivo: vedere subito quali servizi sono più attaccati.
  Il rosso dei numeri è `error-light` (`#ff0707`), più chiaro del 15% di `error`, per leggerlo meglio sul grigio;
  pulsante Elimina e avvisi restano con `error`, perché hanno il testo bianco.
- `app/assets/tailwind/application.css`: tolto l'ingrandimento generale dei testi e ridotta la dimensione `text-ui`.
- Stesso file: giallo `warning` più vivo del 18%, da `#baab00` a `#e8d500`, per farlo risaltare sul grigio.
- `app/views/layouts/application.html.erb`: contenuto più largo, al 93% della finestra e al massimo 130rem.
- `app/views/log_mails/index.html.erb`: "Scarica log" più grande, pieno e in maiuscolo; il pulsante per azzerare
  la ricerca ha bordo e icona.
- Test: `spec/helpers/log_mail_helper_spec.rb` controlla i colori ai valori di soglia.

## 2026-12-27 — Aggiornamento di puma, tailwindcss-rails e debug

- `Gemfile.lock`: `puma` da 8.2.0 a 8.2.1 (due correzioni di sicurezza nella lettura delle richieste),
  `tailwindcss-rails` da 4.7.0 a 4.7.1, `debug` da 1.11.2 a 1.13.3.
  Motivo: aggiornamenti proposti da Dependabot, applicati qui senza le altre gem che le pull request portavano con sé.

## 2026-12-27 — Margini laterali della pagina

- `app/views/layouts/application.html.erb`: contenuto centrato, al 90% della finestra e largo al massimo 100rem (1760px),
  perché a tutta larghezza si leggeva male. La navbar resta a tutta larghezza.

## 2026-12-27 — "Scarica log" aggiorna l'elenco da solo

Motivo: dopo lo scarico bisognava ricaricare la pagina a mano per vedere i nuovi log.

- `LogMailFetchJob`: a fine lavoro salva l'esito (completato o fallito) in `Rails.cache` per 10 minuti.
- `LogMailsController#fetch_status` (GET `/log_mails/fetch_status`): restituisce l'esito in JSON, solo agli utenti autenticati.
- `fetch_status_controller.js`: chiede l'esito ogni 2 secondi, per circa 2 minuti al massimo, poi ricarica solo l'elenco.
  Filtri e pannello aperto restano come sono. Niente Action Cable: Apache + Passenger non gestisce le WebSocket.
- Durante lo scarico la pagina mostra "Scarico dei log in corso…", poi l'esito, anche in caso di errore.
- Test: esito del job, risposta JSON per ogni stato, richiesta senza id, accesso negato senza login. Aggiunti anche:
  riassunto senza eventi, ricerca senza risultati, Elimina dal pannello, login senza "Ricordami".

## 2026-12-27 — Cartella requests/ esclusa da git

- `.gitignore`: aggiunta `/requests/`, perché i mockup contengono dati reali che non devono finire nel repository.

## 2026-12-27 — Aggiornamento di sicurezza di bootsnap, rdoc e simplecov

- `Gemfile.lock`: `bootsnap` da 1.27.0 a 1.27.1, `rdoc` da 8.1.0 a 8.2.0, `simplecov` da 1.3.2 a 1.4.0.
  Motivo: vulnerabilità segnalate da `bundler-audit`, che facevano fallire il job `scan_ruby` della CI.

## 2026-12-27 — Testo più grande nella ricerca dei log

- `app/views/log_mails/index.html.erb`: etichette, campi e pulsanti della ricerca hanno la stessa dimensione
  dell'elenco dei log (`text-ui`), per renderli più leggibili.
- Stessa pagina: linea `<hr>` di colore primario tra la ricerca e l'elenco, per separare le due sezioni.

## 2026-12-27 — Aggiornamento di sicurezza della gem crass

- `Gemfile.lock`: `crass` da 1.0.9 a 1.0.10, per l'advisory GHSA-r354-rvfx-wqvc segnalato da `bundler-audit`
  (aggiramento del sanitizer CSS).

## 2026-12-27 — Nuovo tema del frontend

Motivo: adeguare l'interfaccia ai mockup di `requests/frontend.md`.

### Aggiunto
- `app/javascript/controllers/selected_row_controller.js`: evidenzia nell'elenco la riga del log aperto nel pannello.
- `app/views/log_mails/_panel.html.erb` e `_heading.html.erb`: pannello laterale e riga con codice, FQDN e IP,
  comuni a riassunto e log completo.
- Navbar: menu ☰ con Amministrazione (solo per chi è autorizzato) ed Esci. Usa l'attributo nativo `popover`, senza JavaScript.

### Modificato
- `app/assets/tailwind/application.css`: palette Delatrix sopra il tema scuro di daisyUI; nuova dimensione `--text-ui`
  per navbar ed elenco dei log, che si riduce con la larghezza della finestra. Tolte le regole `.table` e `.card-body`, non più usate.
- Loghi di login, home e navbar sostituiti con il nuovo logo (nella navbar senza firma); icona dei log ricolorata.
- Login: campi con icona; le etichette restano per gli screen reader.
- Home: solo logo e testo di presentazione, senza il saluto.
- Log ricevuti: elenco a sinistra e pannello a destra (sotto l'elenco sugli schermi stretti). Riassunto e log completo
  si aprono nel pannello (Turbo Frame `log_mail_detail`) e non più sotto la riga. Filtri e "Scarica log" restano.
- Riassunto: testo ingrandito. Riga del log e jail più attaccata hanno la dimensione dell'elenco (`text-ui`); la tabella
  cresce con la larghezza del pannello (`cqi`), fino alla stessa dimensione, per far stare le sei colonne.
- `config/locales/it.yml`: etichette Codice, Data, Server - FQDN, Server - IP e nuovo testo della home.

### Rimosso
- Login: casella "Ricordami". Il modulo `:rememberable` di Devise e la sua colonna restano, non usati dal form.

### Test
- Spec aggiornati per pannello, home e login; nuovo spec sulla voce Amministrazione visibile solo agli amministratori.

## 2026-12-14 — Font Barlow Condensed per tutta l'applicazione

### Aggiunto
- `app/assets/fonts/`: Barlow Condensed in formato woff2 (pesi 400, 500, 600, 700, sottoinsieme latino) con la
  licenza `OFL.txt` (SIL Open Font License 1.1). I file sono scaricati e serviti dall'applicazione stessa:
  nessun collegamento a Google Fonts o ad altre CDN.
- `app/assets/tailwind/application.css`: `@font-face` per i quattro pesi e `--font-sans` impostato su
  Barlow Condensed nel `@theme` di Tailwind, quindi tutta l'interfaccia (daisyUI compresa) usa il nuovo font.
  Propshaft trasforma gli `url()` in percorsi con digest.

### Modificato
- `app/assets/tailwind/application.css`: testo normale e bottoni ingranditi del 15% e poi di un
  altro 10% (×1,265: `body` 1.265rem, testo delle tabelle e `.btn` ×1.265, anche per `btn-sm`).
  Stesso aumento per il testo delle card (`.card-body`) e per i titoli `h1`–`h6`: i titoli prendono la dimensione
  dalle classi `text-*`, quindi dentro i titoli vengono ridefinite le variabili di tema `--text-lg`…`--text-4xl`
  e `--cardtitle-fs`. Il fattore è uno solo, `--text-scale` in `:root`. Titoli ed etichette piccole (`text-sm`) restano invariati.
  Regole fuori dai layer, così prevalgono su quelle di daisyUI senza `!important`.

- `app/views/log_mails/summary.html.erb`: avviso della jail più attaccata in `text-xl` e intestazioni della tabella
  in `text-info` (classe sulla riga `<tr>` di `<thead>`, ereditata da tutte le colonne).

### Nota
- Il server di sviluppo va riavviato dopo l'aggiunta di una nuova cartella in `app/assets`, altrimenti Propshaft
  non la vede e i font non si caricano.

## 2026-12-14 — Log con IP sconosciuto e scarico di tutta la posta in arrivo

### Problema
- Due mail di oggi (multi.cgil-fvg.net e multi.cgilts.it) non venivano importate: nell'oggetto, al posto dell'IP,
  lo script dei server scrive `ip-sconosciuto` e la validazione dell'IP faceva fallire il salvataggio.
- `LogMailFetcher` cercava solo i messaggi non letti (`UNSEEN`): una mail aperta da un client di posta
  restava per sempre in INBOX senza essere importata.

### Modificato
- Migration `20261214091310_make_log_mails_server_ip_optional.rb`: `log_mails.server_ip` diventa facoltativo
  (reversibile con `change_column_null`).
- `LogMail`: l'IP non è più obbligatorio; se presente deve essere un indirizzo valido.
- `LogMailImporter#ip_address`: se nell'oggetto non c'è un IP valido (es. `ip-sconosciuto`) il log viene salvato
  con IP vuoto, invece di essere scartato.
- `LogMailFetcher`: scarica **tutti** i messaggi di INBOX (`ALL`), letti o non letti; quelli importati vengono
  segnati come letti e spostati in `log_letti`, gli altri restano in INBOX e vengono ritentati.
  Vale sia per il job periodico sia per il bottone "Scarica log" (usano lo stesso job).
- Elenco e dettaglio dei log: l'IP mancante appare come "sconosciuto" (`log_mails.unknown_ip`).

### Verificato
- Scarico reale in sviluppo: importati i log n. 3 e 4 (IP sconosciuto, con riassunto), INBOX vuota,
  4 messaggi in `log_letti`.

### Test
- Spec aggiornati: log senza IP valido (modello e importer), ricerca `ALL` nel fetcher, report non valido
  per un altro motivo che resta in INBOX.
- Request spec: "sconosciuto" mostrato nell'elenco e nel dettaglio quando l'IP manca.

## 2026-12-14 — Bottone per scaricare i log manualmente

### Aggiunto
- Pagina "Log ricevuti": bottone "Scarica log" nell'intestazione, per avviare lo scarico della casella senza
  aspettare il job periodico (ogni 15 minuti in produzione).
  Il bottone è allineato a destra con `form_class: "ml-auto"`: `button_to` lo racchiude in un `<form>`, quindi
  l'allineamento va dato al form e non al bottone.
- Azione `LogMailsController#fetch` (route `POST /log_mails/fetch`): accoda `LogMailFetchJob` e torna all'elenco
  con un avviso. Il job gira in background perché la connessione IMAP può essere lenta; i nuovi log
  compaiono ricaricando la pagina.
- `LogMailPolicy#fetch?`: consentito a ogni utente autenticato (lo scarico non modifica né elimina dati).
- `config/locales/it.yml`: testo del bottone e messaggio di avvio.

### Test
- Request spec: bottone presente, job accodato, nessun accodamento senza login. Policy spec: `fetch?`.

## 2026-12-13 — Step 2.1: riassunto fail2ban per jail, salvato all'importazione

### Aggiunto
- `app/services/fail2ban_summary.rb`: legge il `fail2ban.log` e per ogni jail (in ordine di nome) conta i tentativi
  di attacco (righe `Found`), gli IP distinti bannati (`Ban`) e sbannati (`Unban`) e trova l'IP più insistente.
  Le righe `Restore Ban` e `already banned` non vengono contate.
- **Tabella `jail_summaries`** (migration `20261213170624_create_jail_summaries.rb`, modello `JailSummary`):
  una riga per jail per log con `name`, `attempts`, `banned`, `unbanned`, `top_ip`, `top_ip_attempts`;
  indice univoco su `(log_mail_id, name)`, eliminazione a cascata col log.
  Motivo: il riassunto viene calcolato una volta sola, all'arrivo della mail, e una tabella (invece di un campo
  JSON) rende semplici le statistiche future per server, jail e periodo.
- `LogMailImporter`: salva log e riassunto nella stessa transazione, quindi ogni nuova mail ha già il suo riassunto.
- `LogMail#busiest_jail`: la jail con più tentativi di attacco.
- Azione `LogMailsController#summary` (route `GET /log_mails/:id/summary`), `LogMailPolicy#summary?` (come `show?`)
  e vista `app/views/log_mails/summary.html.erb`: legge il riassunto dal database e lo mostra nello stesso
  Turbo Frame del dettaglio, sotto il record, con in evidenza la jail più attaccata; il bottone "Log completo"
  passa al dettaglio.
- Nell'elenco, nuova colonna con il bottone "Riassunto" in ogni riga.
- `config/locales/it.yml`: testi del riassunto e descrizione in italiano della tipologia di attacco per le jail
  fail2ban più comuni (`fail2ban.jails.*`); le jail sconosciute appaiono come "Tipologia non classificata".
- Task `bin/rails log_mails:summarize`: calcola il riassunto dei log importati prima di questa modifica
  (eseguito in sviluppo sul log n. 1). Documentato in `README.md`.
- `DELATRIX.md`: specifica dello Step 2.1 (scritta dall'utente).

### Test
- Nuovi spec: `Fail2banSummary`, `JailSummary`, `LogMail#busiest_jail`, riassunto salvato da `LogMailImporter`,
  azione e policy `summary`.
- `spec/services/log_mail_fetcher_spec.rb`: report con dati non validi (resta non letto, motivo nel log di Rails)
  e server IMAP irraggiungibile (errore propagato, nessun dato salvato).
- `spec/tasks/log_mails_rake_spec.rb`: task `log_mails:fetch` e `log_mails:summarize`.
- `spec/system/log_mails_spec.rb`: percorso completo con Capybara (elenco dalla barra di navigazione, ricerca,
  dettaglio, riassunto, passaggio al log completo, niente "Elimina" per gli operatori).
- Verifica con `bin/ci`: rubocop, bundler-audit, importmap audit e Brakeman (con `--exit-on-warn`) senza
  segnalazioni; RSpec 119 esempi verdi, copertura righe e rami 100%.

## 2026-12-13 — Dettaglio log: "Chiudi" al posto di "Torna all'elenco"

### Modificato
- `config/locales/it.yml` (`log_mails.show.back`): testo "Chiudi"; `app/views/log_mails/show.html.erb`: icona
  `fa-xmark` al posto della freccia. Richiesta dell'utente: il dettaglio ora si apre sotto il record.

## 2026-12-13 — Dettaglio log sotto il record

### Modificato
- `app/views/log_mails/index.html.erb`: niente più due colonne. Sotto ogni record c'è una riga con un Turbo Frame
  vuoto (`detail_log_mail_<id>`, nascosto finché è vuoto): cliccando il codice log il dettaglio si apre lì.
  Le righe alterne sono colorate a mano perché le righe di dettaglio falserebbero il conteggio di `table-zebra`.
  Aggiunto dall'utente: logo `app/assets/images/log/log_logo.svg` accanto al titolo.
- `app/views/log_mails/show.html.erb`: frame `dom_id(@log_mail, :detail)` al posto di `log_mail_detail`.
  Modifiche dell'utente: "Torna all'elenco" in `btn-info` e separatore sotto i pulsanti.
- `config/locales/it.yml`: tolto il testo `log_mails.index.select`, non più usato.

## 2026-12-13 — Dettaglio log: pulsanti in alto

### Modificato
- `app/views/log_mails/show.html.erb`: "Torna all'elenco" ed "Elimina" spostati sopra il titolo, tolti dal fondo.
  Richiesta dell'utente.

## 2026-12-13 — Elenco e dettaglio dei log con Turbo Frame

### Modificato
- `app/views/log_mails/index.html.erb`: pagina divisa in due colonne (su schermi larghi). A sinistra il frame
  `log_mails_table` (tabella e paginazione): ricerca, "Azzera" e cambio pagina aggiornano solo la tabella e l'URL.
  A destra il frame `log_mail_detail`: cliccando un codice log il dettaglio si carica lì, senza lasciare l'elenco.
- `app/views/log_mails/show.html.erb`: contenuto dentro il frame `log_mail_detail` (aperta direttamente resta una
  pagina normale); "Torna all'elenco" ed "Elimina" aggiornano la pagina intera (`_top`), così l'elenco riflette
  l'eliminazione. Il testo del log ha un'altezza massima con scorrimento.
- Spec di richiesta per i frame.

## 2026-12-13 — Ricerca nell'elenco dei log (Ransack)

### Aggiunto
- Gemma `ransack` (6.1).
- `app/views/log_mails/index.html.erb`: barra di ricerca sotto il titolo con data del log (uguale), IP e FQDN
  (contengono il testo), più i pulsanti "Cerca" e "Azzera". La paginazione mantiene i filtri.
- `LogMail.ransackable_attributes`: solo `log_date`, `server_ip`, `server_fqdn` sono ricercabili; i parametri
  su altri campi (es. `content`) vengono ignorati.
- `LogMailsController#index`: usa `ransack` sullo scope di Pundit.
- Spec di richiesta per i tre filtri e per i campi non ammessi.

## 2026-12-13 — Testo più grande del 10%

### Modificato
- `app/assets/tailwind/application.css` e `lib/assets/stylesheets/administrate_dark.css`: `html { font-size: 110%; }`.
  Motivo: richiesta dell'utente. Gli stili di Tailwind, daisyUI e Administrate sono in `rem`, quindi crescono
  del 10% anche spaziature e componenti, mantenendo le proporzioni.

## 2026-12-13 — Elenco log: codice come bottone

### Modificato
- `app/views/log_mails/index.html.erb`: il codice log è un bottone largo quanto la colonna, con il numero al centro,
  al posto del link testuale. Richiesta dell'utente.

## 2026-12-13 — Barra di navigazione: link "Log" accanto al logo

### Modificato
- `app/views/layouts/_navbar.html.erb`: il link "Log" passa dal gruppo di destra a subito dopo il logo. Richiesta dell'utente.

## 2026-12-13 — Step 2: importazione dei log dalla posta (`LogMail`)

### Aggiunto
- **Tabella `log_mails`** (`db/migrate/20261213160849_create_log_mails.rb`) e **modello `LogMail`**: `log_code`
  (progressivo, univoco), `server_fqdn`, `server_ip` (validato come IPv4/IPv6), `log_date`, `content` (gli allegati
  come testo), `message_id` (univoco, evita di importare due volte la stessa mail). Indici su FQDN e data.
  Motivo: Step 2 di DELATRIX.md.
- `app/services/log_mail_importer.rb`: ricava IP, FQDN e data dal soggetto
  (`"fail2ban - <ip> - <fqdn> - <gg-mm-aaaa>: fail2ban.log"`) e salva gli allegati. Una mail = un record.
- `app/services/log_mail_fetcher.rb`: scarica via IMAP (SSL) le mail non lette della casella configurata in `.env`
  (`LOGMAIL_*`); quelle salvate vengono segnate come lette e spostate nella cartella IMAP `log_letti`
  (creata se manca), le altre restano non lette nella posta in arrivo e vengono riprovate.
- `LogMailFetchJob`, ogni 15 minuti in produzione (`config/recurring.yml`), e il task `bin/rails log_mails:fetch`.
- `LogMailsController` (solo `index`, `show`, `destroy`, al posto dello scaffold completo: i record arrivano dalla posta),
  `LogMailPolicy` (tutti gli utenti leggono, solo gli admin eliminano), viste con paginazione Kaminari
  (già presente tramite Administrate, quindi nessuna nuova gemma), link "Log" nella barra di navigazione.
- Spec: modello, servizi (IMAP simulato), job, policy, request.
- `README.md`: variabili `LOGMAIL_*` e comando di importazione.

## 2026-12-13 — Pulizia dipendenze inutilizzate e icona dell'applicazione

### Rimosso
- **Gemme** `kamal`, `thruster`, `jbuilder`, `image_processing` (`Gemfile`, `Gemfile.lock`, elenco in `CLAUDE.md`).
  Motivo: generate di default da Rails ma non usate; il deploy è Apache + Passenger, nessuna API JSON,
  nessuna variante di immagini. `image_processing` aveva appena causato un alert di sicurezza critico.
- **File di deploy Docker/Kamal**: `Dockerfile`, `.dockerignore`, `.kamal/`, `config/deploy.yml`,
  `bin/kamal`, `bin/thrust`, `bin/docker-entrypoint`. Motivo: non usati in questo tipo di deploy.
- `README.md`: tolti il riferimento ai file Kamal e il pacchetto `vips` (serviva solo a `image_processing`).

### Modificato
- `public/icon.svg`, `public/icon.png` (512×512): sostituito il cerchio rosso di default di Rails con la figura
  della spia ritagliata da `app/assets/images/navbar/navbar-logo.svg`.

## 2026-12-12 — CI: `actions/checkout` aggiornata

### Modificato
- `.github/workflows/ci.yml`: `actions/checkout@v6` → `actions/checkout@v7` (PR Dependabot #1).
  Motivo: aggiornamento di manutenzione proposto da Dependabot; CI verde su tutti i job.

## 2026-12-12 — Sicurezza: `image_processing` aggiornata

### Modificato
- `Gemfile` / `Gemfile.lock`: `image_processing` 1.14.0 → 2.3.1 (PR Dependabot #3).
  Motivo: due vulnerabilità critiche nella 1.14.0 (GHSA-jm85-wxjw-3vv5, GHSA-v99p-m5vm-fqqc: esecuzione di codice/comandi)
  che facevano fallire `bundler-audit` in CI.

## 2026-12-12 — CI: `actions/cache` aggiornata

### Modificato
- `.github/workflows/ci.yml`: `actions/cache@v4` → `actions/cache@v6`.
  Motivo: la v4 gira su Node.js 20, deprecato sui runner GitHub (warning nel job `lint`); la v6 usa Node.js 24.

## 2026-12-12 — Autenticazione, gestione utenti e pagina di benvenuto

### Aggiunto
- **Gemme**: `devise`, `devise-i18n`, `rails-i18n`, `pundit`, `pagy`; in dev/test `dotenv-rails`, `rspec-rails`, `factory_bot_rails`, `faker`; in test `capybara`.
  Motivo: stack previsto da CLAUDE.md; `dotenv-rails` carica le credenziali DB da `.env`.
- **Modello `User`** (`app/models/user.rb`, migration `db/migrate/20261212130513_devise_create_users.rb`):
  campi `username`, `first_name`, `last_name`, `region`, `province`, `role`, `email` (facoltativa).
  - Un solo campo `role` (`admin` / `regular`) al posto dei due booleani `admin`/`regular` richiesti in DELATRIX.md,
    per evitare stati incoerenti (entrambi veri o entrambi falsi). Decisione confermata dall'utente.
  - Login tramite `username` (case-insensitive, indice unico su `lower(username)`).
  - Moduli Devise: `database_authenticatable`, `rememberable`, `lockable`. Niente `registerable` (nessuna registrazione
    autonoma) né `recoverable` (l'email è facoltativa: la password la reimposta l'amministratore).
- **Devise** (`config/initializers/devise.rb`): chiave di autenticazione `username`, password minima 12 caratteri,
  `paranoid` attivo, blocco dell'account dopo 5 tentativi falliti per 30 minuti (protezione da brute force).
- **Autorizzazione Pundit**: `app/policies/application_policy.rb` (tutto negato di default) e `app/policies/user_policy.rb`
  (solo gli amministratori gestiscono gli utenti; un amministratore non può eliminare se stesso).
- **Gestione utenti** solo per amministratori: `UsersController` (index paginato con Pagy, new, create, edit, update, destroy)
  e view in `app/views/users/`. Lasciando vuota la password in modifica, quella esistente non cambia.
- **Pagina di benvenuto**: `WelcomeController#index`, impostata come `root`, visibile solo dopo l'accesso.
- **Layout**: barra di navigazione (`layouts/_navbar`) e messaggi flash (`layouts/_flash`); stile della paginazione Pagy
  in `app/assets/tailwind/application.css`.
- **Lingua e fuso orario**: italiano come lingua predefinita, fuso `Rome` (`config/application.rb`); testi in `config/locales/it.yml`.
- **Seeds** (`db/seeds.rb`): amministratore fittizio `utente` / `pAssword1234567` (credenziali pubblicabili, solo per test/demo).
- **Test RSpec**: modello, policy, request (`users`) e system (login). Abilitati `spec/support` e
  `infer_spec_type_from_file_location!` in `spec/rails_helper.rb`.

### Modificato
- `config/routes.rb`: `devise_for :users, skip: :registrations`, `resources :users, except: :show`, `root "welcome#index"`.
- `ApplicationController`: `authenticate_user!` su tutte le pagine, Pundit con redirect su accesso negato, Pagy.

### Rimosso
- View Devise generate ma inutili (confirmations, passwords, registrations, unlocks, mailer, `_links`), perché quei moduli non sono attivi.

### Note
- Database: `config/database.yml` punta a `comare_development` / `comare_test` (già esistenti e vuoti); nomi lasciati invariati.

## 2026-12-12 — Aggiornamento Ruby 4.0.1 → 4.0.10

### Modificato
- `.ruby-version` e `Dockerfile` (`ARG RUBY_VERSION`): Ruby da 4.0.1 a 4.0.10.
  Motivo: Brakeman segnalava una vulnerabilità critica di esecuzione di codice remoto in Ruby 4.0.1 (CVE-2026-132825).
  Gemme reinstallate con `bundle install`; test, RuboCop e Brakeman puliti.

## 2026-12-12 — Tema scuro e integrazione daisyUI

### Aggiunto
- `app/assets/tailwind/daisyui.mjs`: bundle autonomo di daisyUI 5.8.3, letto direttamente dalla CLI standalone di
  Tailwind (`tailwindcss-ruby`). **Nessuna dipendenza da Node/npm.**
  Per aggiornarlo: riscaricare `https://github.com/saadeghi/daisyui/releases/latest/download/daisyui.mjs`.

### Modificato
- `app/assets/tailwind/application.css`: `@plugin "./daisyui.mjs"` con tema `dark` come predefinito; navigazione Pagy
  resa con i componenti `join`/`btn` di daisyUI.
- `app/views/layouts/application.html.erb`: `data-theme="dark"`, sfondo `bg-base-200`.
- View (navbar, flash, login Devise, benvenuto, elenco e form utenti): sostituiti i colori Tailwind fissi
  (gray/blue/red/green) con i componenti e i colori semantici di daisyUI (`navbar`, `card`, `btn`, `input`, `select`,
  `fieldset`, `table`, `badge`, `alert`).
  Motivo: tema scuro coerente e stile centralizzato nel tema daisyUI invece che sparso nelle classi.

## 2026-12-12 — Pulizia della pagina di login

### Modificato
- `app/views/layouts/application.html.erb`:
  - i messaggi flash non vengono mostrati sulle pagine Devise (`unless devise_controller?`), compresi quelli di errore,
    su richiesta dell'utente;
  - `<main>` usa `py-12` invece di `mt-12`: il margine superiore usciva dal `<body>` e lasciava in cima una fascia
    con lo sfondo di base della pagina, di colore diverso dal resto.

## 2026-12-12 — Gestione utenti spostata su Administrate

### Aggiunto
- Gemma `administrate` (1.0.0). Pannello su `/admin` con la dashboard `app/dashboards/user_dashboard.rb`:
  elenco, dettaglio, creazione, modifica ed eliminazione degli utenti. Nel form la password si gestisce con i campi
  `password` / `password_confirmation`, e si può lasciare vuota in modifica. `encrypted_password` e `remember_created_at`
  sono esclusi da form e pagine: il generatore li aveva inclusi, ma esporre l'hash della password non è sicuro.
- `app/controllers/admin/application_controller.rb`: `authenticate_user!` + accesso solo per `admin`, autorizzazione
  tramite `Administrate::Punditize`, che riusa `UserPolicy` (in più `show?`). Un amministratore non può eliminare se stesso.
- Barra di navigazione: link "Amministrazione" verso `/admin`, visibile solo agli amministratori.
- `spec/requests/admin/users_spec.rb`.

### Rimosso
- `UsersController`, le view `app/views/users/`, le route `resources :users`, i testi `users.*` in `it.yml` e
  `spec/requests/users_spec.rb`, sostituiti da Administrate.
- Gemma `pagy`, il suo uso in `ApplicationController` e gli stili in `application.css`: serviva solo all'elenco utenti
  rimosso (Administrate usa Kaminari).

## 2026-12-12 — Login centrato

### Modificato
- `app/views/devise/sessions/new.html.erb`: card di accesso centrata in orizzontale e in verticale, con un contenitore
  flex alto quanto la finestra meno il padding di `<main>` (`min-h-[calc(100vh-6rem)]`).

## 2026-12-12 — Chiusura automatica dei messaggi flash

### Aggiunto
- `app/javascript/controllers/auto_dismiss_controller.js` (Stimulus): dopo 1,5 s (valore `delay` configurabile) dissolve
  l'elemento e lo rimuove dalla pagina.

### Modificato
- `app/views/layouts/_flash.html.erb`: i messaggi usano `data-controller="auto-dismiss"` con una dissolvenza di 500 ms.

## 2026-12-12 — Font Awesome Free

### Aggiunto
- `vendor/assets/fonts/fontawesome/`: Font Awesome Free 7.3.1 (versione web ufficiale da GitHub), con `css/all.min.css`,
  `webfonts/*.woff2` e `LICENSE.txt`. Senza Node e senza JavaScript: Propshaft serve il CSS e riscrive gli URL dei font
  con il digest.
- `app/views/layouts/application.html.erb`: `stylesheet_link_tag "fontawesome/css/all.min"` prima del CSS dell'app.
  Uso: `<i class="fa-solid fa-shield-halved"></i>`, `fa-regular …`, `fa-brands …`.
  Per aggiornare: sostituire i file con quelli di `fontawesome-free-<versione>-web.zip`.

## 2026-12-12 — Icone nella barra di navigazione

### Modificato
- `app/views/layouts/_navbar.html.erb`: icone Font Awesome su "Amministrazione" (`fa-user-shield`), sul nome
  dell'utente (`fa-circle-user`) e su "Esci" (`fa-right-from-bracket`); le icone hanno `aria-hidden` perché il testo resta visibile.

## 2026-12-12 — Tema scuro per Administrate

### Aggiunto
- `lib/assets/stylesheets/administrate_dark.css`: tema scuro per il pannello `/admin` (pagina, barra laterale, tabelle,
  pulsanti, campi, select/selectize, ricerca, messaggi flash), con gli stessi colori del tema `dark` di daisyUI.
  Sta in `lib/assets` e non in `app/assets`, così `stylesheet_link_tag :app` non lo carica nelle pagine dell'app.
- `config/initializers/administrate.rb`: `Administrate::Engine.add_stylesheet("administrate_dark")`, chiamato una sola
  volta all'avvio perché `add_stylesheet` non elimina i duplicati.

## 2026-12-12 — Localizzazione italiana completa

### Modificato
- `config/locales/it.yml`:
  - nomi dei ruoli secondo la convenzione degli enum (`activerecord.attributes.user/role`): `admin` → Amministratore,
    `regular` → Operatore;
  - etichette `failed_attempts` e `locked_at`; testo alternativo dei loghi (`logo_alt`).
- `app/dashboards/user_dashboard.rb`: il campo `role` di Administrate usa coppie [etichetta tradotta, valore], calcolate
  da una lambda a ogni richiesta e non una volta sola all'avvio.
- `app/views/fields/select/_index.html.erb` e `_show.html.erb`: le view di Administrate per i campi Select mostrano
  l'etichetta dell'opzione invece del valore salvato.
- Logo nella barra, nella pagina di benvenuto e nella pagina di login: `alt` tradotto ("Logo Delatrix") invece di
  `navbar-logo` / `main-logo` / `login-logo`.
- `public/400.html`, `404.html`, `406-unsupported-browser.html`, `422.html`, `500.html`: pagine di errore statiche
  tradotte in italiano, con `lang="it"`.
- `spec/requests/admin/users_spec.rb`: test sui ruoli tradotti nell'elenco e nel form.

### Già in italiano (verificato)
- Devise (`devise-i18n`), Administrate (`administrate.it.yml` completo), messaggi di validazione, date e orari (`rails-i18n`),
  attributi del modello, lingua predefinita `it` e fuso `Rome`.

## 2026-12-12 — Fix: tema chiaro in Administrate dopo la navigazione con Turbo

### Corretto
- `lib/assets/stylesheets/administrate_dark.css`: aprendo "Nuovo utente" o "Modifica" con un clic, Turbo Drive
  riaggiungeva `administrate/application.css` **dopo** il tema scuro, che veniva sovrascritto (nella pagina caricata la
  prima volta quel CSS risultava collegato con un indirizzo `blob:` e Turbo non lo riconosceva come già presente).
  Ora ogni selettore ha il prefisso `html`, così pesa di più dell'equivalente di Administrate e vince a prescindere
  dall'ordine di caricamento. Non si usa il nesting CSS: `:is()` darebbe a tutta la lista il peso del selettore più forte.
- `app/views/fields/password/_form.html.erb` (override di Administrate): campi password con
  `autocomplete="new-password"` e senza valore precompilato. Prima Chromium inseriva le credenziali salvate
  dell'amministratore nei form "Nuovo utente" e "Modifica", con il rischio di assegnare la password dell'amministratore
  a un altro utente.
- `spec/requests/admin/users_spec.rb`: test su `autocomplete="new-password"`.

## 2026-12-12 — README e licenza

### Modificato
- `LICENCE.md`: licenza MIT in italiano e inglese, con indice. Mantenuti anno, titolare (CESI CGIL Friuli Venezia Giulia)
  e intestazione dell'autore. Rimossi il testo inglese duplicato e l'immagine del logo, il cui percorso
  (`assets/20260716_075201_davosky-logo.svg`) non esiste nel progetto. Aggiunta una nota: in caso di discrepanze fa
  fede il testo inglese.
- `README.md`: il file precedente descriveva un altro progetto (Fitupe). Riscritto per Delatrix con scopo e flusso,
  funzionalità, stack, sviluppo locale, test, struttura e una guida di deploy su AlmaLinux 9 + Apache + Phusion Passenger
  (pacchetti, PostgreSQL, Ruby con rbenv, variabili d'ambiente, virtual host, SELinux, HTTPS con certbot, Solid Queue
  come servizio systemd, procedura di aggiornamento).

## 2026-12-12 — HTTPS in produzione

### Modificato
- `config/environments/production.rb`: attivati `config.assume_ssl = true` e `config.force_ssl = true`
  (cookie `secure`, Strict-Transport-Security, URL generati in https).
- `README.md` (deploy, HTTPS): `certbot --apache --redirect`. Con `assume_ssl` Rails considera HTTPS ogni richiesta e
  non reindirizza l'HTTP, quindi il redirect lo fa Apache sulla porta 80. Aggiunta la verifica con `curl -I`.

## 2026-12-12 — Test: copertura estesa e misurata

### Aggiunto
- Gemma `simplecov` (solo test), configurata in `spec/spec_helper.rb` con copertura dei branch; `/coverage/` in `.gitignore`.
- `spec/requests/sessions_spec.rb`: login con username in maiuscolo o con spazi, nessun flash sulla pagina di login,
  nessun link di registrazione o recupero password, blocco dopo 5 tentativi falliti, rifiuto di un account bloccato,
  logout.
- `spec/requests/welcome_spec.rb`: saluto, barra di navigazione, `lang="it"` e `data-theme="dark"`, flash con `auto-dismiss`.
- `spec/controllers/application_controller_spec.rb`: redirect con avviso quando Pundit nega l'accesso
  (aggiunto `Devise::Test::ControllerHelpers` in `spec/support/devise.rb`).
- `spec/policies/application_policy_spec.rb`: tutto negato per default.
- `spec/seeds/seeds_spec.rb`: i seeds creano l'amministratore fittizio e sono idempotenti.
- `spec/models/user_spec.rb`: normalizzazione di username ed email, formato e lunghezza dello username, email non
  valida, conferma password, `full_name`.
- `spec/requests/admin/users_spec.rb`: un operatore non può modificare né eliminare, pagina di dettaglio, pulsante
  elimina solo sulle righe degli altri utenti, errori di validazione.

### Risultato
- 58 test, 0 falliti. Copertura delle righe 95,4%, dei branch 100%: modelli, policy, controller e dashboard al 100%.
  Restano scoperte solo `ApplicationJob` e `ApplicationMailer`, classi base generate da Rails e non ancora usate.
  RuboCop e Brakeman puliti.

## 2026-12-12 — Pulizia da audit di sovra-ingegnerizzazione (ponytail-audit)

### Rimosso
- `app/views/pwa/manifest.json.erb` e `service-worker.js`: le route PWA sono commentate, quindi non venivano mai serviti.
- `config/locales/en.yml` ("Hello world") e `config/locales/devise.en.yml`: le lingue disponibili sono solo `[:it]`.
- `app/javascript/controllers/hello_controller.js`: l'esempio generato da Rails, mai usato.
- `app/assets/stylesheets/application.css`: conteneva solo commenti ma veniva caricato in ogni pagina tramite
  `stylesheet_link_tag :app`.

### Semplificato
- `app/views/fields/select/_show.html.erb`: era identico a `_index`, ora lo richiama.
- `app/javascript/controllers/auto_dismiss_controller.js`: rimosso il valore `delay`, che nessuno impostava; ritardo
  fisso di 1,5 s.

### Non applicato (in attesa di decisione)
- Kamal/Docker/Thruster (`config/deploy.yml`, `.kamal/`, `Dockerfile`, `bin/kamal`, `bin/thrust`, …), `jbuilder` e
  `image_processing`: oggi non sono usati, ma CLAUDE.md li elenca tra le gemme del progetto.
- `ApplicationMailer` e i layout mailer: base standard di Rails, mantenuta.

## 2026-12-12 — Test nella CI

### Modificato
- `config/ci.rb` (`bin/ci`): aggiunti i passaggi "Tests: Prepare database" (`RAILS_ENV=test bin/rails db:prepare`) e
  "Tests: RSpec". Prima la CI eseguiva solo stile e controlli di sicurezza, senza test.
- `.github/workflows/ci.yml`:
  - nuovo job `test` con un servizio PostgreSQL 17: prepara il database, compila Tailwind ed esegue RSpec;
  - trigger dei push corretto da `master` a `main`, il ramo principale del repository (prima i push non avviavano la CI).

### Verifica
- `bin/ci`: tutti i passaggi superati (RuboCop, bundler-audit, importmap audit, Brakeman con `--exit-on-warn`,
  58 test RSpec, 0 falliti). Copertura 95,4% delle righe, 100% dei branch.

## 2026-12-12 — graphify-out ignorato da git

### Modificato
- `.gitignore`: aggiunto `/graphify-out/` (grafo, report, cache e manifest di graphify), generato in locale e
  rigenerabile con `/graphify`.
