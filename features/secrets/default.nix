# Secrets, encrypted with sops and age in secrets/secrets.yaml. The keys that can
# decrypt the file are in .sops.yaml. No plaintext secret is stored in this
# repository or in the Nix store.
#
# On each machine, create an age key one time, add its public key to
# .sops.yaml, and run `sops updatekeys secrets/secrets.yaml` on a machine that
# can already decrypt the file:
#
#   mkdir -p ~/.config/sops/age; and age-keygen -o ~/.config/sops/age/keys.txt
#
# Run a command with the secrets in its environment:
#
#   with-secrets <command> [args...]
#
# Edit the secrets with `sops secrets/secrets.yaml`.
{
  flake.modules.homeManager.secrets =
    { pkgs, ... }:
    {

      home.packages = [
        pkgs.sops
        pkgs.age
      ];

      # sops looks for the key in ~/Library/Application Support on macOS. This
      # variable gives all hosts the same path.
      programs.fish.shellInit = ''
        set -q SOPS_AGE_KEY_FILE; or set -gx SOPS_AGE_KEY_FILE ~/.config/sops/age/keys.txt

        function with-secrets --description "Run a command with the secrets of the checkout in its environment"
            if not test -d "$DOTFILES"
                echo "with-secrets: no checkout at $DOTFILES" >&2
                return 1
            end
            sops exec-env $DOTFILES/secrets/secrets.yaml (string join ' ' -- (string escape -- $argv))
        end
      '';
    };
}
