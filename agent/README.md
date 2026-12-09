# ShoalBash maintenance

ShoalBash configures interactive Bash on Debian, Ubuntu, and Linux Mint.
Keep the two language versions aligned on behavior.

- `install.sh` installs APT dependencies, ble.sh, NVM, and Node.js LTS, then
  copies the configuration and adds managed blocks to the user's startup files.
- `files/portable-loader.bash` loads Bash completion, ble.sh, and the shell
  configuration for interactive Bash. `files/fish-equivalent.bash` defines the
  prompt, Bash settings, aliases, and key handlers. The `.blerc` and
  `.inputrc` snippets configure ble.sh and Readline.
- `files/fish-functions/` contains the three commands invoked through fish.
  Leave the Bash `.` builtin available for sourcing scripts.
- Keep installed paths and legacy managed blocks compatible with upgrades.
  Keep machine-specific aliases and credentials out of the public tree.

Run the smoke test as a regular user with `bash tests/smoke.sh en` for the
English version or `bash tests/smoke.sh it` for the Italian version. It uses
a temporary home and stubs for APT, ble.sh, and NVM, then checks fresh
installation, reinstallation, legacy blocks, and interactive Bash startup.
The installer also supports direct execution from stdin, as used in the README
`curl | bash` commands. Derive installed-file paths from `BASH_SOURCE[0]`.

Check Bash and fish syntax and whitespace before committing.

```bash
set -e
bash -n install.sh
bash -n tests/smoke.sh
for file in files/*.bash files/*.blerc; do bash -n "$file"; done
for file in files/fish-functions/*.fish; do fish --no-config -n "$file"; done
git diff --check
```

Update the README and this guide when installation, supported platforms,
managed paths, or verification commands change.
