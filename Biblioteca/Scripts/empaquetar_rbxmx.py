# Empaqueta los scripts del short en PaqueteRobux.rbxmx (Insertar desde archivo en Studio).
import sys
def item(cls, ref, name, src=None, kids=""):
    s = '<Item class="%s" referent="%s"><Properties><string name="Name">%s</string>' % (cls, ref, name)
    if src is not None:
        s += '<ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>' % src.replace("]]>", "]]]]><![CDATA[>")
    return s + "</Properties>" + kids + "</Item>"
r = lambda f: open(f, encoding="utf-8").read()
cons = r("Constructor_SetRobux.lua") + "\nreturn true\n"
carp = item("Folder", "RBX4", "ShortRobux", None, item("RemoteEvent", "RBX1", "Listo") + item("RemoteEvent", "RBX2", "Cue") + item("ModuleScript", "RBX3", "Planos", r("Planos.lua")))
kids = carp + item("LocalScript", "RBX5", "Camara_Robux", r("Camara.lua")) + item("Script", "RBX6", "Director_Robux", r("Director.lua")) + item("ModuleScript", "RBX8", "Constructor", cons)
xml = '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">' + item("Folder", "RBX7", "PaqueteRobux", None, kids) + "</roblox>"
out = sys.argv[1] if len(sys.argv) > 1 else "PaqueteRobux.rbxmx"
open(out, "w", encoding="utf-8").write(xml)
print(out, len(xml))
