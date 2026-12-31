# The system registers the login shell. Home Manager configures it.
let
  loginShell = { config, ... }: {
    programs.fish.enable = true;
    environment.shells = [ config.programs.fish.package ];
  };
in
{
  flake.modules.nixos.base =
    { config, ... }:
    {
      imports = [ loginShell ];
      users.users.${config.my.username}.shell = config.programs.fish.package;
    };

  flake.modules.darwin.base =
    { config, ... }:
    {
      imports = [ loginShell ];

      # Makes /etc/zshrc and /etc/bashrc load the Nix profiles. These profiles
      # put the Home Manager environment on PATH for a login shell. Thus,
      # scripts and the fallback shell continue to work.
      programs.zsh.enable = true;
      programs.bash.enable = true;

      # nix-darwin sets `users.users.<name>.shell` only for users in
      # `knownUsers`. nix-darwin recommends that you do not put the admin user
      # in `knownUsers`. Thus, set the login shell directly.
      system.activationScripts.postActivation.text = ''
        fish=/run/current-system/sw/bin/fish
        if [ "$(dscl . -read /Users/${config.my.username} UserShell)" != "UserShell: $fish" ]; then
          echo "setting login shell of ${config.my.username} to $fish..." >&2
          dscl . -create /Users/${config.my.username} UserShell "$fish"
        fi
      '';
    };
}
