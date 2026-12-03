# LibreOffice, with dark icons.
#
# LibreOffice takes dark colours from the GTK theme, but it picks dark icons
# only on desktops that it knows, not on niri. Then the icons are black on the
# dark background. LibreOffice writes its own settings to
# registrymodifications.xcu, so the activation adds the icon theme only when the
# file has no icon theme. A theme that you pick later in Tools > Options > View
# stays. Close LibreOffice before you rebuild, because LibreOffice writes the
# file again when it closes.
{
  flake.modules.nixos.libreoffice =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.libreoffice ];

      home-manager.sharedModules = [
        (
          { lib, pkgs, ... }:
          let
            darkIcons = ''<item oor:path="/org.openoffice.Office.Common/Misc"><prop oor:name="SymbolStyle" oor:op="fuse"><value>colibre_dark</value></prop></item>'';
            registry = pkgs.writeText "registrymodifications.xcu" ''
              <?xml version="1.0" encoding="UTF-8"?>
              <oor:items xmlns:oor="http://openoffice.org/2001/registry" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
              ${darkIcons}
              </oor:items>
            '';
          in
          {
            home.activation.libreofficeDarkIcons = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
              f="$HOME/.config/libreoffice/4/user/registrymodifications.xcu"
              if [ ! -e "$f" ]; then
                run install -Dm644 ${registry} "$f"
              elif ! grep -q 'oor:name="SymbolStyle"' "$f"; then
                run sed -i 's|</oor:items>|${darkIcons}\n</oor:items>|' "$f"
              fi
            '';
          }
        )
      ];
    };
}
