# Delatrix

Delatrix raccoglie i report di sicurezza e salute dei server esposti sulla rete pubblica,
li traduce in un linguaggio semplice e li ordina nel tempo, per server e per tipologia di evento.

## Indice

- [Scopo e flusso](#scopo-e-flusso)
- [Funzionalità](#funzionalità)
- [Stack tecnico](#stack-tecnico)
- [Sviluppo locale](#sviluppo-locale)
- [Test e qualità del codice](#test-e-qualità-del-codice)
- [Struttura del progetto](#struttura-del-progetto)
- [Deploy in produzione](#deploy-in-produzione)
- [Licenza](#licenza)

## Scopo e flusso

1. Sui server vengono eseguiti comandi bash (tipo logwatch) che salvano i risultati in file di testo.
2. I server inviano regolarmente questi report a una casella di posta dedicata.
3. Delatrix scarica i report dalla casella, li legge e li traduce in forma comprensibile.
4. Gli eventi vengono classificati per categoria (sicurezza, aggiornamenti, accessi, anomalie, crash, …).
5. La dashboard mostra gli ultimi dati, lo storico degli eventi e le statistiche per server e tipologia.

Vedi [DELATRIX.md](DELATRIX.md) per le specifiche e lo stato di avanzamento.

## Funzionalità

Già disponibili:

- **Accesso con nome utente** (Devise): non c'è registrazione pubblica né recupero password via email;
  l'account si blocca per 30 minuti dopo 5 tentativi falliti e la password deve avere almeno 12 caratteri.
- **Ruoli**: `admin` (Amministratore) e `regular` (Operatore), con autorizzazioni gestite da Pundit.
- **Pannello di amministrazione** su `/admin` (Administrate), accessibile solo agli amministratori:
  creazione, modifica ed eliminazione degli utenti. Un amministratore non può eliminare se stesso.
- **Interfaccia** in italiano, con tema scuro (daisyUI) anche nel pannello di amministrazione e icone Font Awesome Free.

In sviluppo: lettura dei report dalla posta, classificazione degli eventi, dashboard e statistiche.

## Stack tecnico

| Componente | Tecnologia |
|---|---|
| Linguaggio | Ruby 4.0.10 |
| Framework | Rails 8.1 |
| Database | PostgreSQL |
| Frontend | Hotwire (Turbo + Stimulus), importmap — **nessuna dipendenza da Node** |
| CSS | Tailwind CSS 4 (CLI standalone) + daisyUI 5 (`app/assets/tailwind/daisyui.mjs`) |
| Icone | Font Awesome Free 7 (`vendor/assets/fonts/fontawesome/`) |
| Autenticazione / Autorizzazione | Devise / Pundit |
| Amministrazione | Administrate |
| Job in background, cache, cable | Solid Queue, Solid Cache, Solid Cable |
| Test | RSpec, FactoryBot, Capybara |
| Deploy | AlmaLinux + Apache + Phusion Passenger |

## Sviluppo locale

### Requisiti

- Ruby 4.0.10 (es. con `rbenv install 4.0.10`)
- PostgreSQL

### Variabili d'ambiente

In sviluppo e nei test sono lette dal file `.env` (con `dotenv-rails`), che **non va mai committato**:

```bash
DATABASE_HOST=localhost
DATABASE_USER=...
DATABASE_PASSWORD=...

# Casella IMAP da cui scaricare i log (SSL sulla porta 993)
LOGMAIL_ADDRESS=...
LOGMAIL_USERNAME=...
LOGMAIL_PASSWORD=...
LOGMAIL_IMAP=imap.example.net
LOGMAIL_CRYPT=SSL
LOGMAIL_PORT=993
```

### Avvio

```bash
bin/setup            # installa le gemme e prepara il database
bin/dev              # avvia Rails e il watcher di Tailwind su http://localhost:3000
```

### Scaricare i log dalla posta

```bash
bin/rails log_mails:fetch   # scarica le mail non lette, salva gli allegati, le segna come lette e le sposta in log_letti
```

Ogni log importato ha già il suo riassunto per jail fail2ban (tabella `jail_summaries`). Per i log importati prima
che il riassunto esistesse: `bin/rails log_mails:summarize`.

In produzione lo stesso lavoro gira ogni 15 minuti con `LogMailFetchJob` (`config/recurring.yml`).
Le mail con un soggetto non riconosciuto restano non lette e vengono segnalate nel log di Rails.

### Utenti

- **Sviluppo**: l'utente amministratore reale va creato a mano e le sue credenziali non devono mai finire nel repository:

  ```bash
  bin/rails runner 'User.create!(username: "...", first_name: "...", last_name: "...",
                                 role: "admin", password: "...", password_confirmation: "...")'
  ```

- **Test / demo**: `bin/rails db:seed` crea l'amministratore fittizio `utente` / `pAssword1234567`.

## Test e qualità del codice

```bash
bundle exec rspec          # test
bundle exec rubocop        # stile
bundle exec brakeman       # analisi di sicurezza
bundle exec bundler-audit check --update   # gemme con vulnerabilità note
```

## Struttura del progetto

```text
app/
  controllers/        # controller (solo logica HTTP); admin/ = pannello Administrate
  dashboards/         # dashboard di Administrate
  models/             # modelli
  policies/           # policy Pundit
  views/              # view ERB; fields/ = override dei campi di Administrate
  javascript/         # controller Stimulus
  assets/tailwind/    # sorgenti Tailwind + daisyUI
lib/assets/stylesheets/administrate_dark.css   # tema scuro del pannello /admin
vendor/assets/fonts/fontawesome/               # Font Awesome Free
spec/                 # test RSpec
changelog/CHANGELOG.md
```

## Deploy in produzione

Ambiente di riferimento: **AlmaLinux 9** con **Apache** e **Phusion Passenger Community Edition**.
I comandi vanno eseguiti come `root` (o con `sudo`) dove non indicato diversamente.

### 1. Pacchetti di sistema

```bash
dnf install -y epel-release
dnf config-manager --set-enabled crb
dnf install -y git gcc gcc-c++ make patch \
  openssl-devel readline-devel zlib-devel libyaml-devel libffi-devel \
  postgresql-server postgresql-contrib libpq-devel \
  httpd mod_ssl
```

### 2. PostgreSQL

```bash
postgresql-setup --initdb
systemctl enable --now postgresql
```

`config/database.yml` in produzione si collega con l'utente `comare` ai database `comare_production`,
`comare_production_cache`, `comare_production_queue` e `comare_production_cable`, con la password presa da
`DELATRIX_DATABASE_PASSWORD`:

```bash
sudo -u postgres createuser --pwprompt --createdb comare
```

Verifica in `/var/lib/pgsql/data/pg_hba.conf` che le connessioni locali usino `scram-sha-256`, poi
`systemctl reload postgresql`.

### 3. Utente applicativo e Ruby

```bash
useradd --create-home --shell /bin/bash delatrix
chmod 711 /home/delatrix
sudo -iu delatrix
```

Come utente `delatrix`:

```bash
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
echo 'eval "$(~/.rbenv/bin/rbenv init - bash)"' >> ~/.bashrc && source ~/.bashrc
rbenv install 4.0.10 && rbenv global 4.0.10
```

### 4. Codice dell'applicazione

```bash
mkdir -p /var/www/delatrix && chown delatrix: /var/www/delatrix   # come root
```

Come utente `delatrix`:

```bash
git clone <url-del-repository> /var/www/delatrix
cd /var/www/delatrix
bundle config set --local deployment true
bundle config set --local without "development test"
bundle install
```

### 5. Variabili d'ambiente di produzione

In produzione `.env` **non** viene letto (`dotenv-rails` è solo in sviluppo e test).
Crea `/etc/delatrix/delatrix.env`, leggibile solo da root e dall'utente applicativo:

```bash
mkdir -p /etc/delatrix
cat > /etc/delatrix/delatrix.env <<'ENV'
RAILS_ENV=production
RAILS_MASTER_KEY=<contenuto di config/master.key>
DATABASE_HOST=localhost
DELATRIX_DATABASE_PASSWORD=<password dell'utente comare>
LOGMAIL_IMAP=<server IMAP>
LOGMAIL_PORT=993
LOGMAIL_CRYPT=SSL
LOGMAIL_USERNAME=<utente della casella>
LOGMAIL_PASSWORD=<password della casella>
ENV
chown root:delatrix /etc/delatrix/delatrix.env
chmod 640 /etc/delatrix/delatrix.env
```

`config/master.key` non è nel repository: va copiato sul server in modo sicuro (o usato solo come `RAILS_MASTER_KEY`).

### 6. Database e asset

Come utente `delatrix`, in `/var/www/delatrix`:

```bash
set -a; source /etc/delatrix/delatrix.env; set +a
bin/rails db:prepare           # crea e migra tutti i database (primary, cache, queue, cable)
bin/rails assets:precompile    # compila anche Tailwind/daisyUI
```

Poi crea l'amministratore con `bin/rails runner 'User.create!(...)'`, come in sviluppo.

### 7. Phusion Passenger

```bash
curl --fail -sSLo /etc/yum.repos.d/passenger.repo \
  https://oss-binaries.phusionpassenger.com/yum/definitions/el-passenger.repo
dnf install -y mod_passenger
/usr/bin/passenger-config validate-install
```

### 8. Virtual host di Apache

`/etc/httpd/conf.d/delatrix.conf` (con `chmod 600`, perché contiene segreti):

```apache
<VirtualHost *:80>
  ServerName delatrix.example.it
  DocumentRoot /var/www/delatrix/public

  PassengerAppRoot /var/www/delatrix
  PassengerAppEnv production
  PassengerRuby /home/delatrix/.rbenv/versions/4.0.10/bin/ruby
  PassengerUser delatrix
  PassengerGroup delatrix

  # Same values as /etc/delatrix/delatrix.env
  SetEnv RAILS_MASTER_KEY <...>
  SetEnv DATABASE_HOST localhost
  SetEnv DELATRIX_DATABASE_PASSWORD <...>

  <Directory /var/www/delatrix/public>
    Require all granted
    Options -MultiViews
  </Directory>

  # Asset con digest: cache lunga
  <LocationMatch "^/assets/">
    Header set Cache-Control "public, max-age=31536000, immutable"
  </LocationMatch>
</VirtualHost>
```

```bash
apachectl configtest
systemctl enable --now httpd
firewall-cmd --permanent --add-service=http --add-service=https && firewall-cmd --reload
```

**SELinux** (attivo di default su AlmaLinux): se l'app non riesce a collegarsi a PostgreSQL via TCP o non legge i file,
controlla i blocchi con `ausearch -m avc -ts recent` e abilita ciò che serve, ad esempio
`setsebool -P httpd_can_network_connect_db 1`.

### 9. HTTPS

```bash
dnf install -y certbot python3-certbot-apache
certbot --apache --redirect -d delatrix.example.it
```

In `config/environments/production.rb` sono attivi `config.force_ssl = true` (cookie `secure` e header HSTS)
e `config.assume_ssl = true`. Con `assume_ssl` Rails considera già HTTPS ogni richiesta, quindi **non** reindirizza
l'HTTP in chiaro: il redirect da `http://` a `https://` lo fa Apache, con il virtual host sulla porta 80 che
`certbot --redirect` configura. Verifica con `curl -I http://delatrix.example.it`: la risposta deve essere un `301`
verso `https://`.

### 10. Job in background (Solid Queue)

Con Passenger i job non girano dentro Puma: serve un servizio systemd dedicato.
`/etc/systemd/system/delatrix-jobs.service`:

```ini
[Unit]
Description=Delatrix Solid Queue
After=network.target postgresql.service

[Service]
User=delatrix
WorkingDirectory=/var/www/delatrix
EnvironmentFile=/etc/delatrix/delatrix.env
ExecStart=/home/delatrix/.rbenv/shims/bundle exec bin/jobs
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

```bash
systemctl daemon-reload && systemctl enable --now delatrix-jobs
```

### 11. Aggiornamenti

Come utente `delatrix`, in `/var/www/delatrix`:

```bash
git pull
set -a; source /etc/delatrix/delatrix.env; set +a
bundle install
bin/rails db:migrate
bin/rails assets:precompile
passenger-config restart-app /var/www/delatrix
sudo systemctl restart delatrix-jobs
```

## Licenza

Distribuito sotto licenza MIT, in italiano e inglese. Vedi [LICENCE.md](LICENCE.md).
