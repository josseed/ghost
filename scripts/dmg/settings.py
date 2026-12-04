# Ventana del DMG de Ghost para dmgbuild. La usa scripts/build-release.sh:
#
#   dmgbuild -s scripts/dmg/settings.py -D app=<Ghost.app> -D root=<repo> -D icon=<AppIcon.icns> "Ghost X.Y.Z" <dmg>
#
# El fondo es scripts/dmg/background.html exportado por scripts/dmg/render.sh; el tamaño de la
# ventana y los centros de los íconos deben coincidir con los de esa página.
import os.path

app = defines["app"]  # noqa: F821 (dmgbuild define `defines`)
root = defines["root"]  # noqa: F821

files = [app]
symlinks = {"Aplicaciones": "/Applications"}
icon = defines["icon"]  # noqa: F821  (ícono del disco montado)
# dmgbuild también toma el background@2x.png de al lado y los une en un TIFF HiDPI.
background = os.path.join(root, "Assets", "dmg", "background.png")

format = "UDZO"
filesystem = "HFS+"

window_rect = ((200, 120), (640, 400))
default_view = "icon-view"
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False
show_icon_preview = False

icon_size = 120
text_size = 13
icon_locations = {
    os.path.basename(app): (170, 205),
    "Aplicaciones": (470, 205),
}
