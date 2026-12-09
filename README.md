# ShoalBash

The interactive feel of fish with Bash syntax. ShoalBash configures Bash on
Debian, Ubuntu, and Linux Mint with autosuggestions, syntax highlighting,
completion, a `boxfish` prompt, `fzf` search, and keyboard shortcuts.

[Versione italiana](https://github.com/vroby65/shoalbash/tree/italiano)

## Installation

To install directly with `curl`, download and run the installer as a regular
user.

```bash
curl -fsSL https://raw.githubusercontent.com/vroby65/shoalbash/main/install.sh | bash
```

For the Italian installer messages, use the `italiano` branch.

```bash
curl -fsSL https://raw.githubusercontent.com/vroby65/shoalbash/italiano/install.sh | bash
```

You can also clone the repository and run the installer locally.

```bash
git clone https://github.com/vroby65/shoalbash.git
cd shoalbash
./install.sh
exec bash
```

The script uses `sudo` to install APT packages. `exec bash` starts Bash in
the current session. Your default shell is managed separately.

To install on another machine, copy the folder and run the same installer.

```bash
scp -r shoalbash user@host:~/
ssh -t user@host '~/shoalbash/install.sh'
```

## What the installer does

- Installs APT dependencies, `ble.sh`, NVM, and the Node.js LTS release.
- Adds managed blocks to `~/.bashrc`, `~/.blerc`, and `~/.inputrc`.
- Saves the files it replaces under `~/.config/bash/backups/`.
- Supports repeat runs without duplicating managed blocks.
- Recognizes blocks from earlier Bash Fish Portable installations.
- Installs the fish functions that Bash calls through `t`, `git-ac`, and
  `update-zig`.

Install optional applications such as Ollama, Aider, Kitty, OpenCode, `tgpt`,
`runpy`, and `bfetch` separately. The installer lists missing commands at
the end.

`t` uses Ollama to generate Python code and `runpy` to execute it. `t -y`
and its alias `z` execute the code without confirmation. `git-ac` sends the
staged diff to `tgpt` to propose a commit message.

The installer follows the official instructions for
[ble.sh](https://github.com/akinomyoga/ble.sh) and
[NVM](https://github.com/nvm-sh/nvm).
