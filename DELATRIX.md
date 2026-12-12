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

## Step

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

Per ora fermati quà.
