# Manutenzione di ShoalBash

ShoalBash configura Bash interattivo su Debian, Ubuntu e Linux Mint.
Mantieni lo stesso comportamento nelle due versioni linguistiche.

- `install.sh` installa le dipendenze APT, ble.sh, NVM e Node.js LTS,
  copia la configurazione e aggiunge blocchi gestiti ai file di avvio.
- `files/portable-loader.bash` carica Bash completion, ble.sh e la
  configurazione interattiva. `files/fish-equivalent.bash` definisce il
  prompt, le impostazioni Bash, gli alias e le scorciatoie. I frammenti
  `.blerc` e `.inputrc` configurano ble.sh e Readline.
- `files/fish-functions/` contiene i tre comandi richiamati tramite fish.
  Lascia disponibile il comando integrato `.` di Bash per caricare gli script.
- Mantieni compatibili i percorsi installati e i blocchi delle versioni
  precedenti. Tieni gli alias delle macchine personali e le credenziali
  fuori dal repository pubblico.

Esegui il test da utente normale con `bash tests/smoke.sh it` per l'italiano
o `bash tests/smoke.sh en` per l'inglese. Usa una home temporanea e simula
APT, ble.sh e NVM per verificare la prima installazione, la reinstallazione,
i blocchi della versione precedente e l'avvio di Bash interattivo.

Controlla la sintassi Bash e fish e gli spazi prima del commit.

```bash
set -e
bash -n install.sh
bash -n tests/smoke.sh
for file in files/*.bash files/*.blerc; do bash -n "$file"; done
for file in files/fish-functions/*.fish; do fish --no-config -n "$file"; done
git diff --check
```

Aggiorna il README e questa guida quando cambiano l'installazione, le
piattaforme supportate, i percorsi gestiti o i comandi di verifica.
