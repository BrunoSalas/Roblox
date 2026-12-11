# Empaqueta los scripts del short en PaqueteNOM.rbxmx (Studio: Explorador > clic derecho > Insertar desde archivo).
import sys
def item(cls, ref, name, src=None, kids=""):
    s = '<Item class="%s" referent="%s"><Properties><string name="Name">%s</string>' % (cls, ref, name)
    if src is not None:
        s += '<ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>' % src.replace("]]>", "]]]]><![CDATA[>")
    return s + "</Properties>" + kids + "</Item>"
r = lambda f: open(f, encoding="utf-8").read()
mods = [("ModuleScript", "Constructor", "Constructor_NOM.lua"), ("ModuleScript", "Escena", "Escena_NOM.lua"),
        ("ModuleScript", "Planos", "Planos_NOM.lua"), ("ModuleScript", "Instalar", "Instalar_NOM.lua"),
        ("ModuleScript", "Revisar", "Revisar_NOM.lua"), ("ModuleScript", "Vista", "Vista_NOM.lua"),
        ("LocalScript", "Rodaje_NOM", "Rodaje_NOM.client.lua")]
kids = "".join(item(c, "RBX%d" % (i + 2), n, r(f)) for i, (c, n, f) in enumerate(mods))
xml = '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">' + item("Folder", "RBX1", "PaqueteNOM", None, kids) + "</roblox>"
out = sys.argv[1] if len(sys.argv) > 1 else "PaqueteNOM.rbxmx"
open(out, "w", encoding="utf-8").write(xml)
print(out, len(xml))
