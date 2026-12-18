# Empaqueta los scripts del short en PaquetePIE.rbxmx (Studio: Explorador > clic derecho > Insertar desde archivo).
import sys
def item(cls, ref, name, src=None, kids=""):
    s = '<Item class="%s" referent="%s"><Properties><string name="Name">%s</string>' % (cls, ref, name)
    if src is not None:
        s += '<ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>' % src.replace("]]>", "]]]]><![CDATA[>")
    return s + "</Properties>" + kids + "</Item>"
r = lambda f: open(f, encoding="utf-8").read()
mods = [("ModuleScript", "Constructor", "Constructor_PIE.lua"), ("ModuleScript", "Escena", "Escena_PIE.lua"),
        ("ModuleScript", "Planos", "Planos_PIE.lua"), ("ModuleScript", "Instalar", "Instalar_PIE.lua"),
        ("ModuleScript", "Revisar", "Revisar_PIE.lua"), ("ModuleScript", "Vista", "Vista_PIE.lua"),
        ("LocalScript", "Rodaje_PIE", "Rodaje_PIE.client.lua")]
kids = "".join(item(c, "RBX%d" % (i + 2), n, r(f)) for i, (c, n, f) in enumerate(mods))
xml = '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">' + item("Folder", "RBX1", "PaquetePIE", None, kids) + "</roblox>"
out = sys.argv[1] if len(sys.argv) > 1 else "PaquetePIE.rbxmx"
open(out, "w", encoding="utf-8").write(xml)
print(out, len(xml))
