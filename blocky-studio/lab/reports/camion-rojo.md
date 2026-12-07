# camion-rojo ("The Red Truck Brings Rules") - 2026-12-05

Final score 70.7 (measured 72.3 x 0.7 + visual 67 x 0.3). First video of this studio.

| Category | Score | Evidence |
|---|---|---|
| camera | 54 | frame-to-frame change 2.35 vs 9.62 |
| detail | 59 | edge density 8.8 % vs 13.6 % |
| pacing | 69 | mean shot 2.05 s vs 1.46; 29 cuts/min vs 40 |
| colour | 76 | warmth 1.33 vs 1.71 |
| arc | 77 | warmth x1.18 vs x1.69 |
| captions | 92 | English captions over Spanish voice; 3.1 word changes/s vs 4.6 |
| sound | 98 | 81 sounds, hard stop |

Visual review (done by Claude, no sub-agent): character 8, world 6, framing 7, angles 7, movement 6, staging 6, lighting 7, effects 6, captions/faces 8, overall 6 = 67.

## What to change next time
1. Render 9:16 natively: put "width": 1080, "height": 1920 in story.json (this video was 720x960 and padded to 9:16 with a blurred fill).
2. Cut more: one extra cut on every clause start (target 40 cuts/min; this video 29). Spanish narration is slower, so plan about 90 shots for 2:30.
3. Push harder: push 0.3 on medium and wide shots and a whip-in on every new place (camera 54).
4. Dress the plaza and the street more (two more stalls, barrels, flags, crowd bands) - detail 59.
5. In make_story.py always write S("id", at(cue), ...): loc() inside the arguments needs the cue set first (fixed in this video).
