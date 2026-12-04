# LibreOffice, with dark icons and Aileron in new Writer documents.
#
# LibreOffice takes dark colours from the GTK theme, but it picks dark icons
# only on desktops that it knows, not on niri. Then the icons are black on the
# dark background. All Writer default styles (text, headings, lists, captions
# and indexes) use Aileron, which features/base/fonts.nix installs.
#
# LibreOffice writes its own settings to registrymodifications.xcu, so the
# activation adds each setting only when the file does not have it. A value that
# you pick later in Tools > Options stays. Close LibreOffice before you rebuild,
# because LibreOffice writes the file again when it closes.
{
  flake.modules.nixos.libreoffice =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.libreoffice ];

      home-manager.sharedModules = [
        (
          { lib, pkgs, ... }:
          let
            empty = pkgs.writeText "registrymodifications.xcu" ''
              <?xml version="1.0" encoding="UTF-8"?>
              <oor:items xmlns:oor="http://openoffice.org/2001/registry" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
              </oor:items>
            '';
            writerFont = name: {
              path = "/org.openoffice.Office.Writer/DefaultFont";
              inherit name;
              value = "Aileron";
            };
            settings = [
              {
                path = "/org.openoffice.Office.Common/Misc";
                name = "SymbolStyle";
                value = "colibre_dark";
              }
            ]
            ++ map writerFont [
              "Standard"
              "Heading"
              "List"
              "Caption"
              "Index"
            ];
            # LibreOffice writes each setting on its own line that starts like this.
            key = s: ''<item oor:path="${s.path}"><prop oor:name="${s.name}"'';
            item = s: ''${key s} oor:op="fuse"><value>${s.value}</value></prop></item>'';
            add = s: ''
              if ! grep -qF ${lib.escapeShellArg (key s)} "$f"; then
                run sed -i ${lib.escapeShellArg "s|</oor:items>|${item s}\\n</oor:items>|"} "$f"
              fi
            '';
          in
          {
            home.activation.libreofficeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
              f="$HOME/.config/libreoffice/4/user/registrymodifications.xcu"
              if [ ! -e "$f" ]; then
                run install -Dm644 ${empty} "$f"
              fi
              ${lib.concatMapStrings add settings}
            '';
          }
        )
      ];
    };
}
