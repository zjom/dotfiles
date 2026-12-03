# JetBrains Mono is the monospace font of all programs. TeX Gyre Heros is the
# sans-serif font on NixOS. Noto Sans has the glyphs that Heros does not have.
let
  fonts =
    { pkgs, ... }:
    {
      fonts.packages = with pkgs; [
        fira-code
        hack-font
        jetbrains-mono
        hanken-grotesk
        aileron
        tex-gyre.heros
        nerd-fonts.meslo-lg
        nerd-fonts.symbols-only
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
      ];
    };
in
{
  flake.modules.nixos.base = {
    imports = [ fonts ];

    # macOS has no fontconfig.
    fonts.fontconfig.defaultFonts = {
      monospace = [ "JetBrains Mono" ];
      sansSerif = [
        "TeX Gyre Heros"
        "Noto Sans"
      ];
      serif = [ "Noto Serif" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  flake.modules.darwin.base = fonts;
}
