# dotfiles / windows

Windows laptop: the same WezTerm + Neovim + Starship setup as the Mac and CachyOS, installed with
[winget](https://learn.microsoft.com/windows/package-manager/winget/). The configs themselves live
in `../shared` and are symlinked into place via `links.txt`.

## Layout

```
dotfiles/windows/
├── install.ps1         # install winget packages, the font, git/SSH settings and Caps Lock remap, then link configs
├── link.ps1            # symlink links.txt entries into place (backs up anything in the way)
├── links.txt           # repo files -> where they go on Windows
├── packages/
│   └── winget.txt      # winget package IDs
└── powershell/
    └── Microsoft.PowerShell_profile.ps1   # pwsh profile (Windows counterpart of shared/zshrc)
```

## Fresh machine

In Windows PowerShell:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned   # allow local scripts (and the pwsh profile)
winget install --id Git.Git -e
# open a new terminal so git is on PATH
git clone -c core.autocrlf=false https://github.com/MagerlinC/dotfiles $HOME\dotfiles
cd $HOME\dotfiles\windows
.\install.ps1
```

- Turn on **Developer Mode** (Settings -> System -> For developers) first, or run from an admin shell:
  Windows only lets you create symlinks with one of the two.
- Run it from an **admin** shell if you can: it lets `install.ps1` disable Windows' own `ssh-agent` service
  (see Git & SSH) and remap Caps Lock (see Keyboard). Otherwise it prints what to run instead.
- `core.autocrlf=false` keeps the shared configs byte-for-byte identical to the other machines
  (Git for Windows converts to CRLF by default).
- The repo must be at `~\dotfiles`: the shared `gitconfig` points at `~/dotfiles/shared/allowed_signers`.

## Day to day

| Task | Command |
| --- | --- |
| Edit a config | edit it in `~\dotfiles\...` (or via its linked location, same file), then `git commit` |
| Add a package | add its winget ID to `packages/winget.txt`, run `.\install.ps1 packages` |
| Track a new config | put it in `../shared` (or here if Windows-only), add a line to `links.txt`, run `.\link.ps1` |
| Re-link everything | `.\link.ps1` |
| Unlink everything | `.\link.ps1 -D` |

Anything that was in the way when linking is moved to `~\.dotfiles-backup\<timestamp>\`.

## Where things end up

| Config | Linked to |
| --- | --- |
| `shared/nvim` | `%LOCALAPPDATA%\nvim` (Neovim's config dir on Windows) |
| `shared/wezterm` | `~\.config\wezterm` (WezTerm looks there on Windows too) |
| `shared/starship.toml` | `~\.config\starship.toml` |
| `shared/gitconfig` | `~\.gitconfig` |
| `powershell/Microsoft.PowerShell_profile.ps1` | `Documents\PowerShell\` (the real Documents folder, even if OneDrive moved it) |

## Terminal: WezTerm instead of tmux

tmux has no native Windows build, so `wezterm.lua` has a Windows branch that uses WezTerm's own tabs and
panes with the same keys as `shared/tmux/tmux-keybindings.conf`: prefix `Ctrl+Space`, then `c` new tab,
`|` / `-` split, `h j k l` move between panes, `1`-`9` pick a tab, `z` zoom, `x` close pane, `[` copy mode,
`r` reload config. It also starts `pwsh` and uses the Acrylic backdrop for the transparent background.

## Keyboard

`.\install.ps1 keyboard` (part of the full install) maps Caps Lock to Escape with the system-wide
`Scancode Map` registry value, so it works in every app and on the login screen without anything running
in the background. Needs an admin shell and a restart. To undo it, from an admin shell, then restart:

```powershell
Remove-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layout" -Name "Scancode Map"
```

## Neovim notes

- `packages/winget.txt` covers what the config shells out to: ripgrep/fd (pickers), Node (Mason, `npx` for
  nvim-lint), 7-Zip (Mason unpacking), win32yank (clipboard), tree-sitter CLI, and the .NET SDK (easy-dotnet).
- nvim-treesitter compiles parsers with a C compiler. `install.ps1` installs Visual Studio Build Tools with the
  C++ workload for that; tree-sitter finds MSVC on its own, no developer prompt needed.
- First start: lazy.nvim installs the plugins, Mason the language servers. Give it a minute, then restart.

## Git & SSH

- Commits are signed with the SSH key "Github commit SSH key" from 1Password, like the other machines.
  `install.ps1 git` writes `~\.config\git\platform.gitconfig` (included from the shared `gitconfig`) with
  1Password's `op-ssh-sign.exe` path and `core.sshCommand` set to Windows' OpenSSH, which talks to 1Password's agent.
- Needs 1Password -> Settings -> Developer -> "Use the SSH agent". 1Password's agent uses the same named pipe as
  Windows' "OpenSSH Authentication Agent" service, which therefore has to be disabled.
