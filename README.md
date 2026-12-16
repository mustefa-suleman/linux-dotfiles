# linux-dotfiles

The shell, editor and terminal configuration I use every day on Linux.

## What's here

| File | What it does |
|---|---|
| [`.bashrc`](.bashrc) | Bash: 100k-line timestamped history written after every command, systemd and libvirt aliases, fzf file and history pickers, a password picker that clears the clipboard after 45 s, AWS EC2 helpers (`ec2ssh`, `ec2j`), git-aware prompt that turns red as root |
| [`.inputrc`](.inputrc) | Readline: case-insensitive menu completion, colored completion, history search on Up/Down |
| [`.vimrc`](.vimrc) | Vim for servers, where vi is the editor that is always there |
| [`.config/tmux/tmux.conf`](.config/tmux/tmux.conf) | tmux: `C-Space` prefix, vi copy mode, Alt+hjkl pane focus, Wayland clipboard, popups |
| [`.config/alacritty/alacritty.toml`](.config/alacritty/alacritty.toml) | Terminal |
| [`.doom.d/`](.doom.d) | Doom Emacs: evil mode, org capture and refile, vterm, TRAMP tuned for editing files on remote servers, Ansible and YAML support, abbrevs for `systemctl` and `ansible-doc` |

`.bashrc` passes `shellcheck`.

## Install

The files are managed with a bare git repository: `$HOME` is the work tree, so there are no symlinks and no install script.

```bash
git clone --bare https://github.com/mustefa-suleman/linux-dotfiles.git "$HOME/.dotfiles"
alias dots='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
dots config status.showUntrackedFiles no
dots checkout          # move any conflicting files out of the way first
```

After that, `dots status`, `dots add`, `dots commit` work like normal git.

Alacritty starts Bash as a login shell, so `~/.bash_profile` should source `~/.bashrc`:

```bash
[[ -f ~/.bashrc ]] && source ~/.bashrc
```

## Related

- [rocky-pi-monitor](https://github.com/mustefa-suleman/rocky-pi-monitor): out-of-band monitoring for a Proxmox homelab on a Raspberry Pi 5 running Rocky Linux.

## License

[MIT](LICENSE)
