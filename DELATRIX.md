# Delatrix

## Scopo

Lo scopo di questa applicazione è di ricevere, ordinare e visualizzare dati ottenuti da vari comandi bash per il controllo della sicurezza e della salute dei server esposti alla rete pubblica

## Flusso

- sui server vengono lanciati comandi via bash i cui risultati vengono salvati in file di testo
- i server mandano regolarmente questi file di testo che contengono i report in una casella di posta specifica
- l'applicazione scarica i file di testo contenuti nella casella elettronica in locale
- l'applicazione legge i file di testo, li traduce in forma leggibile ad un essere umano
- l'applicazione ordina i vari tipi di dati ad es. sicurezza, aggiornamenti, anomalie, disfunzioni, crash ecc.
- l'applicazione aggirna la dashboard principale con gli ultimi dati
- l'applicazione tiene lo storico di tutti gli avvenimenti
- l'applicazione crea una dasbord che contiene gli eventi nel tempo
- l'allpicazione crea le statistiche degli eventi e raggruppa il tutto per server e tipologia evento

## Step 1

1. Crea la struttura per l'accesso alla applicazione usando la gemma devise.
2. Il nome del modello è User
3. I campi per User sono:

- username: string (Nome Utente)
- first_name: string (Nome)
- last_name: string (Cognome)
- region: string (Regione)
- province: string (Provincia)
- admin: boolean (Amministratore)
- regular: boolean (Operatore)

1. Il campo da usare per il login e username (non email come di default in devise).
2. Non dare la possibilità agli utenti di registrarsi, solo gli amministratori possono creare gli utenti.
3. Crea le view di devise.
4. Crea una pagina di benvenuto ed impostala come pagina principale

## Step 2

1. Crea uno scaffold chiamato LogMail
2. Crea le procedure necessarie per poter scaricare la posta elettronica e sopratutto gli allegati dei vari messaggi
della casella descritta nel file .env
3. Tutti gli allegati vengono salvati nella tabella apposita del database come campo text
4. La struttura della tabella segue queste direttive:

- log_code: integer (Codice Log)
- server_fqdn: string (fqdn del server da cui arriva il log, lo ricavi dall soggetto della mail)
- server_ip: string (fqdn del server da cui arriva il log, lo ricavi dall soggetto della mail)
- log_date: date (la data del log)

1. Il soggetto della mail viene ricevuto nella forma seguente:
"fail2ban - 88.41.156.158 - multi.cgil-fvg.net - 13-12-2026: fail2ban.log" da ndove ricavi IP, FQDN e Data
2. L'allegato e in formato testo (fail2ban.log)

## Step 2.1

Crea una pagina summary.html.erb

Ricava un riassunto dal file di log ed inserisci, ordinato per jail:

- numero totale di tentativi di attacco
- numero server bannati
- numero server sbannati
- indirizzo IP più insistente
- tipologia del tentativo di attacco
- jail con maggiori tentativi di attacco

Inserisci un nuovo bottone con la dicitura "Riassunto" che apre la pagina summary nello steso frame turbo dove comlpaiono i log.
