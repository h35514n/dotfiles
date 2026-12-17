dotfiles
========

Installation (Windows)
----------------------

A PowerShell 7 approximation of the zsh setup: the zsh prompt, the `shell/git`
scripts, the git config, and the Vim config.

1. Install [scoop](https://scoop.sh) and
   [Git for Windows](https://gitforwindows.org).

2. Clone this repo

   ```powershell
   git clone --recurse-submodules https://github.com/h35514n/dotfiles "$HOME\.dotfiles"
   ```

3. Run the setup script

   ```powershell
   & "$HOME\.dotfiles\windows\setup.ps1"
   ```

   Open a new PowerShell window to load the profile.

How it works
------------

The real config files stay in the repo. `setup.ps1` writes small shim files at
the Windows config paths, and each shim only points at a repo file. Edit and
commit the repo files; the changes take effect in new sessions. Symlinks are
not used, because they need Developer Mode or admin rights.

| Windows path                              | Points at                                       |
|-------------------------------------------|-------------------------------------------------|
| `$PROFILE`                                | `windows/profile.ps1`                           |
| `~/.gitconfig`                            | `config/git/config`, then `windows/gitconfig`   |
| `~/.config/vim`                           | `vim/` (directory junction)                     |
| `~/.local/share/vim/vim-plug/autoload`    | `vim/share/vim-plug/` (directory junction)      |
| `~/_vimrc`                                | `windows/vimrc`                                 |

`setup.ps1` is safe to re-run. It also installs `vim`, `fzf`, `delta`, and
`less` with scoop if they are missing (skip with `-SkipTools`), and runs
`:PlugInstall` (skip with `-SkipPlugins`). It backs up any existing file that
is not a shim to `<file>.bak.<timestamp>`. It adds to `~/.gitconfig` and keeps
the user, signing, and credential settings already there.

Files
-----

- `profile.ps1`: prompt, vi mode, keys, aliases, and `PATH`.
  - Prompt: current directory (blue, orange in a virtualenv), then the branch
    colored by state: violet for conflicts, red for staged or unstaged changes,
    gray for untracked files, yellow for ahead/behind, green for clean. A
    detached HEAD shows `@<sha>`.
  - Vi edit mode with a block cursor in command mode and a beam cursor in
    insert mode. Up/Down and Ctrl-P/Ctrl-N search history by prefix.
    Ctrl-A/E/B/F/K work in insert mode.
  - `g` (port of `shell/git/g`), `l`, `la`, `ll`, `lla`, `..`, `...`, `md`,
    `vi` (minimal vimrc), `vin`, `pbcopy`, `pbpaste`.
  - Puts `windows/bin`, `shell/git`, and `shell/utils` first on `PATH`. Git for
    Windows runs the bash `git-*` scripts, so aliases such as `git sb` work.
  - Dot-sources `locals/config/powershell/profile.ps1` last, if present, for
    untracked machine-local settings.
- `gitconfig`: Windows-only git overrides. Sets `core.editor` to scoop's
  native Vim, because Git for Windows would otherwise start its bundled Vim,
  which does not read `~/_vimrc`. Sets `gpg.ssh.program` to the Windows
  OpenSSH `ssh-keygen`, because the Micro Focus Reflection `ssh-keygen` on
  PATH cannot sign commits. Turns off commit and tag signing, because starting
  `ssh-agent` on a VA GFE needs admin rights.
- `vimrc`: puts a real `autoload/plug.vim` first in `runtimepath`, then loads
  `vim/vimrc`. Without symlink support, git checks out
  `vim/autoload/plug.vim` as a text stub.
- `bin/pbcopy`, `bin/pbpaste`: clipboard shims for the bash git scripts.

Notes
-----

- The prompt runs one `git status` per command. Expect about 200 ms in a repo
  on a machine with endpoint scanning; most of it is process start-up.
- The prompt ignores changes inside submodule work trees
  (`--ignore-submodules=dirty`). A submodule that points at a new commit still
  shows as a change.
- Not ported: zsh plugins, `pd`, tmux, fzf shell key bindings, and the
  `rm` → `trash` alias. PSReadLine's inline history prediction stands in for
  zsh-autosuggestions.
- If scoop fails with `401 (Unauthorized)`, a `GH_TOKEN` for another GitHub
  host is set. `setup.ps1` clears it for the scoop call.
