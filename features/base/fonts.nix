# JetBrains Mono is the monospace font of all programs. TeX Gyre Heros is the
# sans-serif font and TeX Gyre Pagella the serif font on NixOS. Noto Sans and
# Noto Serif have the glyphs that Heros and Pagella do not have.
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
        tex-gyre.pagella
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
      serif = [
        "TeX Gyre Pagella"
        "Noto Serif"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  flake.modules.darwin.base = fonts;
}
