# Empaqueta los scripts del short en PaqueteAFK.rbxmx (Studio: Explorador > clic derecho > Insertar desde archivo).
import sys
def item(cls, ref, name, src=None, kids=""):
    s = '<Item class="%s" referent="%s"><Properties><string name="Name">%s</string>' % (cls, ref, name)
    if src is not None:
        s += '<ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>' % src.replace("]]>", "]]]]><![CDATA[>")
    return s + "</Properties>" + kids + "</Item>"
r = lambda f: open(f, encoding="utf-8").read()
mods = [("ModuleScript", "Constructor", "Constructor_AFK.lua"), ("ModuleScript", "Escena", "Escena_AFK.lua"),
        ("ModuleScript", "Planos", "Planos_AFK.lua"), ("ModuleScript", "Instalar", "Instalar_AFK.lua"),
        ("ModuleScript", "Revisar", "Revisar_AFK.lua"), ("ModuleScript", "Vista", "Vista_AFK.lua"),
        ("LocalScript", "Rodaje_AFK", "Rodaje_AFK.client.lua")]
kids = "".join(item(c, "RBX%d" % (i + 2), n, r(f)) for i, (c, n, f) in enumerate(mods))
xml = '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">' + item("Folder", "RBX1", "PaqueteAFK", None, kids) + "</roblox>"
out = sys.argv[1] if len(sys.argv) > 1 else "PaqueteAFK.rbxmx"
open(out, "w", encoding="utf-8").write(xml)
print(out, len(xml))
