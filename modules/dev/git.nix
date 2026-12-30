{ pkgs, ... }: {
  home-manager.users.hoxi = {
    home.packages = [ pkgs.gh ];

    programs.lazygit = {
      enable = true;
      settings.git.diffRenderers = [
        # Cycle between these with `|`. Line numbers are clickable and open the
        # file at that line in your editor.
        {
          name = "delta";
          command = ''delta --{{colorScheme}} --paging=never --hyperlinks --hyperlinks-file-link-format="lazygit-edit://{path}:{line}"'';
        }
        {
          name = "delta side-by-side";
          command = "delta --{{colorScheme}} --paging=never --side-by-side --width={{width}}";
        }
        {
          type = "rawGit";
          name = "default";
        }
      ];
    };

    programs.git = {
      enable = true;
      settings = {
        user = {
          name = "Paweł Zatoka";
          email = "github@hoxi.me";
        };

        rerere = {
          enabled = true;
        };
      };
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

    home.shellAliases.lg = "lazygit";
  };
}
