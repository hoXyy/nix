{ lib, pkgs, ... }: {
  home.packages = with pkgs; [
    eza # ls
    fd # find
    dust # du
  ];

  # rg (grep -r)
  programs.ripgrep.enable = true;

  # z / cd with frecency; `cd` itself is replaced, `cdi` opens an fzf picker
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = [ "--cmd cd" ];
  };

  # Syntax-highlighted git diffs
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true; # n / N jump between files in a diff
      line-numbers = true;
    };
  };

  programs.zsh = {
    enable = true;
    # Apps started from Steam inherit SHELL=/bin/bash, which doesn't exist on NixOS
    # and breaks anything that shells out via $SHELL (lazygit, editors, ...).
    envExtra = lib.mkBefore ''
      [[ -x $SHELL ]] || export SHELL=/run/current-system/sw/bin/zsh
    '';
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.fetchFromGitHub {
          owner = "Aloxaf";
          repo = "fzf-tab";
          rev = "24105b15714bfec37989ed5c5b6e60f572253019";
          sha256 = "q26XVS/LcyZPRqDNwKKA9exgBByE0muyuNb0Bbar2lY=";
        };
      }
      {
        name = "zsh-bat";
        src = pkgs.fetchFromGitHub {
          owner = "fdellwing";
          repo = "zsh-bat";
          rev = "467337613c1c220c0d01d69b19d2892935f43e9f";
          sha256 = "0sj8dwqlnd7dz7djs6kv92vsxqai2sc2pq865r7i5lxgjxk9hfsd";
        };
      }
      {
        name = "zsh-fzf-history-search";
        src = pkgs.fetchFromGitHub {
          owner = "joshskidmore";
          repo = "zsh-fzf-history-search";
          rev = "35df458f7d9478fa88c74af762dcd296cdfd485d";
          sha256 = "6UWmfFQ9JVyg653bPQCB5M4jJAJO+V85rU7zP4cs1VI=";
        };
      }
      {
        name = "zsh-autosuggestions";
        src = pkgs.fetchFromGitHub {
          owner = "jumbojett";
          repo = "zsh-autosuggestions-plugin";
          rev = "61b63fcf55f1f6f9e8dded0746cd55719de6848e";
          sha256 = "06ll445kwcxw3y690wgxkybhrnrdbcac8kimmh7f0nayr70az42r";
        };
      }
    ];

    history = {
      append = true;
      saveNoDups = true;
      ignoreDups = true;
      ignoreSpace = true;
      share = true;
      ignoreAllDups = true;
      findNoDups = true;
      size = 5000;
    };

    shellAliases = {
      nix-rebuild = "nh os switch /home/hoxi/nixos-config";
      lg = "lazygit";

      # eza listings, mirroring CachyOS's fish config
      ls = "eza -al --color=always --group-directories-first --icons=always"; # preferred listing
      la = "eza -a --color=always --group-directories-first --icons=always"; # all files and dirs
      ll = "eza -l --color=always --group-directories-first --icons=always"; # long format
      lt = "eza -aT --color=always --group-directories-first --icons=always"; # tree listing
      "l." = "eza -a | grep -e '^\\.'"; # show only dotfiles
    };

    initContent = ''
      WORDCHARS=''${WORDCHARS//[\/.-]/}

      # Ctrl+Left / Ctrl+Right: jump by word
      bindkey '^[[1;5D' backward-word
      bindkey '^[[1;5C' forward-word

      # Ctrl+Backspace: delete the word before the cursor
      bindkey '^H' backward-kill-word

      # Ctrl+Delete: delete the word after the cursor
      bindkey '^[[3;5~' kill-word
    '';
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    presets = [ "pure-preset" ];
  };
}
