{
  description = "pure-vim — Two vimrc versions. Optional modules. Zero plugins. Maximum capability.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        pure-vim = pkgs.stdenvNoCC.mkDerivation {
          pname = "pure-vim";
          version = "unstable-${self.shortRev or "dirty"}";
          src = self;

          installPhase = ''
            mkdir -p $out/share/pure-vim
            cp -r vimrc vimrc-vim-8.2 core ftplugin install.sh $out/share/pure-vim/
          '';

          meta = with pkgs.lib; {
            description = "Zero-plugin Vim configuration with modular language support";
            homepage = "https://github.com/stefan-hacks/pure-vim";
            license = licenses.mit;
            platforms = platforms.linux;
          };
        };
      in
      {
        packages.default = pure-vim;
        packages.pure-vim = pure-vim;

        # nix run github:stefan-hacks/pure-vim
        # Launches vim with pure-vim config for testing
        apps.default = flake-utils.lib.mkApp {
          drv = pkgs.writeShellScriptBin "pure-vim" ''
            export VIMRUNTIME=${pkgs.vim}/share/vim/vim91
            exec ${pkgs.vim}/bin/vim -u ${pure-vim}/share/pure-vim/vimrc "$@"
          '';
        };

        # nix run github:stefan-hacks/pure-vim#legacy
        # Launches vim with the Vim 8.2 compatible config
        apps.legacy = flake-utils.lib.mkApp {
          drv = pkgs.writeShellScriptBin "pure-vim-legacy" ''
            export VIMRUNTIME=${pkgs.vim}/share/vim/vim91
            exec ${pkgs.vim}/bin/vim -u ${pure-vim}/share/pure-vim/vimrc-vim-8.2 "$@"
          '';
        };

        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            vim
            # Optional but recommended tooling
            fzf
            bat
            ripgrep
            fd
            delta
            universal-ctags
            # Language tools
            shellcheck
            shfmt
            nixfmt-rfc-style
            alejandra
            nixpkgs-fmt
            statix
            yamllint
            ansible-lint
            taplo
            ruff
            black
            pyright
            go
            gopls
            golangci-lint
            rustc
            cargo
            rustfmt
            clippy
            clang-tools
            cmake
            nodejs
            eslint
            prettier
            stylua
            lua-language-server
            jq
            nixd
          ];
        };
      })
    // {
      # NixOS module
      nixosModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.programs.pure-vim;
          system = pkgs.stdenv.hostPlatform.system;
          pkg = self.packages.${system}.default;
          vimrcFile = if cfg.legacy then "vimrc-vim-8.2" else "vimrc";
        in
        {
          options.programs.pure-vim = {
            enable = lib.mkEnableOption "pure-vim — zero-plugin Vim configuration";

            legacy = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "Use the Vim 8.2 compatible vimrc instead of the modern Vim 9.1+ version.";
            };

            enableLanguageTools = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "Whether to install recommended language tooling (fzf, bat, ripgrep, linters, formatters) system-wide.";
            };
          };

          config = lib.mkIf cfg.enable {
            environment.systemPackages = [ pkgs.vim ] ++ lib.optionals cfg.enableLanguageTools (with pkgs; [
              fzf
              bat
              bat-extras.core
              ripgrep
              fd
              delta
              universal-ctags
              shellcheck
              shfmt
              nixfmt-rfc-style
              alejandra
              nixpkgs-fmt
              statix
              nixd
              yamllint
              ansible-lint
              taplo
              ruff
              black
              pyright
              go
              gopls
              golangci-lint
              rustc
              cargo
              rustfmt
              clippy
              clang-tools
              cmake
              nodejs
              eslint
              prettier
              stylua
              lua-language-server
              jq
            ]);
            environment.etc."vim/vimrc".source = "${pkg}/share/pure-vim/${vimrcFile}";
            environment.variables.EDITOR = "vim";
          };
        };

      # Home Manager module
      homeManagerModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.programs.pure-vim;
          system = pkgs.stdenv.hostPlatform.system;
          pkg = cfg.package;
          vimrcFile = if cfg.legacy then "vimrc-vim-8.2" else "vimrc";
        in
        {
          options.programs.pure-vim = {
            enable = lib.mkEnableOption "pure-vim — zero-plugin Vim configuration";

            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${system}.default;
              description = "The pure-vim package to use.";
            };

            legacy = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "Use the Vim 8.2 compatible vimrc instead of the modern Vim 9.1+ version.";
            };

            extraRuntimepaths = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              example = lib.literalExpression ''
                [ "''${config.home.homeDirectory}/.vim/custom" ]
              '';
              description = "Additional directories to prepend to Vim's runtimepath.";
            };

            enableLanguageTools = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Whether to install recommended language tooling (fzf, bat, ripgrep, linters, formatters).";
            };
          };

          config = lib.mkIf cfg.enable {
            programs.vim = {
              enable = true;
              extraConfig = ''
                " pure-vim — injected by home-manager
                let g:pure_vim_root = '${pkg}/share/pure-vim'
                source ${pkg}/share/pure-vim/${vimrcFile}
              '';
            };

            home.packages = lib.mkIf cfg.enableLanguageTools (with pkgs; [
              fzf
              bat
              ripgrep
              fd
              delta
              universal-ctags
              # Shell
              shellcheck
              shfmt
              # Nix
              nixfmt-rfc-style
              alejandra
              nixpkgs-fmt
              statix
              nixd
              # YAML / Ansible
              yamllint
              ansible-lint
              # TOML
              taplo
              # Python
              ruff
              black
              pyright
              # Go
              go
              gopls
              golangci-lint
              # Rust
              rustc
              cargo
              rustfmt
              clippy
              # C / C++
              clang-tools
              cmake
              # JS / TS
              nodejs
              eslint
              prettier
              # Lua
              stylua
              lua-language-server
              # JSON
              jq
            ]);

            # Symlink core/ and ftplugin/ so the loader can find them (modern vimrc only)
            home.file.".vim/core" = lib.mkIf (!cfg.legacy) {
              source = "${pkg}/share/pure-vim/core";
              recursive = true;
            };
            home.file.".vim/ftplugin" = lib.mkIf (!cfg.legacy) {
              source = "${pkg}/share/pure-vim/ftplugin";
              recursive = true;
            };
          };
        };
    };
}
