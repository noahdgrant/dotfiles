#!/usr/bin/env bash
# Set up a fresh Ubuntu desktop (24.04 LTS or newer, x86_64).
#
#   ./install.sh                   every default section
#   ./install.sh rust embedded     only the sections you name
#   ./install.sh --list            show the sections
#
# Safe to run again: it skips or updates what is already there.
set -uo pipefail

DOTFILES=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DEFAULT_SECTIONS=(base dotfiles rust node python neovim cloud docker embedded ai desktop)
OPTIONAL_SECTIONS=(i3 extras android)

ZEPHYR_SDK_VERSION=0.17.0
ARM_GCC_VERSION=10.3-2021.10
NVM_VERSION=0.41.0
KICAD_PPA=ppa:kicad/kicad-10.0-releases

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# ---------------------------------------------------------------- helpers

have() { command -v "$1" >/dev/null 2>&1; }

# Install packages. If the batch fails, install one at a time so that a single
# renamed package does not block the rest.
apt_install() {
    sudo apt-get install -y "$@" && return 0
    local pkg missing=()
    for pkg in "$@"; do
        sudo apt-get install -y "$pkg" || missing+=("$pkg")
    done
    [ ${#missing[@]} -eq 0 ] && return 0
    echo "Could not install: ${missing[*]}" >&2
    return 1
}

snap_install() {
    snap list "$1" >/dev/null 2>&1 || sudo snap install "$@"
}

download() { curl -fL --retry 3 --progress-bar -o "$2" "$1"; }

# add_apt_repo NAME KEY_URL "URL SUITE COMPONENT"
add_apt_repo() {
    local name=$1 key_url=$2 repo=$3 tmp ext=gpg
    tmp=$(mktemp)
    download "$key_url" "$tmp" || return 1
    grep -q 'BEGIN PGP' "$tmp" && ext=asc
    sudo install -D -m 0644 "$tmp" "/etc/apt/keyrings/$name.$ext"
    rm -f "$tmp"
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/$name.$ext] $repo" |
        sudo tee "/etc/apt/sources.list.d/$name.list" >/dev/null
    if ! sudo apt-get update; then
        # A broken source would stop every later apt command.
        sudo rm -f "/etc/apt/sources.list.d/$name.list"
        return 1
    fi
}

codename() { . /etc/os-release && echo "$VERSION_CODENAME"; }

# Link one stow package into $HOME, moving any existing file out of the way.
link_package() {
    local pkg=$1 file rel target
    while IFS= read -r file; do
        rel=${file#"$DOTFILES/$pkg/"}
        target=$HOME/$rel
        if { [ -e "$target" ] || [ -L "$target" ]; } &&
            [ "$(readlink -f "$target")" != "$(readlink -f "$file")" ]; then
            mv "$target" "$target.pre-dotfiles"
            echo "Moved existing ~/$rel to ~/$rel.pre-dotfiles"
        fi
    done < <(find "$DOTFILES/$pkg" -type f)
    stow -d "$DOTFILES" -t "$HOME" --restow "$pkg"
}

# ---------------------------------------------------------------- sections

install_base() {
    sudo apt-get update
    sudo apt-get upgrade -y
    apt_install \
        build-essential pkg-config autoconf automake libtool cmake ninja-build gettext \
        git git-lfs git-delta curl wget ca-certificates gnupg openssh-client \
        software-properties-common unzip zip xz-utils zstd \
        tmux vim stow xclip ripgrep fd-find jq tree universal-ctags cscope tldr \
        python3 python3-venv python3-dev python3-pip python3-tk pipx python-is-python3 \
        lua5.4 luarocks default-jdk maven protobuf-compiler libssl-dev \
        sqlite3 pandoc poppler-utils graphviz qrencode socat nmap net-tools wireguard
}

install_dotfiles() {
    have stow || apt_install stow
    # These must be real directories, or stow links the whole directory into this
    # repo and new SSH keys would end up in it.
    mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.ssh"
    chmod 700 "$HOME/.ssh"

    local pkg tool
    for pkg in bash shell git ssh tmux nvim ghostty vim; do
        link_package "$pkg"
    done
    for tool in dev-env dev-emb; do
        ln -sfn "$DOTFILES/tools/$tool" "$HOME/.local/bin/$tool"
    done

    if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
        git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
    fi
    if have tmux; then
        "$HOME/.tmux/plugins/tpm/bin/install_plugins" ||
            echo "Press prefix + I inside tmux to install the plugins."
    fi
}

install_rust() {
    # Libraries needed to build desktop apps with Tauri.
    apt_install build-essential pkg-config libssl-dev libwebkit2gtk-4.1-dev \
        libxdo-dev libayatana-appindicator3-dev librsvg2-dev

    if ! have rustup; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
    fi
    rustup default stable
    rustup toolchain install nightly --profile minimal
    rustup component add clippy rustfmt rust-analyzer rust-src llvm-tools-preview
    rustup target add thumbv7m-none-eabi thumbv7em-none-eabi thumbv7em-none-eabihf \
        x86_64-unknown-linux-musl

    # An existing config may name sccache as the wrapper before it is installed.
    RUSTC_WRAPPER="" cargo install --locked \
        sccache cargo-sweep cargo-deny cargo-generate cargo-binutils flip-link ast-grep
}

install_node() {
    export NVM_DIR="$HOME/.nvm"
    if [ ! -s "$NVM_DIR/nvm.sh" ]; then
        # PROFILE=/dev/null: .bashrc already loads nvm.
        curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/v$NVM_VERSION/install.sh" |
            PROFILE=/dev/null bash
    fi
    # nvm does not work under "set -eu".
    set +eu
    . "$NVM_DIR/nvm.sh" || return 1
    nvm install --lts || return 1
    nvm alias default 'lts/*' || return 1
    npm install -g @googleworkspace/cli
}

install_python() {
    if ! have uv; then
        curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
    fi
    # Remove links left behind by tools whose environments are gone.
    if [ -d "$HOME/.local/bin" ]; then
        find "$HOME/.local/bin" -xtype l -lname '*/.local/share/uv/tools/*' -delete
    fi
    local tool
    for tool in west pyocd pylink-square python-can ruff pytest pgcli yamllint codespell \
        gitlint gcovr checkov clang-format shellcheck-py actionlint-py; do
        uv tool install "$tool"
    done
}

install_neovim() {
    apt_install ripgrep fd-find make gcc unzip curl xclip
    local tmp dir="$HOME/.local/opt"
    tmp=$(mktemp -d)
    download https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz \
        "$tmp/nvim.tar.gz"
    mkdir -p "$dir" "$HOME/.local/bin"
    rm -rf "$dir/nvim-linux-x86_64"
    tar -xzf "$tmp/nvim.tar.gz" -C "$dir"
    ln -sfn "$dir/nvim-linux-x86_64/bin/nvim" "$HOME/.local/bin/nvim"
    rm -rf "$tmp"
    "$HOME/.local/bin/nvim" --version | head -n 1
}

install_cloud() {
    add_apt_repo github-cli https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        "https://cli.github.com/packages stable main"
    add_apt_repo google-cloud-sdk https://packages.cloud.google.com/apt/doc/apt-key.gpg \
        "https://packages.cloud.google.com/apt cloud-sdk main"
    add_apt_repo hashicorp https://apt.releases.hashicorp.com/gpg \
        "https://apt.releases.hashicorp.com $(codename) main"
    apt_install gh google-cloud-cli kubectl terraform unzip

    # gh wrapper that picks the account from git config (gh.account).
    mkdir -p "$HOME/.local/bin"
    ln -sfn "$DOTFILES/tools/gh" "$HOME/.local/bin/gh"

    if ! have tflint; then
        local tmp
        tmp=$(mktemp -d)
        download https://github.com/terraform-linters/tflint/releases/latest/download/tflint_linux_amd64.zip \
            "$tmp/tflint.zip"
        unzip -o "$tmp/tflint.zip" -d "$HOME/.local/bin"
        rm -rf "$tmp"
    fi
}

install_docker() {
    add_apt_repo docker https://download.docker.com/linux/ubuntu/gpg \
        "https://download.docker.com/linux/ubuntu $(codename) stable"
    apt_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker "$USER"
}

install_embedded() {
    apt_install \
        cmake ninja-build gperf ccache dfu-util device-tree-compiler openocd stlink-tools \
        qemu-system-arm qemu-system-x86 picocom screen gdb-multiarch gcc-multilib g++-multilib \
        gcc-avr libsdl2-dev libmagic1 file bear cppcheck clang-format clang-tidy bluez curl
    sudo usermod -aG dialout,plugdev "$USER"

    local tmp
    mkdir -p "$HOME/.cache"
    tmp=$(mktemp -d -p "$HOME/.cache")

    if [ ! -d "$HOME/zephyr-sdk-$ZEPHYR_SDK_VERSION" ]; then
        download "https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v$ZEPHYR_SDK_VERSION/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz" \
            "$tmp/zephyr-sdk.tar.xz"
        tar -xJf "$tmp/zephyr-sdk.tar.xz" -C "$HOME"
        "$HOME/zephyr-sdk-$ZEPHYR_SDK_VERSION/setup.sh" -h -c
    fi

    if [ ! -d "/opt/gcc/gcc-arm-none-eabi-$ARM_GCC_VERSION" ]; then
        download "https://developer.arm.com/-/media/Files/downloads/gnu-rm/$ARM_GCC_VERSION/gcc-arm-none-eabi-$ARM_GCC_VERSION-x86_64-linux.tar.bz2" \
            "$tmp/arm-gcc.tar.bz2"
        sudo mkdir -p /opt/gcc
        sudo tar -xjf "$tmp/arm-gcc.tar.bz2" -C /opt/gcc
    fi

    if ! have nrfutil; then
        download https://files.nordicsemi.com/artifactory/swtools/external/nrfutil/executables/x86_64-unknown-linux-gnu/nrfutil \
            "$tmp/nrfutil"
        sudo install -m 0755 "$tmp/nrfutil" /usr/local/bin/nrfutil
    fi

    if ! have arduino-cli; then
        curl -fsSL https://raw.githubusercontent.com/arduino/arduino-cli/master/install.sh |
            sudo BINDIR=/usr/local/bin sh
    fi
    rm -rf "$tmp"
}

install_ai() {
    if ! have claude; then
        curl -fsSL https://claude.ai/install.sh | bash
    fi
    if ! have opencode && [ ! -x "$HOME/.opencode/bin/opencode" ]; then
        curl -fsSL https://opencode.ai/install | bash -s -- --no-modify-path
    fi
}

install_desktop() {
    apt_install vlc fontconfig software-properties-common
    snap_install ghostty --classic

    if ! { sudo add-apt-repository -y "$KICAD_PPA" && sudo apt-get update; }; then
        sudo add-apt-repository -y --remove "$KICAD_PPA"
        echo "No KiCad PPA for this release. Installing Ubuntu's KiCad." >&2
    fi
    apt_install kicad

    echo "wireshark-common wireshark-common/install-setuid boolean true" |
        sudo debconf-set-selections
    apt_install wireshark
    sudo usermod -aG wireshark "$USER"

    if ! have google-chrome; then
        local tmp
        tmp=$(mktemp -d)
        download https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb \
            "$tmp/chrome.deb"
        chmod 755 "$tmp"
        apt_install "$tmp/chrome.deb"
        rm -rf "$tmp"
    fi

    snap_install code --classic
    snap_install obsidian --classic
    snap_install freecad

    if ! have tailscale; then
        curl -fsSL https://tailscale.com/install.sh | sh
    fi

    local fonts="$HOME/.local/share/fonts/JetBrainsMono"
    if [ ! -d "$fonts" ]; then
        local archive
        archive=$(mktemp)
        download https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
            "$archive"
        mkdir -p "$fonts"
        tar -xJf "$archive" -C "$fonts"
        rm -f "$archive"
        fc-cache -f
    fi
}

install_i3() {
    apt_install i3 i3blocks i3lock xss-lock dex suckless-tools network-manager-gnome \
        pulseaudio-utils stow
    snap_install ghostty --classic
    mkdir -p "$HOME/.config"
    link_package i3
}

install_extras() {
    apt_install gnucash audacity obs-studio
    # Steam needs multiverse and 32-bit packages.
    sudo dpkg --add-architecture i386
    sudo add-apt-repository -y multiverse
    sudo apt-get update
    apt_install steam-installer
    snap_install discord

    if ! have zoom; then
        local tmp
        tmp=$(mktemp -d)
        download https://zoom.us/client/latest/zoom_amd64.deb "$tmp/zoom.deb"
        chmod 755 "$tmp"
        apt_install "$tmp/zoom.deb"
        rm -rf "$tmp"
    fi
}

install_android() {
    snap_install android-studio --classic
}

# ---------------------------------------------------------------- main

usage() {
    echo "Usage: install.sh [section...]"
    echo "Default sections:  ${DEFAULT_SECTIONS[*]}"
    echo "Optional sections: ${OPTIONAL_SECTIONS[*]}"
}

main() {
    case "${1:-}" in
        -h | --help | --list)
            usage
            return 0
            ;;
    esac

    if [ "$(id -u)" -eq 0 ]; then
        echo "Run this as your own user, not with sudo." >&2
        return 1
    fi

    local sections=("$@") section failed=()
    [ ${#sections[@]} -gt 0 ] || sections=("${DEFAULT_SECTIONS[@]}")
    for section in "${sections[@]}"; do
        if ! declare -F "install_$section" >/dev/null; then
            echo "Unknown section: $section" >&2
            usage >&2
            return 1
        fi
    done

    for section in "${sections[@]}"; do
        printf '\n==> %s\n' "$section"
        # A subshell, so that a failure ends this section and not the whole run.
        (
            set -e
            "install_$section"
        )
        [ $? -eq 0 ] || failed+=("$section")
    done

    echo
    if [ ${#failed[@]} -gt 0 ]; then
        echo "Failed sections: ${failed[*]}"
        echo "Fix the cause, then run: $0 ${failed[*]}"
    else
        echo "All sections finished."
    fi
    cat <<'EOF'

Left for you to do:
  - Log out and back in (new groups and PATH).
  - SSH keys: copy them to ~/.ssh, or make new ones and add them to GitHub.
  - Sign in: gh auth login, gcloud auth login, claude, tailscale up.
  - Install by hand: SEGGER J-Link, nRF Connect for Desktop, STM32CubeIDE, T3 Code.
EOF
    [ ${#failed[@]} -eq 0 ]
}

main "$@"
