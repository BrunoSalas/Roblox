# Parche 1 del rodaje: anillos de neón, cachetes, inclinación de la bibliotecaria y encuadres.
# Aplica los mismos reemplazos al archivo local y genera parche1.lua para Studio.
import json, sys
F = "Rodaje_Biblioteca.lua"
P = [
 ("c.Color = C3(248, 190, 165)", "c.Color = C3(242, 150, 140)"),
 ("c.CFrame = head.CFrame * CF(s * 0.5, -0.42, -head.Size.Z / 2 + 0.02)", "c.CFrame = head.CFrame * CF(s * 0.48, -0.36, -head.Size.Z / 2 - 0.08)"),
 ("{18.0, 0.8, {Waist = A(-0.5), Neck = A(0.1),", "{18.0, 0.8, {Waist = A(-0.3), Neck = A(0.2),"),
 ("{20.6, 0.1, {Waist = A(-0.65), Neck = A(-0.35),", "{20.6, 0.1, {Waist = A(-0.45), Neck = A(-0.2),"),
 ("""local anillo = Instance.new('Part') anillo.Name = 'OndaRisa' anillo.Shape = Enum.PartType.Cylinder anillo.Anchored = true anillo.CanCollide = false anillo.CanQuery = false anillo.CanTouch = false
anillo.Material = Enum.Material.Neon anillo.Color = C3(255, 230, 120) anillo.Transparency = 1 anillo.CastShadow = false anillo.Parent = workspace
local anilloR = anillo:Clone() anilloR.Name = 'AnilloRespawn' anilloR.Color = C3(80, 220, 255) anilloR.Parent = workspace""",
 """local function makeRing(name, col, n)
	local segs = {}
	for i = 1, n do local p = Instance.new('Part') p.Name = name p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false
		p.Material = Enum.Material.Neon p.Color = col p.Transparency = 1 p.Parent = workspace table.insert(segs, p) end
	return segs
end
local function setRing(segs, center, r, thick, h, tr)
	local n = #segs local len = 2 * math.pi * r / n * 1.08
	for i, p in ipairs(segs) do local a = (i / n) * 2 * math.pi
		p.Size = V(len, h, thick) p.CFrame = O * CF(center + V(math.cos(a) * r, 0, math.sin(a) * r)) * CFrame.Angles(0, -a - math.pi / 2, 0) p.Transparency = tr end
end
local anillo = makeRing('OndaRisa', C3(255, 225, 110), 40)
local anilloR = makeRing('AnilloRespawn', C3(80, 220, 255), 20)"""),
 ("""		local r = 2 + 34 * k
		anillo.Size = V(0.35, r * 2, r * 2) anillo.CFrame = O * CF(-1.9, 4.2, -3.0) * CFrame.Angles(0, 0, math.pi / 2)
		anillo.Transparency = 0.15 + 0.85 * k
	else anillo.Transparency = 1 end""",
 """		setRing(anillo, V(-1.9, 4.2, -3.0), 1.5 + 30 * k, 0.5, 0.6, 0.1 + 0.9 * k)
	else setRing(anillo, V(0, -30, 0), 1, 0.1, 0.1, 1) end"""),
 ("""		anilloR.Size = V(0.25, 2 + 4 * k, 2 + 4 * k) anilloR.CFrame = O * CF(RESP + V(0, 0.2 + 3 * k, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		anilloR.Transparency = 0.1 + 0.9 * k
	else anilloR.Transparency = 1 end""",
 """		setRing(anilloR, RESP + V(0, 0.3 + 3.5 * k, 0), 1.6 + 0.6 * k, 0.25, 0.25, 0.1 + 0.9 * k)
	else setRing(anilloR, V(0, -30, 0), 1, 0.1, 0.1, 1) end"""),
 ("{4.8, 6.0, V(-1.85, 5.4, 0.6), V(-1.85, 5.4, -0.1), {'max', V(0, -0.1, 0)}", "{4.8, 6.0, V(-1.85, 5.4, 0.6), V(-1.85, 5.4, -0.1), {'max', V(0, -0.5, 0)}"),
 ("{8.0, 8.8, V(-1.85, 5.4, 0.3), V(-1.85, 5.4, -0.3), {'max', V(0, -0.1, 0)}", "{8.0, 8.8, V(-1.85, 5.4, 0.3), V(-1.85, 5.4, -0.3), {'max', V(0, -0.5, 0)}"),
 ("{10.8, 12.0, V(-1.85, 5.4, 0.4), V(-1.85, 5.4, -0.4), {'max', V(0, -0.1, 0)}", "{10.8, 12.0, V(-1.85, 5.4, 0.4), V(-1.85, 5.4, -0.4), {'max', V(0, -0.5, 0)}"),
 ("{'max', V(0, -0.05, 0)}, 42, 36", "{'max', V(0, -0.45, 0)}, 42, 36"),
 ("{'max', V(0, 0.05, 0)}, 36, 34", "{'max', V(0, -0.3, 0)}, 36, 34"),
 ("{'max', V(0, 0, 0)}, 40, 40", "{'max', V(0, -0.45, 0)}, 40, 40"),
 ("V(-2.75, 5.1, -3.0), 44, 40", "V(-3.0, 5.0, -3.0), 44, 40"),
 ("V(-2.75, 5.1, -3.0), 46, 46", "V(-3.0, 5.0, -3.0), 46, 46"),
 ("{19.0, 19.8, V(-2.8, 5.5, -0.6), V(-2.9, 5.5, -1.1)", "{19.0, 19.8, V(-3.6, 5.2, 0.2), V(-3.5, 5.2, -0.4)"),
 ("{23.8, 25.0, V(3.5, 9.0, 13.5), V(2.0, 10.0, 15.0), V(15.5, 4.0, -5), 56, 60", "{23.8, 25.0, V(6.0, 6.5, 9.0), V(5.0, 7.0, 10.5), V(16, 4.0, -5), 54, 58"),
 ("{'leo', V(0, 0, 0)}, 40, 40", "{'leo', V(0, -0.4, 0)}, 40, 40"),
 ("{'leo', V(0, 0.2, 0)}, 44, 44", "{'leo', V(0, -0.3, 0)}, 44, 44"),
 ("{'leo', V(0, 0.1, 0)}, 44, 44", "{'leo', V(0, -0.4, 0)}, 44, 44"),
 ("{'tuca', V(0, 0, 0)}, 44, 40, 5", "{'tuca', V(0, -0.35, 0)}, 44, 40, 5"),
]
s = open(F, encoding="utf-8").read()
for a, b in P:
    n = s.count(a)
    if n != 1: sys.exit("no unico (%d): %s" % (n, a[:60]))
    s = s.replace(a, b)
open(F, "w", encoding="utf-8", newline="\n").write(s)
# Lua para Studio: reemplazo literal con string.find(plain)
def lq(x): return "[==[" + x + "]==]"
lua = ["local s=game.StarterPlayer.StarterPlayerScripts.Rodaje_Biblioteca local src=s.Source local bad={}",
       "local function rep(a,b) local i,j=string.find(src,a,1,true) if not i or string.find(src,a,j+1,true) then table.insert(bad,a:sub(1,40)) return end src=src:sub(1,i-1)..b..src:sub(j+1) end"]
for a, b in P: lua.append("rep(%s,%s)" % (lq(a), lq(b)))
lua.append("if #bad>0 then return 'FALLA: '..table.concat(bad,' | ') end s.Source=src return 'ok '..#src")
open("parche1.lua", "w", encoding="utf-8", newline="\n").write("\n".join(lua))
print("archivo ok", len(s))
