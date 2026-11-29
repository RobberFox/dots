#!/bin/sh

COMPILATION_DIR="$HOME/Compilation/"
mkdir -p $COMPILATION_DIR

echo "=============="
echo "Dotfiles Setup"
echo "=============="
echo

# Basic packages
sudo apt install xorg xinit libx11-dev libsecret-1-0 cmake psmisc acpi htop xinput pulseaudio alsa-utils fzf zip xclip sxiv rename build-essential ccache fd-find ripgrep python3 lua5.4 pipx npm zathura zathura-djvu flameshot krita inkscape firefox-esr mpv xserver-xephyr cmus libreoffice-calc
# sudo apt install texlive-full

# JetBrainsMono font
mkdir -p $HOME/.local/share/fonts/
cd $HOME/.local/share/fonts
curl -L https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.tar.xz --output JetBrainsMono.tar.xz
unxz JetBrainsMono.tar.xz && tar -xf JetBrainsMono.tar && rm JetBrainsMono.tar
fc-cache -fv

# xkb-switch
cd $COMPILATION_DIR
sudo apt install libxkbfile-dev
git clone https://github.com/sergei-mironov/xkb-switch.git && cd xkb-switch
mkdir build && cd build
cmake ..
make
sudo make install

# trash-cli
pipx install trash-cli

# nvim
sudo npm install -g tree-sitter-cli
cd $COMPILATION_DIR
sudo apt-get install ninja-build gettext cmake unzip curl
git clone https://github.com/neovim/neovim && cd neovim
git checkout stable
make CMAKE_BUILD_TYPE=RelWithDebInfo
cd build && cpack -G DEB && sudo dpkg -i nvim-linux-x86_64.deb
sudo dpkg -i nvim-linux-x86_64.deb

# kitty
curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin

mkdir -p ~/.local/share/applications/
ln -sf ~/.local/kitty.app/bin/kitty ~/.local/kitty.app/bin/kitten ~/.local/bin/
cp ~/.local/kitty.app/share/applications/kitty.desktop ~/.local/share/applications/
cp ~/.local/kitty.app/share/applications/kitty-open.desktop ~/.local/share/applications/
sed -i "s|Icon=kitty|Icon=$(readlink -f ~)/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png|g" ~/.local/share/applications/kitty*.desktop
sed -i "s|Exec=kitty|Exec=$(readlink -f ~)/.local/kitty.app/bin/kitty|g" ~/.local/share/applications/kitty*.desktop
echo 'kitty.desktop' > ~/.config/xdg-terminals.list

# awesomewm
sudo apt build-dep awesome
sudo apt install lua5.1 libxcb-xfixes0-dev luajit libluajit-5.1-dev
cd $COMPILATION_DIR
git clone https://github.com/awesomeWM/awesome.git && cd awesome
CMAKE_ARGS="-DLUA_EXECUTABLE=/usr/bin/luajit -DLUA_LIBRARY=/usr/lib/x86_64-linux-gnu/libluajit-5.1.so.2 -DLUA_INCLUDE_DIR=/usr/include/luajit-2.1" make package
cd build && sudo dpkg -i awesome-*.deb

# Other software
cd $HOME
RESULT=$(curl -s https://api.github.com/repos/obsidianmd/obsidian-releases/releases/latest | grep "browser_download_url.*deb")
DOWNLOAD_LINK=$(echo $RESULT | cut -d : -f 2,3 | tr -d \")
curl -L $DOWNLOAD_LINK --output Obsidian.deb

curl -L https://discord.com/api/download?platform=linux --output Discord.deb

sudo dpkg -i Obsidian.deb Discord.deb && rm Obsidian.deb Discord.deb

# Links
sudo mkdir -p /usr/share/xsessions/
sudo cp ~/dots/awesome.desktop /usr/share/xsessions/

ln -sf ~/dots/nvimFox ~/.config/nvim
ln -sf ~/dots/AwesomeFox ~/.config/awesome
ln -sf ~/dots/KittyFoxy ~/.config/kitty
ln -sf ~/dots/zathuraFox ~/.config/zathura
ln -sf ~/dots/X11 ~/.config/X11

ln -sf ~/dots/.xsessionrc ~/.xsessionrc
ln -sf ~/dots/.fdignore ~/.fdignore

ln -sf ~/dots/.bashrc ~/.bashrc
touch ~/.obsidian_key.sh
