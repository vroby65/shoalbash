# ShoalBash

L'esperienza interattiva di fish con la sintassi di Bash. ShoalBash configura
Bash su Debian, Ubuntu e Linux Mint con autosuggerimenti, evidenziazione della
sintassi, completamento, prompt `boxfish`, ricerca con `fzf` e scorciatoie
da tastiera.

[English version](https://github.com/vroby65/shoalbash/tree/main)

## Installazione

Clona il branch italiano ed esegui lo script come utente normale.

```bash
git clone --branch italiano https://github.com/vroby65/shoalbash.git
cd shoalbash
./install.sh
exec bash
```

Lo script usa `sudo` per installare i pacchetti APT. `exec bash` avvia
Bash nella sessione corrente. La shell predefinita si gestisce separatamente.

Per installarlo su un'altra macchina, puoi trasferire la cartella e avviare
lo stesso script.

```bash
scp -r shoalbash utente@macchina:~/
ssh -t utente@macchina '~/shoalbash/install.sh'
```

## Comportamento

- Installa le dipendenze APT, `ble.sh`, NVM e la versione LTS di Node.js.
- Aggiunge blocchi riconoscibili a `~/.bashrc`, `~/.blerc` e `~/.inputrc`.
- Conserva i file sostituiti sotto `~/.config/bash/backups/`.
- Può essere eseguito più volte senza duplicare i blocchi gestiti.
- Riconosce i blocchi creati dalle precedenti installazioni di Bash Fish
  Portable.
- Installa le funzioni fish richiamate da Bash con `t`, `git-ac` e `update-zig`.

I programmi applicativi richiamati dagli alias, come Ollama, Aider, Kitty,
OpenCode, `tgpt`, `runpy` e `bfetch`, non vengono installati
automaticamente. Al termine lo script elenca quelli mancanti.

`t` usa Ollama per generare codice Python e `runpy` per eseguirlo. `t -y` e
il suo alias `z` eseguono il codice senza conferma. `git-ac` invia il diff in
staging a `tgpt` per proporre un messaggio di commit.

Le procedure di installazione seguono la documentazione ufficiale di
[ble.sh](https://github.com/akinomyoga/ble.sh) e
[NVM](https://github.com/nvm-sh/nvm).
