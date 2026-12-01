SHELL := /bin/bash
uname_os := $(shell uname -s)
.PHONY: os zsh tig tmux fish lazygit karabiner warp vscode claude xdg-portal
temp:
	@echo If you want help, type '`make help`'
os:
ifeq ($(uname_os),Darwin)
	$(eval os=mac)
else ifeq ($(uname_os),Linux)
	$(eval os=linux)
endif

## configuration
bash: shell/bash/.bash_profile shell/bash/.bashrc
	ln -vfs ${HOME}/.dotfiles/shell/bash/.bash_profile ~
	ln -vfs ${HOME}/.dotfiles/shell/bash/.bashrc       ~
fish: bash
	mkdir -p ~/.config/fish/
	ln -vfs ${HOME}/.dotfiles/shell/fish/config.fish  ~/.config/fish/
	ln -vs  $(HOME)/.dotfiles/shell/fish/functions    ~/.config/fish/
zsh:
	ln -vfs .dotfiles/shell/zsh/.zshrc    ~/
	ln -vfs .dotfiles/shell/zsh/.zshenv   ~/
	ln -vfs .dotfiles/shell/zsh/.zprofile ~/
	ln -vfs .dotfiles/shell/zsh/.zlogout  ~/
any: tmux tig gem less most
tmux:
	ln -vfs .dotfiles/tmux/.tmux.conf ~/
tig:
	ln -vfs .dotfiles/tig/.tigrc ~/
lazygit: os
	$(if $(shell test $(os) = "mac" && echo 1), \
		$(eval path=~/Library/Application\ Support/lazygit) \
		, \
		$(eval path=~/.config/lazygit) \
	)
	mkdir -p $(path)
	ln -vfs ~/.dotfiles/lazygit/config.yml $(path)/config.yml
claude:
	ln -vs .dotfiles/claude ~/.claude
gem:
	ln -vfs .dotfiles/.gemrc ~/
less:
	ln -vfs .dotfiles/.lesskey ~/
most:
	ln -vfs .dotfiles/.mostrc ~/
vscode: os
	$(if $(shell test $(os) = "mac" && echo 1), \
		$(eval path=~/Library/Application\ Support/Code/User) \
		, \
		$(eval path=~/.config/Code/User) \
	)
# ifeq ($(uname_os),Darwin)
# 	$(eval path=~/Library/Application\ Support/Code/User)
# else
# 	$(eval path=~/.config/Code/User)
# endif
	mkdir -p $(path)
	ln -vfs ~/.dotfiles/gui/terminals/vscode/settings.json $(path)/settings.json
	ln -vfs ~/.dotfiles/gui/terminals/vscode/keybindings.json $(path)/keybindings.json
hypr:
	ln -vfs ~/.dotfiles/gui/desktop/hypr ~/.config/
waybar:
	ln -vfs ~/.dotfiles/gui/desktop/waybar ~/.config/
xdg-portal:
	mkdir -p ~/.config/xdg-desktop-portal ~/.local/share/xdg-desktop-portal/portals
	ln -vfs ~/.dotfiles/gui/desktop/xdg-desktop-portal/hyprland-portals.conf ~/.config/xdg-desktop-portal/hyprland-portals.conf
	ln -vfs ~/.dotfiles/gui/desktop/xdg-desktop-portal/portals/gtk.portal ~/.local/share/xdg-desktop-portal/portals/gtk.portal
alacritty:
	ln -vfs ~/.dotfiles/gui/terminals/alacritty ~/.config/
linux-gui: hypr alacritty waybar xdg-portal

keyd:
	@if ! command -v keyd >/dev/null 2>&1; then \
		echo "keyd is not installed; skipping"; \
	else \
		if [ -e /etc/keyd ] || [ -L /etc/keyd ]; then \
			printf '\033[1;3;38;5;229m%s\033[0m ' "Overwrite /etc/keyd/? [yes/no] "; \
			read -r answer; \
			case "$$answer" in \
				[yY][eE][sS]) ;; \
				[nN][oO]) echo "skipped"; exit 0 ;; \
				*) echo "invalid reply; expected 'yes' or 'no'"; exit 1 ;; \
			esac; \
			sudo rm -rf /etc/keyd; \
		fi; \
		sudo ln -vfs $(HOME)/.dotfiles/key-remap/keyd /etc/keyd; \
	fi

keyd-app:
	mkdir -p ~/.config
	ln -vfsn $(HOME)/.dotfiles/key-remap/keyd-app ~/.config/keyd

## clean configuration
clean-zsh:
	-unlink ~/.zshrc
	-unlink ~/.zshenv
	-unlink ~/.zprofile
	-unlink ~/.zlogout
clean-fish:
	-unlink ~/.config/fish/config.fish
	-unlink ~/.config/fish/functions
clean-tmux:
	unlink ~/.tmux.conf
clean-tig:
	unlink ~/.tigrc
clean-lazygit: os
	$(if $(shell test $(os) = "mac" && echo 1), \
		$(eval path=~/Library/Application\ Support/lazygit/config.yml) \
		, \
		$(eval path=~/.config/lazygit/config.yml) \
	)
	-unlink $(path)
clean-gem:
	unlink ~/.gemrc
clean-less:
	unlink ~/.lesskey
clean-most:
	unlink ~/.mostrc

## other
git:
	git config --global core.editor vim
	git config --global color.ui true
	git config --global color.diff true
	git config --global push.default current
	git config --global pull.default current
	git config --global alias.wt worktree
linuxbrew:
	ruby -e "`curl -fsSL https://raw.githubusercontent.com/Linuxbrew/install/master/install`"
	brew install caskroom/cask/brew-cask
solarized:
	git clone git@github.com:seebi/dircolors-solarized.git ~/.solarized
tpm:
	@if ! [ -d tmux/plugins/tpm ]; then \
		git clone git@github.com:tmux-plugins/tpm ~/.dotfiles/tmux/plugins/tpm; \
	else \
		echo 'already cloned tpm'; \
	fi
oh-my-fish:
	curl -L https://get.oh-my.fish | fish
fzf:
	git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
cdr:
	mkdir -p ~/.cache/shell

## on Mac environment
karabiner:
	ln -vfs ~/.dotfiles/key-remap/karabiner/assets/complex_modifications/*.json ~/.config/karabiner/assets/complex_modifications
warp:
	mkdir -p ~/.warp && ln -vfs ~/.dotfiles/GUI/terminals/warp/keybindings.yaml ~/.warp
mac:
	defaults write -g ApplePressAndHoldEnabled -bool false

## version management
anyenv:
	git clone https://github.com/riywo/anyenv ~/.anyenv
	exec $(SHELL) -l
pyenv:
	-git clone https://github.com/yyuu/pyenv.git ~/.pyenv
	git clone https://github.com/yyuu/pyenv-virtualenv.git ~/.pyenv/plugins/pyenv-virtualenv
rbenv:
	[ -d $(HOME)/.rbenv ] || (echo "[38;5;190mcloning rbenv [0m"; \
		git clone https://github.com/sstephenson/rbenv.git ~/.rbenv)
	[ -d $(HOME)/.rbenv/plugins/ruby-build ] || \
		echo "[38;5;190mcloning ruby-build [0m"; \
		git clone https://github.com/sstephenson/ruby-build.git ~/.rbenv/plugins/ruby-build
nvm:
	git clone https://github.com/creationix/nvm.git ~/.nvm && cd ~/.nvm && git checkout `git describe --abbrev=0 --tags`
gvm:
	bash < <(curl -s -S -L https://raw.githubusercontent.com/moovweb/gvm/master/binscripts/gvm-installer)

gcloud:
	echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | sudo tee -a /etc/apt/sources.list.d/google-cloud-sdk.list
	curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo apt-key --keyring /usr/share/keyrings/cloud.google.gpg add -
	sudo apt-get update && sudo apt-get install google-cloud-sdk
	gcloud init
