#!/usr/bin/env bash
# install.sh — Install pure-vim configuration and optional tooling
# Usage: ./install.sh [--legacy|--modern] [--tools] [--check] [--upgrade]
#
#   Auto-detect: works with Vim 8.0+
#   --modern   Force the adaptive vimrc (default, Vim 8.0+)
#   --legacy   Accepted for compatibility; same adaptive vimrc
#   --tools    Install language tooling via system package manager
#   --check    Show current install status and Vim version
#   --upgrade  Pull latest release and re-run install

set -euo pipefail

PURE_VIM_VERSION="1.0.0"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VIM_DIR="${HOME}/.vim"
FORCE_LEGACY=false
FORCE_MODERN=false
INSTALL_TOOLS=false
CHECK_MODE=false
UPGRADE_MODE=false

# ---------- Argument parsing ----------
for arg in "$@"; do
  case "$arg" in
    --legacy) FORCE_LEGACY=true ;;
    --modern) FORCE_MODERN=true ;;
    --tools)  INSTALL_TOOLS=true ;;
    --check)  CHECK_MODE=true ;;
    --upgrade) UPGRADE_MODE=true ;;
    --version) echo "pure-vim install.sh v${PURE_VIM_VERSION}"; exit 0 ;;
    --help|-h)
      cat <<'USAGE'
Usage: ./install.sh [OPTIONS]

Options:
  --modern   Force adaptive vimrc (Vim 8.0+, default)
  --legacy   Accepted for compatibility (same vimrc)
  --tools    Install recommended language tooling (fzf, bat, ripgrep, etc.)
  --check    Show current pure-vim install status and Vim version detection
  --upgrade  Pull the latest release from GitHub and re-install
  --version  Show install script version
  --help     Show this help message

Auto-detection:
  The adaptive vimrc works with Vim 8.0 through 9.x. Only Vim 7.x is unsupported.

Examples:
  ./install.sh                    # auto-detect, install config
  ./install.sh --legacy           # compatibility flag (same result)
  ./install.sh --modern --tools   # force adaptive config + install tools
  ./install.sh --check            # show status without installing
  ./install.sh --upgrade          # update to latest release
USAGE
      exit 0
      ;;
  esac
done

# ---------- Upgrade mode ----------
if [[ "$UPGRADE_MODE" == true ]]; then
  echo "[pure-vim] Upgrading to latest release ..."
  cd "$REPO_DIR"
  git fetch --tags origin >/dev/null 2>&1 || true
  LATEST_TAG=$(git describe --tags $(git rev-list --tags --max-count=1) 2>/dev/null || echo "")
  if [[ -z "$LATEST_TAG" ]]; then
    echo "[pure-vim] No release tags found. Pulling latest main ..."
    git pull origin main
  else
    echo "[pure-vim] Checking out latest release: ${LATEST_TAG}"
    git checkout "$LATEST_TAG"
  fi
  echo "[pure-vim] Re-running install ..."
  exec "$REPO_DIR/install.sh" "$@"
fi

# ---------- Check mode ----------
if [[ "$CHECK_MODE" == true ]]; then
  echo "=== pure-vim status check ==="
  if command -v vim >/dev/null 2>&1; then
    VIM_VERSION=$(vim --version | head -1 | sed -n 's/.*Vi IMproved \([0-9.]\+\).*/\1/p')
    echo "Detected Vim: ${VIM_VERSION}"
    major=$(echo "$VIM_VERSION" | cut -d. -f1)
    if [[ "$major" -ge 8 ]]; then
      echo "Supported: yes (Vim 8.0+)"
    else
      echo "Supported: no (Vim 7.x is not supported)"
    fi
  else
    echo "Vim not found in \$PATH"
  fi

  if [[ -L "${VIM_DIR}/vimrc" ]]; then
    TARGET=$(readlink -f "${VIM_DIR}/vimrc" 2>/dev/null || readlink "${VIM_DIR}/vimrc")
    echo "Current ~/.vim/vimrc -> ${TARGET}"
    if [[ "$TARGET" == *"vimrc-vim-8.2" ]]; then
      echo "Installed version: legacy symlink (points to adaptive vimrc)"
    else
      echo "Installed version: adaptive vimrc"
    fi
  elif [[ -f "${VIM_DIR}/vimrc" ]]; then
    echo "Current ~/.vim/vimrc: regular file (not managed by pure-vim)"
  else
    echo "Current ~/.vim/vimrc: not installed"
  fi

  if [[ -d "${REPO_DIR}/.git" ]]; then
    CURRENT_REF=$(git -C "$REPO_DIR" describe --tags --always 2>/dev/null || git -C "$REPO_DIR" rev-parse --short HEAD)
    echo "pure-vim repo at: ${REPO_DIR} (${CURRENT_REF})"
  fi
  exit 0
fi

# ---------- Vim version detection ----------
VIM_VERSION=""
LEGACY=false
if [[ "$FORCE_LEGACY" == true ]]; then
  LEGACY=true
elif [[ "$FORCE_MODERN" == true ]]; then
  LEGACY=false
elif command -v vim >/dev/null 2>&1; then
  VIM_VERSION=$(vim --version | head -1 | sed -n 's/.*Vi IMproved \([0-9.]\+\).*/\1/p')
  major=$(echo "$VIM_VERSION" | cut -d. -f1)
  if [[ "$major" -lt 8 ]]; then
    echo "[pure-vim] WARNING: Detected Vim ${VIM_VERSION}; pure-vim needs Vim 8.0 or newer."
    echo "[pure-vim] Press Ctrl+C to abort, or Enter to continue anyway..."
    read -r
  fi
  echo "[pure-vim] Auto-detected Vim ${VIM_VERSION} — using adaptive vimrc (Vim 8.0+)."
else
  echo "[pure-vim] Vim not found in \$PATH — will install adaptive vimrc."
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
    PKGS[nixfmt]='nixfmt'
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
VIMRC_SRC="${REPO_DIR}/vimrc"
if [[ "$LEGACY" == true ]]; then
  echo "[pure-vim] --legacy is no longer needed: one vimrc now adapts to Vim 8.0+"
fi
echo "[pure-vim] Using ${VIMRC_SRC}"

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
if true; then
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
