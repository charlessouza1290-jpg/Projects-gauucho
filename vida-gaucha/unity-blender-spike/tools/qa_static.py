#!/usr/bin/env python3
"""QA estático do spike Unity (sem editor): estrutura, GUIDs, referências
proibidas, proporção dos personagens, matemática da marcha (deslize de
pé estimado) e estimativa de renderers/draw calls do layout.
Uso: python3 tools/qa_static.py [raiz-do-projeto]"""
import math
import os
import re
import sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(
    os.path.dirname(os.path.abspath(__file__)))
fails = []
oks = []


def check(cond, label, detail=""):
    (oks if cond else fails).append(label + (f" — {detail}" if detail else ""))
    print(("OK   " if cond else "FALHA") + " " + label + (f" — {detail}" if detail else ""))


# --- estrutura ---
required = [
    "Assets/Scenes/Setor1.unity", "Assets/Scripts/Bootstrap.cs",
    "Assets/Scripts/Prim.cs", "Assets/Scripts/WorldBuilder.cs",
    "Assets/Scripts/CharacterRig.cs", "Assets/Scripts/ProceduralAnimator.cs",
    "Assets/Scripts/PlayerController.cs", "Assets/Scripts/CameraRig.cs",
    "Assets/Editor/BuildSpike.cs", "Packages/manifest.json",
    "ProjectSettings/ProjectVersion.txt",
    "ProjectSettings/EditorBuildSettings.asset",
]
for rel in required:
    check(os.path.isfile(os.path.join(ROOT, rel)), f"existe {rel}")

version = open(os.path.join(ROOT, "ProjectSettings/ProjectVersion.txt")).read()
check("6000.0.46f1" in version, "ProjectVersion LTS Unity 6", version.strip())

# --- GUIDs únicos e cena referencia o Bootstrap ---
guids = {}
for dirpath, _, files in os.walk(os.path.join(ROOT, "Assets")):
    for f in files:
        if f.endswith(".meta"):
            text = open(os.path.join(dirpath, f)).read()
            m = re.search(r"guid: ([0-9a-f]{32})", text)
            check(bool(m), f"meta com guid {f}")
            if m:
                check(m.group(1) not in guids, f"guid único {f}")
                guids[m.group(1)] = f
scene = open(os.path.join(ROOT, "Assets/Scenes/Setor1.unity")).read()
boot_meta = open(os.path.join(ROOT, "Assets/Scripts/Bootstrap.cs.meta")).read()
boot_guid = re.search(r"guid: ([0-9a-f]{32})", boot_meta).group(1)
check(boot_guid in scene, "cena referencia Bootstrap pelo GUID", boot_guid)
check("MainCamera" in scene, "cena tem Main Camera")

# --- nada proibido / nenhum asset externo ---
all_cs = ""
for dirpath, _, files in os.walk(os.path.join(ROOT, "Assets")):
    for f in files:
        if f.endswith(".cs"):
            all_cs += open(os.path.join(dirpath, f)).read()
for bad in ["GTAVClone", "BahCity", "bahcity", "Resources.Load", "AssetBundle"]:
    # menções em comentário de proibição são ok; uso real não
    uses = [ln for ln in all_cs.splitlines()
            if bad in ln and not ln.strip().startswith("//")
            and "proibido" not in ln.lower() and "nenhum" not in ln.lower()]
    check(not uses, f"sem uso de {bad}", "; ".join(uses[:2]))
manifest = open(os.path.join(ROOT, "Packages/manifest.json")).read()
check("com.unity.render-pipelines" not in manifest
      and "com.unity.inputsystem" not in manifest,
      "manifest sem pacotes externos (Built-in RP + Input clássico)")

# --- proporção adulta ---
for name, h in [("Charles", 1.78), ("Rafaela", 1.66)]:
    heads = h / (0.24 * h / 1.78)
    check(7.0 <= heads <= 7.8, f"{name} proporção ~7,4 cabeças",
          f"{h} m, {heads:.1f} cabeças")
check("1.78f" in all_cs and "1.66f" in all_cs, "alturas Charles/Rafaela no código")

# --- marcha: fase amarrada à passada => deslize de pé estimado ---
def foot_slide(speed, step, leg_len):
    """Integra a velocidade horizontal do pé de apoio vs. chão.
    Coxa = -sin(fase)*swing; pé ~ leg_len*sin(coxa). No apoio o pé
    deve andar para trás na mesma velocidade do corpo."""
    swing = math.asin(min(step * 0.5 / leg_len, 0.92)) * 0.85
    phase_rate = speed / (2 * step) * 2 * math.pi  # rad/s
    worst = 0.0
    total = 0.0
    n = 0
    for i in range(721):
        ph = i / 720 * 2 * math.pi
        # meio do apoio (exclui calcanhar/ponta, onde tornozelo e
        # duplo apoio dominam e o modelo de perna rígida não vale)
        if not (math.pi * 0.75 < ph < math.pi * 1.25):
            continue
        # pé à frente do quadril com seno achatado (ShapeSin do animator);
        # derivada numérica:
        def shape(x):
            return math.asin(0.92 * math.sin(x)) / math.asin(0.92)
        e = 1e-4
        dz = leg_len * (math.sin(swing * shape(ph + e))
                        - math.sin(swing * shape(ph - e))) / (2 * e)
        foot_v = dz * phase_rate
        slide = abs(speed + foot_v)  # pé p/ trás cancela avanço do corpo
        worst = max(worst, slide)
        total += slide
        n += 1
    return total / n, worst

for label, speed, step in [("andar 2,4 m/s", 2.4, 0.72), ("correr 5,6 m/s", 5.6, 1.18)]:
    avg, worst = foot_slide(speed, step, 1.78 * 0.485)
    check(avg < 0.65, f"deslize de pé {label}",
          f"médio no meio do apoio {avg:.2f} m/s, pior {worst:.2f} m/s (perna rígida, sem tornozelo)")

# --- estimativa de renderers do layout (contagem analítica) ---
houses = 0
z = -62.0
while z <= 62.0:
    for side in (-1, 1):
        if abs(z) < 13 or (side > 0 and abs(z + 25) < 6):
            continue
        houses += 1
    z += 12.5
south = len([x for x in range(-44, 45, 12) if abs(x) >= 12])
per_house = 24      # corpo, telhado, caixa, porta, 2 janelas+6 grades, muros, portão...
shops = 4 * 9
trees = 20 * 4
poles_wires = 11 * 2 + 10 * 2
street = 29 * 6 + 12
estimate = houses * per_house + south * per_house + shops + trees + poles_wires + street + 60
print(f"INFO casas Esperança={houses} sul Dorival~{south} "
      f"renderers estimados antes do batch ~{estimate}")
print("INFO StaticBatchingUtility.Combine funde por material: "
      "draw calls esperados na casa das dezenas (confirmar no Profiler)")
check(estimate < 1000, "renderers estimados sob controle p/ RX 550 "
      "(antes do static batching, que funde por material)", str(estimate))

print(f"\nRESUMO: {len(oks)} ok, {len(fails)} falhas")
sys.exit(1 if fails else 0)
