#!/usr/bin/env bash
# install.sh — Install pure-vim configuration and optional tooling
# Usage: ./install.sh [--legacy] [--tools]
#   --legacy   Install the Vim 8.2 compatible version (vimrc-vim-8.2)
#              Recommended for production servers and older distros.
#   --tools    Also install language tooling via system package manager.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VIM_DIR="${HOME}/.vim"
LEGACY=false
INSTALL_TOOLS=false

# ---------- Argument parsing ----------
for arg in "$@"; do
  case "$arg" in
    --legacy) LEGACY=true ;;
    --tools)  INSTALL_TOOLS=true ;;
    --help|-h)
      echo "Usage: $0 [--legacy] [--tools]"
      echo "  --legacy  Install vimrc-vim-8.2 (production server compatible)"
      echo "  --tools   Install language tooling via system package manager"
      exit 0
      ;;
  esac
done

# ---------- Vim version detection ----------
VIM_VERSION=""
if command -v vim >/dev/null 2>&1; then
  VIM_VERSION=$(vim --version | head -1 | sed -n 's/.*Vi IMproved \([0-9.]\+\).*/\1/p')
fi

# Warn if legacy not requested but vim is old
if [[ "$LEGACY" == false ]] && [[ -n "$VIM_VERSION" ]]; then
  major=$(echo "$VIM_VERSION" | cut -d. -f1)
  minor=$(echo "$VIM_VERSION" | cut -d. -f2)
  if [[ "$major" -lt 9 ]] || { [[ "$major" -eq 9 ]] && [[ "${minor:-0}" -lt 1 ]]; }; then
    echo "[pure-vim] WARNING: Detected Vim ${VIM_VERSION}."
    echo "[pure-vim] The default vimrc requires Vim 9.1+. For Vim 8.2, run:"
    echo "             ./install.sh --legacy"
    echo "[pure-vim] Press Ctrl+C to abort, or Enter to continue anyway..."
    read -r
  fi
fi

# ---------- Package manager detection ----------
detect_pm() {
  if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    case "$ID" in
      fedora|rhel|centos|rocky|almalinux|ol) echo 'dnf' ;;
      debian|ubuntu|linuxmint|pop) echo 'apt' ;;
      arch|manjaro|endeavouros) echo 'pacman' ;;
      opensuse*|suse*) echo 'zypper' ;;
      alpine) echo 'apk' ;;
      nixos) echo 'nix' ;;
      *) echo 'unknown' ;;
    esac
    return
  fi
  if command -v nix-env >/dev/null 2>&1; then echo 'nix'; return; fi
  if command -v pacman >/dev/null 2>&1; then echo 'pacman'; return; fi
  if command -v apt-get >/dev/null 2>&1; then echo 'apt'; return; fi
  if command -v dnf >/dev/null 2>&1; then echo 'dnf'; return; fi
  if command -v yum >/dev/null 2>&1; then echo 'yum'; return; fi
  if command -v zypper >/dev/null 2>&1; then echo 'zypper'; return; fi
  if command -v apk >/dev/null 2>&1; then echo 'apk'; return; fi
  if command -v brew >/dev/null 2>&1; then echo 'brew'; return; fi
  echo 'unknown'
}

PM="$(detect_pm)"

# ---------- Tool package names by distro ----------
declare -A PKGS

case "$PM" in
  nix)
    PKGS[fzf]='fzf'
    PKGS[bat]='bat'
    PKGS[rg]='ripgrep'
    PKGS[fd]='fd'
    PKGS[delta]='delta'
    PKGS[ctags]='universal-ctags'
    PKGS[shellcheck]='shellcheck'
    PKGS[shfmt]='shfmt'
    PKGS[nixfmt]='nixfmt-rfc-style'
    PKGS[alejandra]='alejandra'
    PKGS[yamllint]='yamllint'
    PKGS[ansible-lint]='ansible-lint'
    PKGS[taplo]='taplo'
    PKGS[ruff]='ruff'
    PKGS[black]='black'
    PKGS[go]='go'
    PKGS[golangci-lint]='golangci-lint'
    PKGS[rustfmt]='rustfmt'
    PKGS[clang-format]='clang-tools'
    PKGS[cmake]='cmake'
    PKGS[nodejs]='nodejs'
    PKGS[eslint]='eslint'
    PKGS[prettier]='prettier'
    PKGS[stylua]='stylua'
    PKGS[lua-ls]='lua-language-server'
    PKGS[jq]='jq'
    PKGS[nixd]='nixd'
    ;;
  pacman)
    PKGS[fzf]='fzf'
    PKGS[bat]='bat'
    PKGS[rg]='ripgrep'
    PKGS[fd]='fd'
    PKGS[delta]='delta'
    PKGS[ctags]='ctags'
    PKGS[shellcheck]='shellcheck'
    PKGS[shfmt]='shfmt'
    PKGS[yamllint]='yamllint'
    PKGS[taplo]='taplo'
    PKGS[ruff]='ruff'
    PKGS[black]='black'
    PKGS[go]='go'
    PKGS[rustfmt]='rustfmt'
    PKGS[clang-format]='clang'
    PKGS[cmake]='cmake'
    PKGS[nodejs]='nodejs'
    PKGS[prettier]='prettier'
    PKGS[stylua]='stylua'
    PKGS[jq]='jq'
    ;;
  apt)
    PKGS[fzf]='fzf'
    PKGS[bat]='bat'
    PKGS[rg]='ripgrep'
    PKGS[fd]='fd-find'
    PKGS[delta]='delta'
    PKGS[ctags]='universal-ctags'
    PKGS[shellcheck]='shellcheck'
    PKGS[shfmt]='shfmt'
    PKGS[yamllint]='yamllint'
    PKGS[taplo]='taplo'
    PKGS[ruff]='ruff'
    PKGS[black]='black'
    PKGS[go]='golang-go'
    PKGS[clang-format]='clang-format'
    PKGS[cmake]='cmake'
    PKGS[nodejs]='nodejs'
    PKGS[prettier]='prettier'
    PKGS[jq]='jq'
    ;;
  dnf|yum)
    PKGS[fzf]='fzf'
    PKGS[bat]='bat'
    PKGS[rg]='ripgrep'
    PKGS[fd]='fd-find'
    PKGS[delta]='delta'
    PKGS[ctags]='ctags'
    PKGS[shellcheck]='ShellCheck'
    PKGS[shfmt]='shfmt'
    PKGS[yamllint]='yamllint'
    PKGS[go]='golang'
    PKGS[clang-format]='clang-tools-extra'
    PKGS[cmake]='cmake'
    PKGS[nodejs]='nodejs'
    PKGS[jq]='jq'
    ;;
  zypper)
    PKGS[fzf]='fzf'
    PKGS[bat]='bat'
    PKGS[rg]='ripgrep'
    PKGS[fd]='fd'
    PKGS[delta]='delta'
    PKGS[ctags]='ctags'
    PKGS[shellcheck]='shellcheck'
    PKGS[shfmt]='shfmt'
    PKGS[yamllint]='yamllint'
    PKGS[go]='go'
    PKGS[clang-format]='clang'
    PKGS[cmake]='cmake'
    PKGS[nodejs]='nodejs'
    PKGS[jq]='jq'
    ;;
  apk)
    PKGS[fzf]='fzf'
    PKGS[bat]='bat'
    PKGS[rg]='ripgrep'
    PKGS[fd]='fd'
    PKGS[delta]='delta'
    PKGS[ctags]='ctags'
    PKGS[shellcheck]='shellcheck'
    PKGS[shfmt]='shfmt'
    PKGS[yamllint]='yamllint'
    PKGS[go]='go'
    PKGS[clang-format]='clang-extra-tools'
    PKGS[cmake]='cmake'
    PKGS[nodejs]='nodejs'
    PKGS[jq]='jq'
    ;;
  brew)
    PKGS[fzf]='fzf'
    PKGS[bat]='bat'
    PKGS[rg]='ripgrep'
    PKGS[fd]='fd'
    PKGS[delta]='delta'
    PKGS[ctags]='universal-ctags'
    PKGS[shellcheck]='shellcheck'
    PKGS[shfmt]='shfmt'
    PKGS[yamllint]='yamllint'
    PKGS[taplo]='taplo'
    PKGS[ruff]='ruff'
    PKGS[black]='black'
    PKGS[go]='go'
    PKGS[golangci-lint]='golangci-lint'
    PKGS[rustfmt]='rustfmt'
    PKGS[clang-format]='llvm'
    PKGS[cmake]='cmake'
    PKGS[nodejs]='node'
    PKGS[prettier]='prettier'
    PKGS[stylua]='stylua'
    PKGS[jq]='jq'
    ;;
  *)
    echo "[pure-vim] Unknown package manager. Tool installation skipped."
    ;;
esac

# ---------- Install functions ----------
install_tools() {
  if [[ "$PM" == 'unknown' ]]; then
    echo "[pure-vim] Cannot detect package manager. Install these tools manually:"
    echo "  fzf, bat, ripgrep, fd, delta, shellcheck, shfmt"
    echo "  yamllint, taplo, ruff, black, go, rustfmt, clang-format"
    echo "  nodejs, prettier, stylua, jq"
    return
  fi

  echo "[pure-vim] Detected package manager: $PM"

  local to_install=()
  for key in "${!PKGS[@]}"; do
    local pkg="${PKGS[$key]}"
    local bin="$key"
    case "$key" in
      rg) bin='rg' ;;
      fd) bin='fd' ;;
      ctags) bin='ctags' ;;
      rustfmt) bin='rustfmt' ;;
      clang-format) bin='clang-format' ;;
      lua-ls) bin='lua-language-server' ;;
    esac

    if ! command -v "$bin" >/dev/null 2>&1; then
      to_install+=("$pkg")
    fi
  done

  if [[ ${#to_install[@]} -eq 0 ]]; then
    echo "[pure-vim] All requested tools already installed."
    return
  fi

  echo "[pure-vim] Installing: ${to_install[*]}"

  case "$PM" in
    nix)
      if command -v nix-env >/dev/null 2>&1; then
        for pkg in "${to_install[@]}"; do
          nix-env -iA "nixpkgs.${pkg}" || echo "[pure-vim] Failed to install ${pkg}"
        done
      else
        echo "[pure-vim] nix-env not available. Tools not installed."
      fi
      ;;
    pacman)
      sudo pacman -S --needed --noconfirm "${to_install[@]}"
      ;;
    apt)
      sudo apt-get update
      sudo apt-get install -y "${to_install[@]}"
      ;;
    dnf)
      sudo dnf install -y "${to_install[@]}"
      ;;
    yum)
      sudo yum install -y "${to_install[@]}"
      ;;
    zypper)
      sudo zypper install -y "${to_install[@]}"
      ;;
    apk)
      sudo apk add "${to_install[@]}"
      ;;
    brew)
      brew install "${to_install[@]}"
      ;;
  esac
}

# ---------- Main ----------
echo "[pure-vim] Installing from ${REPO_DIR} ..."

# Determine which vimrc to use
if [[ "$LEGACY" == true ]]; then
  VIMRC_SRC="${REPO_DIR}/vimrc-vim-8.2"
  echo "[pure-vim] Using Vim 8.2 compatible config (vimrc-vim-8.2)"
else
  VIMRC_SRC="${REPO_DIR}/vimrc"
  echo "[pure-vim] Using modern Vim 9.1+ config (vimrc)"
fi

# Backup existing ~/.vim/vimrc if present and not already a symlink
if [[ -f "${VIM_DIR}/vimrc" && ! -L "${VIM_DIR}/vimrc" ]]; then
    mv "${VIM_DIR}/vimrc" "${VIM_DIR}/vimrc.bak.$(date +%s)"
    echo "[pure-vim] Backed up existing ~/.vim/vimrc"
fi

# Create ~/.vim/ if needed
mkdir -p "${VIM_DIR}"

# Symlink vimrc
ln -sf "$VIMRC_SRC" "${VIM_DIR}/vimrc"

# Symlink core/ and ftplugin/ directories (only for modern vimrc)
if [[ "$LEGACY" == false ]]; then
  if [[ -d "${REPO_DIR}/core" ]]; then
      [[ -e "${VIM_DIR}/core" || -L "${VIM_DIR}/core" ]] && rm -rf "${VIM_DIR}/core"
      ln -sfn "${REPO_DIR}/core" "${VIM_DIR}/core"
      echo "[pure-vim] Linked core/ modules"
  fi

  if [[ -d "${REPO_DIR}/ftplugin" ]]; then
      [[ -e "${VIM_DIR}/ftplugin" || -L "${VIM_DIR}/ftplugin" ]] && rm -rf "${VIM_DIR}/ftplugin"
      ln -sfn "${REPO_DIR}/ftplugin" "${VIM_DIR}/ftplugin"
      echo "[pure-vim] Linked ftplugin/ modules"
  fi
else
  echo "[pure-vim] Legacy mode: core/ and ftplugin/ are NOT linked."
  echo "[pure-vim] The 8.2 vimrc is self-contained and does not load modules."
fi

# Ensure persistent directories exist
mkdir -p "${HOME}/.vim/undo" "${HOME}/.vim/swap" "${HOME}/.vim/backup"

# Install tools if --tools flag passed
if [[ "$INSTALL_TOOLS" == true ]]; then
  install_tools
else
  echo "[pure-vim] Run with --tools to install language tooling (fzf, bat, ripgrep, linters, formatters)"
fi

echo "[pure-vim] Installation complete. Start Vim to use the configuration."
echo "[pure-vim] Run: vim"
