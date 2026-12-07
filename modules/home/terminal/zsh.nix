{
  flake.modules.homeManager.zsh = { pkgs, osConfig, ... }: {
    home.packages = with pkgs; [
      pure-prompt
    ];

    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      history = {
        size = 10000;
        save = 10000;
        ignoreDups = true;
      };

      shellAliases = {
        rebuild-switch =  "sudo ${if pkgs.stdenv.isDarwin then "darwin-rebuild" else "nixos-rebuild"} switch --flake ~/ishtar#${osConfig.networking.hostName}";
        rebuild-check =  "sudo ${if pkgs.stdenv.isDarwin then "darwin-rebuild" else "nixos-rebuild"} check --flake ~/ishtar#${osConfig.networking.hostName}";
        rez = "source ~/.zshrc";
        tx = "tuxedo";
        jst = "jj st";
        jlg = "jj log";
        jcm = "jj commit -m";
      };

      initContent = ''
        bindkey -r "^L"

        if [ -n "$REX_BIN_DIR" ]; then
          export PATH="$REX_BIN_DIR:$PATH"
        fi

        # if command -v tmux &> /dev/null && [ -z "$TMUX" ]; then
        #   tmux attach-session -t default || tmux new-session -s default
        # fi

        zstyle ':prompt:pure:environment:nix-shell' show no
        export VIRTUAL_ENV_DISABLE_PROMPT=1
        export DIRENV_LOG_FORMAT=""
        export SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt"

        nix_shell_prompt_info() {
          if [[ -n "$IN_NIX_SHELL" || -n "$DIRENV_DIR" ]]; then
            local shell_name="''${NIX_SHELL_NAME}"
            if [[ -z "$shell_name" ]]; then
              shell_name="nix"
            fi

            echo "%F{blue}($shell_name)%f "
          fi
        }

        fpath+=(${pkgs.pure-prompt}/share/zsh/site-functions)
        autoload -U promptinit
        promptinit
        prompt pure
        PURE_PROMPT_SYMBOL="λ"

        eval "$(direnv hook zsh)"
        PROMPT='$(nix_shell_prompt_info)'$PROMPT
      '';
    };
  };
}
