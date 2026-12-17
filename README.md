# obsidian-config

My Obsidian settings, plugins and themes, so any vault on any machine can be set up the same way.

## Use it on a vault

No `git` or login needed:

```bash
curl -L https://github.com/vidu171/obsidian-config/archive/refs/heads/main.tar.gz | tar xz

./obsidian-config-main/apply.sh /path/to/vault             # one vault (or list several)
./obsidian-config-main/apply.sh --all /path/to/vaults      # every vault inside a folder
```

Or clone it, then `git pull && ./apply.sh ...` whenever it changes.

- **`--all <folder>`** treats every non-hidden subfolder as a vault, including ones never opened in Obsidian. It skips this repo and its backups if they sit in that folder. Both forms can be mixed in one run.
- Pointing the single-vault form at a folder of vaults by mistake is caught: it skips and suggests `--all`.

- **Close Obsidian on those vaults first, or reload it straight afterwards** (command palette → *Reload app without saving*). Otherwise Obsidian can write its in-memory settings back over the new files.
- **Files with the same name are replaced.** The previous versions are saved in `obsidian-config-backups/<timestamp>/<vault>/`, next to this folder.
- `vault-files/` (the templates and `00-inbox/`) is only added where missing, so a template you've edited inside a vault is kept. Delete it there to get the repo's version on the next run. Notes are never overwritten.
- `--owner UID:GID` sets file ownership afterwards, e.g. `--owner 99:100` for a vault served by a container.
- If plugins show as disabled, turn off **Settings → Community plugins → Restricted mode**. For Ignis, see [below](#ignis-obsidian-in-the-browser).
- Needs `bash`: macOS, Linux, or Git Bash / WSL on Windows.

## Ignis (Obsidian in the browser)

[Ignis](https://github.com/Nystik-gh/ignis) keeps its own list of files and of enabled plugins, so settings applied on disk don't show up until it picks them up. After `apply.sh`, in **each vault**:

1. Command palette → **Refresh vault from disk**, then reload the browser tab.
2. **Settings → Community plugins** → turn off **Restricted mode**.
3. Switch on **every plugin** under *Installed plugins*.
4. Press the **refresh** button next to *Installed plugins* so the list and their settings reload.

Ignis remembers which plugins are on in its own `data/plugin-config.json`, not only in the vault, so step 3 is needed once per vault even though `community-plugins.json` already lists them. On the server, use `--owner` with the container's user, e.g. `apply.sh --all vaults --owner 99:100`.

## What's in it

| Path | Holds |
| ---- | ----- |
| `.obsidian/app.json`, `appearance.json`, `core-plugins.json` | editor options, theme **Minimal**, fonts Inter and JetBrainsMono Nerd Font Mono, core plugins |
| `.obsidian/hotkeys.json` | every Cmd shortcut moved to **Ctrl**; **Ctrl+N** opens QuickAdd's *Capture* menu |
| `.obsidian/community-plugins.json`, `plugins/` | QuickAdd, Iconize, Hider, Mononote, Auto Close Oldest Tabs, Linter, with settings |
| `.obsidian/themes/`, `snippets/`, `icons/` | Minimal, Catppuccin, Atom · `editor-width.css` · Font Awesome icons for Iconize |
| `vault-files/` | the templates in `99_template/` (note, meeting, hourly scratchpad, organized note) and `00-inbox/`, which QuickAdd's choices use |

⚠️ **`community-plugins.json` is replaced**, so plugins a vault had that aren't listed here end up disabled (not deleted).

⚠️ **Fonts must be installed on the machine**, or Obsidian falls back to its defaults.

## Updating it

From the vault whose settings are the reference:

```bash
./export.sh ~/Brain
git diff                    # review before every commit: this repo is public
git commit -am "Update settings" && git push
```

🔴 **This repo is public.** `export.sh` stops with an error if any settings file looks like it holds a credential (API keys, tokens, passwords, private keys). It also drops Iconize folder icons for folders not in `vault-files/`, since folder names in a personal vault can be private. Never skip the `git diff`.

## Third-party code

The plugins and themes are other people's work, included unmodified under their licences. Their licence texts are in [`licenses/`](licenses/). Font Awesome's licence is inside `.obsidian/icons/font-awesome-regular.zip`.

| Item | Upstream | Licence |
| ---- | -------- | ------- |
| QuickAdd | [chhoumann/quickadd](https://github.com/chhoumann/quickadd) | MIT |
| Linter | [platers/obsidian-linter](https://github.com/platers/obsidian-linter) | MIT |
| Iconize | [florianwoelki/obsidian-iconize](https://github.com/florianwoelki/obsidian-iconize) | MIT |
| Hider | [kepano/obsidian-hider](https://github.com/kepano/obsidian-hider) | MIT |
| Mononote | [czottmann/obsidian-mononote](https://github.com/czottmann/obsidian-mononote) | MIT |
| Auto Close Oldest Tabs | [usero2/obsidian-plugins-auto-close-oldest-tabs](https://github.com/usero2/obsidian-plugins-auto-close-oldest-tabs) | MIT |
| Minimal theme | [kepano/obsidian-minimal](https://github.com/kepano/obsidian-minimal) | MIT |
| Catppuccin theme | [catppuccin/obsidian](https://github.com/catppuccin/obsidian) | MIT |
| Atom theme | [kognise/obsidian-atom](https://github.com/kognise/obsidian-atom) | Unlicense |
