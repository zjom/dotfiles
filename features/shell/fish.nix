{
  flake.modules.homeManager.fish = { osConfig, lib, ... }: {
    programs.fish = {
      enable = true;
      shellAliases = {
        c = "clear";
        clean = "sudo nix-collect-garbage -d";
        q = "exit";
        tt = "touch";
      };

      shellInit = lib.mkBefore ''
        # Programs that language toolchains install outside Nix.
        fish_add_path --global --path ~/.local/bin ~/go/bin ~/.cargo/bin

        if status is-interactive
            set -g fish_greeting
            set -g fish_key_bindings fish_vi_key_bindings
        end

        set -q DOTFILES; or set -gx DOTFILES ~/${osConfig.settings.flakeDir}
      '';
    };
  };
}
