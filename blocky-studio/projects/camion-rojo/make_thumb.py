"""Writes thumb.json: one posed frame for the YouTube thumbnail (1080x1920), never a frame of the video.
usage: python projects/camion-rojo/make_thumb.py   then   npx remotion still src/index.ts Final out/camion-rojo_thumb.png --props=projects/camion-rojo/thumb.json --gl=angle"""
import json, os
HERE = os.path.dirname(os.path.abspath(__file__))
G = {"__file__": os.path.join(HERE, "make_story.py")}
exec(open(os.path.join(HERE, "make_story.py"), encoding="utf-8").read(), G)   # reuse the scenes and prop helpers
fin = json.load(open(os.path.join(HERE, "final.json"), encoding="utf-8"))
sc = G["SC"]["streetD"]
light = {**sc["lookOverrides"], "lights": {"hemi": {"sky": "#d0a8c0", "ground": "#4a2a30", "intensity": 1.3},
         "key": {"color": "#ffd0b0", "intensity": 3.0, "from": [0.3, 0.55, 0.9], "shadow": True}},
         "post": {"toneMapping": "none", "exposure": 1.05, "bloom": {"strength": 0.35, "radius": 0.7, "threshold": 0.9}, "ao": {"radius": 1.2, "intensity": 1.0},
                  "grade": {"saturation": 1.15, "contrast": 1.06, "lift": [0, 0, 0], "gain": [1, 1, 1], "gamma": 1, "vignette": 0}}}
items = G["BAKERY"]("fall", -4, x=3.5, z=-15) + G["TRUCK"](-7, -24, yaw=35) + G["CRATE"](2.6, -3.2, lid=False, note=True) + G["FLAG"](-3.5, -9, glow=1.5)
shot = {"id": "thumb", "frames": 2, "set": sc["set"], "setParams": sc["setParams"], "look": sc["look"], "lookOverrides": light,
        "shadow": {"focus": [1, 0, -10], "extent": 34},
        "actors": [{"character": "max", "pos": [-1.0, -3.5], "yaw": 20, "faces": [{"f": 0, "v": "hollowShock"}], "look": [0, -0.02], "clips": [{"clip": "armsUp", "at": -20}]}],
        "vfx": [{"type": "props", "items": items}, G["DUST"]([3.5, 1, -15])],
        "crowds": [G["crowd"]([-8, -40, 12, -24], 30, "water", 0, 0, 31, mood="panic", walk=0.6, run=True), G["crowd"]([-8, -40, 12, -24], 20, "fire", 0, 0, 32, mood="panic", walk=0.6, run=True)],
        "camera": {"fov": 52, "keys": [{"f": 0, "pos": [0.6, 3.6, 8.5], "target": [0.4, 6.4, -12]}]}, "motionBlur": "off"}
thumb = {"shots": {"fps": 30, "width": 1080, "height": 1920, "shots": [shot], "cast": fin["shots"]["cast"]}, "captions": []}
json.dump(thumb, open(os.path.join(HERE, "thumb.json"), "w", encoding="utf-8"))
print("thumb.json written")
