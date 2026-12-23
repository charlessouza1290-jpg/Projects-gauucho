#!/usr/bin/env python3
"""
Procedural game-character builder for the Gravataí open-world project.

Outputs a skinned A-pose character in GLB format, a master file containing
all animation clips, animation-only GLBs sharing the same skeleton, JPG
textures, preview renders, a JSON manifest and a README.

Coordinate system: glTF standard, Y-up, metres, character faces +Z.
The bind pose is a relaxed A-pose suitable for retargeting.
"""
from __future__ import annotations

import csv
import io
import json
import math
import os
import random
import struct
import zipfile
from dataclasses import dataclass, field
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
MODELS = ROOT / "models"
ANIMS = ROOT / "animations"
TEXTURES = ROOT / "textures"
PREVIEWS = ROOT / "previews"
DOCS = ROOT / "docs"
for p in (MODELS, ANIMS, TEXTURES, PREVIEWS, DOCS):
    p.mkdir(parents=True, exist_ok=True)

random.seed(72)
np.random.seed(72)

# ---------------------------------------------------------------------------
# Small vector / quaternion helpers
# ---------------------------------------------------------------------------

def v3(x=0.0, y=0.0, z=0.0):
    return np.array([x, y, z], dtype=np.float64)

def norm(a):
    a = np.asarray(a, dtype=np.float64)
    n = np.linalg.norm(a)
    return a / n if n > 1e-9 else a.copy()

def quat_axis(axis, degrees):
    a = norm(axis)
    half = math.radians(degrees) * 0.5
    return np.array([a[0] * math.sin(half), a[1] * math.sin(half),
                     a[2] * math.sin(half), math.cos(half)], dtype=np.float64)

def quat_mul(q1, q2):
    x1, y1, z1, w1 = q1
    x2, y2, z2, w2 = q2
    return np.array([
        w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
        w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
        w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2,
        w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2,
    ], dtype=np.float64)

def quat_euler_xyz(rx=0.0, ry=0.0, rz=0.0):
    """Degrees, intrinsic XYZ-ish composition used consistently below."""
    q = quat_axis((1, 0, 0), rx)
    q = quat_mul(q, quat_axis((0, 1, 0), ry))
    q = quat_mul(q, quat_axis((0, 0, 1), rz))
    return q / np.linalg.norm(q)

def quat_matrix(q):
    x, y, z, w = q / np.linalg.norm(q)
    return np.array([
        [1 - 2 * (y*y + z*z), 2 * (x*y - z*w),     2 * (x*z + y*w)],
        [2 * (x*y + z*w),     1 - 2 * (x*x + z*z), 2 * (y*z - x*w)],
        [2 * (x*z - y*w),     2 * (y*z + x*w),     1 - 2 * (x*x + y*y)],
    ], dtype=np.float64)

def smoothstep(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3.0 - 2.0 * t)

def clamp(x, a, b):
    return min(b, max(a, x))

# ---------------------------------------------------------------------------
# Skeleton
# ---------------------------------------------------------------------------
# name, parent, world bind position
BONES = [
    ("Hips", None, (0.00, 0.98, 0.00)),
    ("Spine", "Hips", (0.00, 1.12, 0.00)),
    ("Chest", "Spine", (0.00, 1.31, 0.00)),
    ("Neck", "Chest", (0.00, 1.50, 0.00)),
    ("Head", "Neck", (0.00, 1.58, 0.00)),
    ("HeadTop", "Head", (0.00, 1.82, 0.00)),
    ("Shoulder_L", "Chest", (0.17, 1.46, 0.00)),
    ("UpperArm_L", "Shoulder_L", (0.245, 1.44, 0.00)),
    ("Forearm_L", "UpperArm_L", (0.475, 1.205, 0.005)),
    ("Hand_L", "Forearm_L", (0.645, 0.985, 0.015)),
    ("Thumb_L", "Hand_L", (0.625, 0.925, 0.055)),
    ("Index_L", "Hand_L", (0.675, 0.885, 0.035)),
    ("Middle_L", "Hand_L", (0.690, 0.875, 0.012)),
    ("Ring_L", "Hand_L", (0.688, 0.882, -0.012)),
    ("Pinky_L", "Hand_L", (0.675, 0.895, -0.034)),
    ("Shoulder_R", "Chest", (-0.17, 1.46, 0.00)),
    ("UpperArm_R", "Shoulder_R", (-0.245, 1.44, 0.00)),
    ("Forearm_R", "UpperArm_R", (-0.475, 1.205, 0.005)),
    ("Hand_R", "Forearm_R", (-0.645, 0.985, 0.015)),
    ("Thumb_R", "Hand_R", (-0.625, 0.925, 0.055)),
    ("Index_R", "Hand_R", (-0.675, 0.885, 0.035)),
    ("Middle_R", "Hand_R", (-0.690, 0.875, 0.012)),
    ("Ring_R", "Hand_R", (-0.688, 0.882, -0.012)),
    ("Pinky_R", "Hand_R", (-0.675, 0.895, -0.034)),
    ("UpperLeg_L", "Hips", (0.105, 0.95, 0.00)),
    ("LowerLeg_L", "UpperLeg_L", (0.115, 0.52, 0.005)),
    ("Foot_L", "LowerLeg_L", (0.115, 0.105, -0.01)),
    ("Toe_L", "Foot_L", (0.115, 0.045, 0.145)),
    ("UpperLeg_R", "Hips", (-0.105, 0.95, 0.00)),
    ("LowerLeg_R", "UpperLeg_R", (-0.115, 0.52, 0.005)),
    ("Foot_R", "LowerLeg_R", (-0.115, 0.105, -0.01)),
    ("Toe_R", "Foot_R", (-0.115, 0.045, 0.145)),
]
BONE_INDEX = {b[0]: i for i, b in enumerate(BONES)}
BONE_POS = {b[0]: v3(*b[2]) for b in BONES}
BONE_PARENT = {b[0]: b[1] for b in BONES}

def weights(*pairs):
    """Normalize up to four (bone, weight) pairs for JOINTS_0/WEIGHTS_0."""
    pairs = [(b, float(w)) for b, w in pairs if w > 0.0001][:4]
    total = sum(w for _, w in pairs) or 1.0
    joints = [BONE_INDEX[b] for b, _ in pairs] + [0] * (4 - len(pairs))
    vals = [w / total for _, w in pairs] + [0.0] * (4 - len(pairs))
    return tuple(joints), tuple(vals)

def blend_weights(bone_a, bone_b, t, sharpness=1.0):
    t = smoothstep(clamp(t, 0, 1)) ** sharpness
    return weights((bone_a, 1.0 - t), (bone_b, t))

# ---------------------------------------------------------------------------
# Mesh accumulation
# ---------------------------------------------------------------------------
@dataclass
class Primitive:
    material: str
    positions: list = field(default_factory=list)
    uvs: list = field(default_factory=list)
    joints: list = field(default_factory=list)
    skin_weights: list = field(default_factory=list)
    indices: list = field(default_factory=list)

    def add_vertex(self, pos, uv, skin):
        self.positions.append(tuple(float(x) for x in pos))
        self.uvs.append((float(uv[0]), float(uv[1])))
        self.joints.append(skin[0])
        self.skin_weights.append(skin[1])
        return len(self.positions) - 1

    def add_tri(self, a, b, c):
        self.indices.extend([a, b, c])

    def add_quad(self, a, b, c, d):
        self.add_tri(a, b, c)
        self.add_tri(a, c, d)

    def normals(self):
        pos = np.array(self.positions, dtype=np.float64)
        nor = np.zeros_like(pos)
        idx = np.array(self.indices, dtype=np.int64).reshape(-1, 3)
        tris = pos[idx]
        face_n = np.cross(tris[:, 1] - tris[:, 0], tris[:, 2] - tris[:, 0])
        for corner in range(3):
            np.add.at(nor, idx[:, corner], face_n)
        lens = np.linalg.norm(nor, axis=1)
        lens[lens < 1e-9] = 1.0
        return (nor / lens[:, None]).astype(np.float32)

class CharacterMesh:
    def __init__(self):
        self.primitives = {}

    def prim(self, material):
        if material not in self.primitives:
            self.primitives[material] = Primitive(material)
        return self.primitives[material]

    def stats(self):
        return {
            "vertices": sum(len(p.positions) for p in self.primitives.values()),
            "triangles": sum(len(p.indices) // 3 for p in self.primitives.values()),
            "primitives": len(self.primitives),
        }

MESH = CharacterMesh()

def frame_for(direction):
    d = norm(direction)
    helper = v3(0, 0, 1) if abs(d[2]) < 0.85 else v3(1, 0, 0)
    side = norm(np.cross(helper, d))
    up = norm(np.cross(d, side))
    return d, side, up

def add_tube(material, points, radii, skin_fn, radial=16, cap_start=True,
             cap_end=True, uv_scale=(1.0, 1.0), ellipse=None):
    """Smooth tapered tube through points. radii: scalar or list per point."""
    pts = [np.asarray(p, dtype=np.float64) for p in points]
    if np.isscalar(radii):
        radii = [float(radii)] * len(pts)
    # Subdivide long segments (keeps the same silhouette, better skinning).
    subdiv = 4 if len(pts) == 2 else (3 if len(pts) <= 4 else 2)
    exp_pts, exp_radii, exp_t = [], [], []
    for i in range(len(pts) - 1):
        for k in range(subdiv):
            u = k / subdiv
            exp_pts.append(pts[i] * (1 - u) + pts[i+1] * u)
            exp_radii.append(radii[i] * (1 - u) + radii[i+1] * u)
            exp_t.append((i + u) / (len(pts) - 1))
    exp_pts.append(pts[-1]); exp_radii.append(radii[-1]); exp_t.append(1.0)
    pts, radii = exp_pts, exp_radii
    prim = MESH.prim(material)
    rings = []
    total_len = sum(np.linalg.norm(pts[i+1] - pts[i]) for i in range(len(pts)-1)) or 1
    travelled = 0.0
    for i, p in enumerate(pts):
        if i == 0:
            direction = pts[1] - pts[0]
        elif i == len(pts) - 1:
            direction = pts[-1] - pts[-2]
            travelled += np.linalg.norm(pts[-1] - pts[-2])
        else:
            direction = pts[i+1] - pts[i-1]
            travelled += np.linalg.norm(pts[i] - pts[i-1])
        _, side, up = frame_for(direction)
        ring = []
        ex, ey = ellipse if ellipse else (1.0, 1.0)
        for j in range(radial + 1):
            a = 2 * math.pi * j / radial
            offset = side * (math.cos(a) * radii[i] * ex) + up * (math.sin(a) * radii[i] * ey)
            uv = (j / radial * uv_scale[0], travelled / total_len * uv_scale[1])
            ring.append(prim.add_vertex(p + offset, uv, skin_fn(exp_t[i], p)))
        rings.append(ring)
    for i in range(len(rings) - 1):
        for j in range(radial):
            prim.add_quad(rings[i][j], rings[i][j+1], rings[i+1][j+1], rings[i+1][j])
    if cap_start:
        c = prim.add_vertex(pts[0] - norm(pts[1]-pts[0]) * radii[0] * 0.55,
                            (0.5, 0), skin_fn(0, pts[0]))
        for j in range(radial):
            prim.add_tri(c, rings[0][j+1], rings[0][j])
    if cap_end:
        c = prim.add_vertex(pts[-1] + norm(pts[-1]-pts[-2]) * radii[-1] * 0.55,
                            (0.5, uv_scale[1]), skin_fn(1, pts[-1]))
        for j in range(radial):
            prim.add_tri(c, rings[-1][j], rings[-1][j+1])

def add_ellipsoid(material, center, radii, skin, lon=24, lat=16,
                  deform=None, uv_scale=(1, 1)):
    prim = MESH.prim(material)
    c = np.asarray(center, dtype=np.float64)
    r = np.asarray(radii, dtype=np.float64)
    rows = []
    for i in range(lat + 1):
        phi = math.pi * i / lat
        row = []
        for j in range(lon + 1):
            theta = 2 * math.pi * j / lon
            local = np.array([
                math.sin(phi) * math.sin(theta),
                math.cos(phi),
                math.sin(phi) * math.cos(theta),
            ])
            pos = c + local * r
            if deform:
                pos = deform(pos, local)
            row.append(prim.add_vertex(pos, (j / lon * uv_scale[0], i / lat * uv_scale[1]), skin))
        rows.append(row)
    for i in range(lat):
        for j in range(lon):
            prim.add_quad(rows[i][j], rows[i+1][j], rows[i+1][j+1], rows[i][j+1])

def add_rounded_box(material, center, size, skin, radius=0.018, segments=5,
                    rotation=None):
    """Box with spherical corners, built as a subdivided rounded cuboid."""
    prim = MESH.prim(material)
    c = np.asarray(center, dtype=np.float64)
    half = np.asarray(size, dtype=np.float64) / 2
    radius = min(radius, float(np.min(half)) * 0.95)
    rot = quat_matrix(rotation) if rotation is not None else np.eye(3)
    # Six faces, each a grid pushed out to the rounded-box surface.
    faces = [
        (v3(0, 0, 1), v3(1, 0, 0), v3(0, 1, 0)),
        (v3(0, 0, -1), v3(-1, 0, 0), v3(0, 1, 0)),
        (v3(1, 0, 0), v3(0, 0, -1), v3(0, 1, 0)),
        (v3(-1, 0, 0), v3(0, 0, 1), v3(0, 1, 0)),
        (v3(0, 1, 0), v3(1, 0, 0), v3(0, 0, -1)),
        (v3(0, -1, 0), v3(1, 0, 0), v3(0, 0, 1)),
    ]
    for normal, axis_u, axis_v in faces:
        grid = []
        for iy in range(segments + 1):
            row = []
            for ix in range(segments + 1):
                u = ix / segments * 2 - 1
                vv = iy / segments * 2 - 1
                p = normal * half + axis_u * (u * half) + axis_v * (vv * half)
                inner = np.clip(p, -half + radius, half - radius)
                delta = p - inner
                if np.linalg.norm(delta) > 1e-9:
                    p = inner + norm(delta) * radius
                world = c + rot @ p
                row.append(prim.add_vertex(world, (ix / segments, iy / segments), skin))
            grid.append(row)
        for iy in range(segments):
            for ix in range(segments):
                prim.add_quad(grid[iy][ix], grid[iy][ix+1], grid[iy+1][ix+1], grid[iy+1][ix])

def add_lathe(material, sections, skin_fn, radial=28, uv_v=(0, 1), shape=None):
    """sections: [(y, radius_x, radius_z, center_z), ...] bottom to top."""
    prim = MESH.prim(material)
    rings = []
    for si, (y, rx, rz, cz) in enumerate(sections):
        ring = []
        for j in range(radial + 1):
            # theta=0 at +Z (front), increasing toward +X (character left).
            theta = 2 * math.pi * j / radial
            pos = v3(math.sin(theta) * rx, y, cz + math.cos(theta) * rz)
            if shape:
                pos = shape(theta, y, pos)
            u = j / radial
            y_frac = (y - sections[0][0]) / max(1e-6, sections[-1][0] - sections[0][0])
            vv = uv_v[0] + (uv_v[1] - uv_v[0]) * y_frac
            ring.append(prim.add_vertex(pos, (u, vv), skin_fn(y, si / (len(sections)-1))))
        rings.append(ring)
    for i in range(len(rings) - 1):
        for j in range(radial):
            prim.add_quad(rings[i][j], rings[i][j+1], rings[i+1][j+1], rings[i+1][j])
    # Close bottom and top with shallow fans.
    y0, _, _, cz0 = sections[0]
    c0 = prim.add_vertex(v3(0, y0 - 0.012, cz0), (0.5, uv_v[0]), skin_fn(y0, 0))
    for j in range(radial):
        prim.add_tri(c0, rings[0][j+1], rings[0][j])
    y1, _, _, cz1 = sections[-1]
    c1 = prim.add_vertex(v3(0, y1 + 0.012, cz1), (0.5, uv_v[1]), skin_fn(y1, 1))
    for j in range(radial):
        prim.add_tri(c1, rings[-1][j], rings[-1][j+1])

def add_torus(material, center, major, minor, skin, rotation=None,
              major_seg=28, minor_seg=10, arc=2*math.pi):
    prim = MESH.prim(material)
    c = np.asarray(center, dtype=np.float64)
    rot = quat_matrix(rotation) if rotation is not None else np.eye(3)
    rows = []
    steps = max(4, int(major_seg * arc / (2 * math.pi)))
    for i in range(steps + 1):
        a = arc * i / steps
        row = []
        for j in range(minor_seg + 1):
            b = 2 * math.pi * j / minor_seg
            local = np.array([
                (major + minor * math.cos(b)) * math.cos(a),
                (major + minor * math.cos(b)) * math.sin(a),
                minor * math.sin(b),
            ])
            row.append(prim.add_vertex(c + rot @ local, (i/steps, j/minor_seg), skin))
        rows.append(row)
    for i in range(steps):
        for j in range(minor_seg):
            prim.add_quad(rows[i][j], rows[i+1][j], rows[i+1][j+1], rows[i][j+1])

# ---------------------------------------------------------------------------
# Procedural textures (original artwork inspired by the reference)
# ---------------------------------------------------------------------------

def font(size, bold=True):
    candidates = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf" if bold else
        "/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf",
    ]
    for path in candidates:
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()

def add_noise(img, amount=10, seed=1):
    rng = np.random.default_rng(seed)
    arr = np.asarray(img).astype(np.int16)
    noise = rng.integers(-amount, amount + 1, arr.shape[:2])[..., None]
    return Image.fromarray(np.clip(arr + noise, 0, 255).astype(np.uint8), img.mode)

def make_tattoo_texture():
    """Skin base with dense blackwork sleeves and a skull motif."""
    w, h = 1024, 1024
    img = Image.new("RGB", (w, h), (190, 134, 99))
    d = ImageDraw.Draw(img, "RGBA")
    # Soft skin variation.
    for _ in range(900):
        x, y = random.randrange(w), random.randrange(h)
        r = random.randrange(8, 55)
        tone = random.choice([(210, 158, 120, 22), (178, 124, 92, 20), (222, 172, 134, 16)])
        d.ellipse((x-r, y-r, x+r, y+r), fill=tone)
    ink = (24, 22, 26, 235)
    ink_soft = (40, 37, 42, 138)
    # Dense blackwork running ALONG the arm (texture v = arm length):
    # wavy vertical columns and flame tongues, skin showing between them.
    for col in range(16):
        x0 = col * 64 + random.randint(-14, 14)
        width = random.choice([30, 40, 50, 60])
        left, right = [], []
        for y in range(-40, h + 41, 64):
            wobble = 16 * math.sin(y / 130 + col * 1.9)
            taper = 0.55 + 0.45 * math.sin(y / h * math.pi)
            left.append((x0 + wobble - width * taper / 2, y))
            right.append((x0 + wobble + width * taper / 2, y))
        d.polygon(left + right[::-1], fill=ink_soft if col % 3 else ink)
        # Flame tongue tips.
        for y in range(40, h, 170):
            cx = x0 + 16 * math.sin(y / 130 + col * 1.9)
            d.polygon([(cx-13, y+52), (cx, y-58), (cx+13, y+52), (cx, y+22)],
                      fill=ink)
    # Fine vertical line work.
    for _ in range(260):
        x, y = random.randrange(w), random.randrange(h)
        length = random.randrange(35, 150)
        d.line((x, y, x + random.randint(-16, 16), y + length),
               fill=(18, 17, 20, 140), width=random.choice([2, 3]))
    # Stipple shading and rose motifs between the blackwork columns.
    for _ in range(2600):
        x, y = random.randrange(w), random.randrange(h)
        r = random.choice([1, 2, 2, 3])
        d.ellipse((x-r, y-r, x+r, y+r), fill=(26, 24, 28, random.choice([70, 110, 150])))
    for cx, cy in [(256, 300), (768, 470), (512, 820)]:
        for ring in range(5, 0, -1):
            rr = ring * 17
            d.ellipse((cx-rr, cy-rr, cx+rr, cy+rr),
                      outline=(30, 28, 32, 205), width=7)
            d.arc((cx-rr, cy-rr, cx+rr, cy+rr), start=ring*40, end=ring*40+230,
                  fill=(52, 48, 52, 190), width=9)
        d.ellipse((cx-13, cy-13, cx+13, cy+13), fill=(24, 22, 26, 235))
        for ang in (0.5, 2.4, 4.2):
            lx, ly = cx + math.cos(ang)*105, cy + math.sin(ang)*105
            d.polygon([(cx, cy), (lx-26, ly+14), (lx+30, ly-8)], fill=(34, 32, 36, 175))
    # Skull motif (appears on the outer forearm depending on UV rotation).
    for cx, cy in [(256, 690), (0, 690), (1024, 690)]:
        d.ellipse((cx-92, cy-118, cx+92, cy+72), fill=(205, 190, 166, 255), outline=ink, width=10)
        d.rectangle((cx-58, cy+48, cx+58, cy+122), fill=(198, 181, 154, 255), outline=ink, width=8)
        d.ellipse((cx-62, cy-42, cx-12, cy+28), fill=(12, 11, 14, 255))
        d.ellipse((cx+12, cy-42, cx+62, cy+28), fill=(12, 11, 14, 255))
        d.polygon([(cx, cy+8), (cx-20, cy+52), (cx+20, cy+52)], fill=(12, 11, 14, 255))
        for i in range(-2, 3):
            x = cx + i * 22
            d.line((x, cy+58, x, cy+116), fill=ink, width=6)
        d.line((cx-70, cy-88, cx-28, cy-48), fill=ink, width=7)
        d.line((cx+76, cy-80, cx+38, cy-38), fill=ink, width=7)
    img = add_noise(img, 7, 11).filter(ImageFilter.GaussianBlur(0.7))
    img.save(TEXTURES / "tattoo_skin.jpg", quality=90)
    return img

def make_shirt_texture():
    """Washed black tee. Front of torso is u=0 and u=1 (theta 0 = +Z)."""
    w, h = 1024, 1024
    img = Image.new("RGB", (w, h), (25, 23, 24))
    d = ImageDraw.Draw(img, "RGBA")
    # Acid-wash blotches and fabric folds.
    for _ in range(650):
        x, y = random.randrange(w), random.randrange(h)
        r = random.randrange(12, 95)
        tone = random.choice([(48, 43, 42, 28), (62, 55, 50, 18), (12, 11, 12, 35)])
        d.ellipse((x-r, y-r//2, x+r, y+r//2), fill=tone)
    for x in range(0, w, 7):
        shade = 18 + int(10 * (0.5 + 0.5 * math.sin(x / 31)))
        d.line((x, 0, x + random.randint(-8, 8), h), fill=(shade, shade, shade, 42), width=2)

    def draw_front(cx):
        # Original jagged red metal lettering (not a band logo).
        text = "GRAVATAI"
        f = font(104)
        # Distressed layered print.
        for dx, dy, col in [(3, 4, (70, 8, 10, 190)), (0, 0, (154, 24, 28, 255)),
                            (-2, -2, (205, 48, 42, 150))]:
            d.text((cx, 392 + dy), text, font=f, anchor="mm", fill=col,
                   stroke_width=4, stroke_fill=(45, 5, 7, 230))
        # Drips / scratches through the print.
        for _ in range(38):
            x = cx + random.randint(-205, 205)
            y = random.randint(344, 442)
            d.line((x, y, x + random.randint(-18, 18), y + random.randint(18, 72)),
                   fill=(25, 23, 24, 185), width=random.choice([2, 3, 5]))
        # Large faded nine-point star / sigil below the lettering.
        cy, r_out, r_in = 700, 202, 80
        pts = []
        for i in range(18):
            ang = -math.pi/2 + i * math.pi / 9
            r = r_out if i % 2 == 0 else r_in
            pts.append((cx + math.cos(ang)*r, cy + math.sin(ang)*r))
        d.line(pts + [pts[0]], fill=(156, 149, 140, 205), width=12)
        d.ellipse((cx-r_out, cy-r_out, cx+r_out, cy+r_out),
                  outline=(110, 104, 98, 105), width=5)
        d.ellipse((cx-48, cy-58, cx+48, cy+38), outline=(150, 143, 132, 130), width=6)
        d.ellipse((cx-30, cy-18, cx-6, cy+12), fill=(18, 17, 18, 210))
        d.ellipse((cx+6, cy-18, cx+30, cy+12), fill=(18, 17, 18, 210))
        for _ in range(160):
            x = cx + random.randint(-230, 230)
            y = cy + random.randint(-225, 225)
            d.point((x, y), fill=(25, 23, 24, 170))

    # Front wraps around the u seam; draw on both edges.
    draw_front(0)
    draw_front(w)
    # Small back print.
    d.text((w//2, 420), "RS", font=font(74), anchor="mm", fill=(120, 116, 110, 145))
    img = add_noise(img, 8, 21).filter(ImageFilter.GaussianBlur(0.55))
    img.save(TEXTURES / "shirt.jpg", quality=90)
    return img

def make_pants_texture():
    w, h = 1024, 1024
    img = Image.new("RGB", (w, h), (31, 31, 30))
    d = ImageDraw.Draw(img, "RGBA")
    for x in range(0, w, 5):
        shade = 27 + int(11 * (0.5 + 0.5 * math.sin(x / 23)))
        d.line((x, 0, x, h), fill=(shade, shade, shade-1, 70), width=2)
    for _ in range(420):
        x, y = random.randrange(w), random.randrange(h)
        r = random.randrange(10, 70)
        d.ellipse((x-r, y-r//3, x+r, y+r//3), fill=(52, 51, 47, 18))
    # Faded thighs and side seams.
    for cx in (256, 768):
        for r in range(210, 30, -18):
            d.ellipse((cx-r, 300-r, cx+r, 300+r), fill=(74, 72, 66, 12))
    for x in (0, 512, 1023):
        d.line((x, 0, x, h), fill=(16, 16, 15, 190), width=5)
        for y in range(0, h, 30):
            d.line((x-9, y, x-9, y+15), fill=(110, 100, 82, 150), width=3)
    # Stitching bands.
    for y in (90, 930):
        for x in range(0, w, 28):
            d.line((x, y, x+16, y), fill=(105, 96, 78, 150), width=3)
    img = add_noise(img, 7, 31)
    img.save(TEXTURES / "cargo_pants.jpg", quality=90)
    return img

def make_hair_texture():
    w, h = 512, 512
    img = Image.new("RGB", (w, h), (19, 16, 15))
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(1500):
        x = random.randrange(w)
        y = random.randrange(-40, h)
        length = random.randrange(60, 240)
        tone = random.choice([(48, 38, 32, 90), (70, 55, 45, 55),
                              (8, 7, 7, 120), (92, 72, 58, 35)])
        d.line((x, y, x + random.randint(-18, 18), y + length), fill=tone,
               width=random.choice([1, 2, 2, 3]))
    img = img.filter(ImageFilter.GaussianBlur(0.5))
    img.save(TEXTURES / "hair.jpg", quality=90)
    return img

def make_skin_texture():
    w, h = 512, 512
    img = Image.new("RGB", (w, h), (198, 145, 110))
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(700):
        x, y = random.randrange(w), random.randrange(h)
        r = random.randrange(6, 46)
        tone = random.choice([(214, 162, 124, 20), (180, 126, 94, 18),
                              (226, 178, 140, 14)])
        d.ellipse((x-r, y-r, x+r, y+r), fill=tone)
    img = add_noise(img, 5, 41).filter(ImageFilter.GaussianBlur(0.8))
    img.save(TEXTURES / "skin.jpg", quality=90)
    return img

def make_normal_map(name, height_img, strength=2.2):
    """Convert a grayscale height image to a tangent-space normal map."""
    h = np.asarray(height_img.convert("L"), dtype=np.float64) / 255.0
    gy, gx = np.gradient(h)
    normal = np.dstack([-gx * strength, gy * strength, np.ones_like(h)])
    # glTF expects OpenGL-style (green up); flip Y accordingly.
    normal[:, :, 1] *= -1
    lens = np.linalg.norm(normal, axis=2, keepdims=True)
    rgb = ((normal / lens) * 0.5 + 0.5) * 255
    img = Image.fromarray(rgb.astype(np.uint8), "RGB")
    img.save(TEXTURES / f"{name}.png", optimize=True)
    return img

def height_canvas(w, h, base=128):
    return Image.new("L", (w, h), base)

def make_normal_maps():
    maps = {}
    # Shirt: vertical cloth folds + weave.
    img = height_canvas(1024, 1024)
    d = ImageDraw.Draw(img)
    for x in range(1024):
        shade = int(128 + 52 * math.sin(x / 26) + 22 * math.sin(x / 7.3))
        d.line((x, 0, x, 1024), fill=shade)
    for _ in range(260):
        x, y = random.randrange(1024), random.randrange(1024)
        d.line((x, y, x + random.randint(-30, 30), y + random.randint(60, 220)),
               fill=random.choice([92, 164]), width=random.choice([3, 5, 8]))
    maps["shirt_normal"] = make_normal_map("shirt_normal", img.filter(ImageFilter.GaussianBlur(2)), 1.7)
    # Pants: denim weave + horizontal creases.
    img = height_canvas(1024, 1024)
    d = ImageDraw.Draw(img)
    for i in range(-1024, 1024, 6):
        d.line((i, 0, i + 1024, 1024), fill=112, width=2)
        d.line((i + 3, 0, i + 1027, 1024), fill=144, width=2)
    for y in range(0, 1024, 128):
        d.line((0, y, 1024, y + random.randint(-14, 14)), fill=88, width=7)
    maps["pants_normal"] = make_normal_map("pants_normal", img.filter(ImageFilter.GaussianBlur(1.2)), 1.5)
    # Tattoo skin: pores and slightly raised ink lines.
    img = height_canvas(1024, 1024)
    d = ImageDraw.Draw(img)
    for _ in range(5200):
        x, y = random.randrange(1024), random.randrange(1024)
        d.ellipse((x-2, y-2, x+2, y+2), fill=random.choice([104, 150]))
    for _ in range(320):
        x, y = random.randrange(1024), random.randrange(1024)
        d.line((x, y, x + random.randint(-18, 18), y + random.randint(50, 180)),
               fill=168, width=random.choice([2, 3, 4]))
    maps["tattoo_normal"] = make_normal_map("tattoo_normal", img.filter(ImageFilter.GaussianBlur(0.8)), 1.1)
    # Hair: long strand grooves.
    img = height_canvas(512, 512)
    d = ImageDraw.Draw(img)
    for _ in range(1500):
        x = random.randrange(512); y = random.randrange(-30, 512)
        d.line((x, y, x + random.randint(-14, 14), y + random.randint(70, 230)),
               fill=random.choice([84, 172]), width=random.choice([1, 2, 3]))
    maps["hair_normal"] = make_normal_map("hair_normal", img.filter(ImageFilter.GaussianBlur(0.7)), 2.0)
    # Skin: fine pores.
    img = height_canvas(512, 512)
    d = ImageDraw.Draw(img)
    for _ in range(4200):
        x, y = random.randrange(512), random.randrange(512)
        d.point((x, y), fill=random.choice([108, 148]))
    maps["skin_normal"] = make_normal_map("skin_normal", img.filter(ImageFilter.GaussianBlur(0.6)), 0.8)
    return maps

def make_reference_textures():
    """Derive face/shirt/tattoo/hair textures from the A-pose reference image.

    Falls back to an empty dict when the reference is not present, in which
    case the procedural textures are used.
    """
    ref_path = PREVIEWS / "referencia_apose_para_ia3d.png"
    if not ref_path.exists():
        return {}
    ref = Image.open(ref_path).convert("RGB")
    out = {}
    # Face: skin canvas, hair on sides/back, face crop centred on u=0 (front).
    face = Image.new("RGB", (512, 512), (196, 143, 108))
    d = ImageDraw.Draw(face)
    d.rectangle((70, 0, 442, 512), fill=(24, 20, 19))          # hair sides/back
    d.rectangle((0, 0, 512, 58), fill=(24, 20, 19))            # hair top
    crop = ref.crop((438, 92, 592, 292)).resize((190, 262))
    for cx in (0, 512):
        face.paste(crop, (cx - 95, 138))
    face = face.filter(ImageFilter.GaussianBlur(0.6))
    face.save(TEXTURES / "face.jpg", quality=92)
    out["face"] = face
    # Shirt: washed black, printed front centred on u=0, plain back at u=0.5.
    shirt = Image.new("RGB", (1024, 1024), (34, 31, 30))
    d = ImageDraw.Draw(shirt)
    for _ in range(2600):
        x, y = random.randrange(1024), random.randrange(1024)
        r = random.randint(14, 70)
        shade = random.choice([(44, 40, 38), (26, 24, 24), (52, 47, 43)])
        d.ellipse((x-r, y-r, x+r, y+r), fill=shade)
    shirt = shirt.filter(ImageFilter.GaussianBlur(6))
    d = ImageDraw.Draw(shirt)
    for cx in (0, 1024):
        # Distressed red lettering, original art inspired by the reference.
        d.text((cx, 330), "GRAVATAI", font=font(104), fill=(168, 26, 26),
               anchor="mm", stroke_width=2, stroke_fill=(110, 16, 16))
        d.text((cx, 428), "FILHO DA ESPERANCA", font=font(40),
               fill=(150, 24, 24), anchor="mm")
        # White circular sigil with a five-point star.
        d.ellipse((cx-58, 492, cx+58, 608), outline=(225, 220, 212), width=7)
        star = []
        for i in range(11):
            ang = -math.pi/2 + i * 4 * math.pi / 5
            star.append((cx + 46*math.cos(ang), 550 + 46*math.sin(ang)))
        d.line(star, fill=(225, 220, 212), width=6)
        d.text((cx, 668), "RS", font=font(54), fill=(196, 188, 176), anchor="mm")
    # Distress the print.
    px = shirt.load()
    for _ in range(5200):
        x, y = random.randrange(1024), random.randrange(240, 720)
        r, g, b = px[x, y]
        if r > 90 and g < 90:
            px[x, y] = (40, 36, 34)
    d = ImageDraw.Draw(shirt)
    f = font(64)
    d.text((512, 300), "RS", font=f, fill=(150, 143, 134), anchor="mm")
    shirt.save(TEXTURES / "shirt.jpg", quality=92)
    out["shirt"] = shirt
    # Tattoo: tile the reference forearm crop.
    arm = ref.crop((706, 512, 884, 772))
    tattoo = Image.new("RGB", (1024, 1024))
    for yy in range(0, 1024, 260):
        for xx in range(0, 1024, 356):
            tile = arm.resize((356, 260))
            if (xx // 356) % 2:
                tile = tile.transpose(Image.FLIP_LEFT_RIGHT)
            tattoo.paste(tile, (xx, yy))
    tattoo = ImageEnhance.Brightness(tattoo).enhance(0.47)
    tattoo = ImageEnhance.Contrast(tattoo).enhance(1.28)
    tattoo = tattoo.filter(ImageFilter.GaussianBlur(0.5))
    tattoo.save(TEXTURES / "tattoo_skin.jpg", quality=92)
    out["tattoo"] = tattoo
    # Hair: tile the reference hair crop.
    hair_crop = ref.crop((398, 58, 626, 312))
    hair = Image.new("RGB", (512, 512))
    for yy in range(0, 512, 254):
        for xx in range(0, 512, 228):
            hair.paste(hair_crop.resize((228, 254)), (xx, yy))
    hair = ImageEnhance.Brightness(hair).enhance(0.34)
    hair = ImageEnhance.Color(hair).enhance(0.55)
    hair = ImageEnhance.Contrast(hair).enhance(1.18)
    hair.save(TEXTURES / "hair.jpg", quality=92)
    out["hair"] = hair
    return out

TEXTURE_IMAGES = {}

def build_textures():
    TEXTURE_IMAGES["tattoo"] = make_tattoo_texture()
    TEXTURE_IMAGES["shirt"] = make_shirt_texture()
    TEXTURE_IMAGES["pants"] = make_pants_texture()
    TEXTURE_IMAGES["hair"] = make_hair_texture()
    TEXTURE_IMAGES["skin"] = make_skin_texture()
    TEXTURE_IMAGES.update(make_normal_maps())
    TEXTURE_IMAGES.update(make_reference_textures())

# name -> (base color RGBA, roughness, metallic, texture key or None)
MATERIALS = {
    # name -> (base color, roughness, metallic, color texture, normal texture)
    "Skin":        ((0.84, 0.70, 0.60, 1), 0.60, 0.00, "skin", "skin_normal"),
    "Face":        ((1.00, 1.00, 1.00, 1), 0.58, 0.00, "face", "skin_normal"),
    "TattooSkin":  ((1.00, 1.00, 1.00, 1), 0.55, 0.00, "tattoo", "tattoo_normal"),
    "Hair":        ((0.94, 0.92, 0.92, 1), 0.38, 0.00, "hair", "hair_normal"),
    "Shirt":       ((1.00, 1.00, 1.00, 1), 0.84, 0.00, "shirt", "shirt_normal"),
    "ShirtPlain":  ((0.075, 0.070, 0.070, 1), 0.86, 0.00, None, "shirt_normal"),
    "CargoPants":  ((1.00, 1.00, 1.00, 1), 0.88, 0.00, "pants", "pants_normal"),
    "Shoe":        ((0.055, 0.052, 0.055, 1), 0.66, 0.00, None, None),
    "Sole":        ((0.74, 0.72, 0.68, 1), 0.80, 0.00, None, None),
    "Leather":     ((0.035, 0.033, 0.035, 1), 0.50, 0.00, None, None),
    "Silver":      ((0.80, 0.82, 0.85, 1), 0.24, 0.94, None, None),
    "EyeDark":     ((0.018, 0.014, 0.012, 1), 0.18, 0.00, None, None),
    "EyeBrown":    ((0.16, 0.075, 0.035, 1), 0.20, 0.00, None, None),
    "EyeWhite":    ((0.93, 0.91, 0.87, 1), 0.26, 0.00, None, None),
    "Lips":        ((0.33, 0.16, 0.14, 1), 0.52, 0.00, None, None),
    "Nail":        ((0.78, 0.66, 0.60, 1), 0.42, 0.00, None, None),
}

# ---------------------------------------------------------------------------
# Character geometry — slim young adult from the supplied reference:
# long wavy black hair, goatee, earring, pendant, washed black metal tee,
# tattoo sleeves, studded wristbands, black cargo pants, wallet chain.
# ---------------------------------------------------------------------------

def torso_skin(y, _t):
    if y < 1.08:
        return blend_weights("Hips", "Spine", (y - 0.94) / 0.14)
    if y < 1.30:
        return blend_weights("Spine", "Chest", (y - 1.08) / 0.22)
    return weights(("Chest", 0.82), ("Neck", 0.18))

def build_torso_and_clothes():
    # Skin underlayer at neck/upper chest so gaps never show through.
    add_lathe("Skin", [
        (0.96, 0.150, 0.105, 0.000),
        (1.10, 0.145, 0.100, 0.002),
        (1.28, 0.168, 0.112, 0.004),
        (1.42, 0.185, 0.108, 0.002),
        (1.50, 0.120, 0.085, 0.000),
        (1.545, 0.062, 0.058, 0.000),
    ], torso_skin, radial=30)
    # Loose washed-black T-shirt: anatomical taper, cloth folds, uneven hem.
    def shirt_shape(theta, y, pos):
        fold = 1.0 + 0.016 * math.sin(theta * 13 + y * 4.0) \
                   + 0.010 * math.sin(theta * 23 - y * 7.0)
        pos = pos.copy()
        pos[0] *= fold
        pos[2] = 0.004 + (pos[2] - 0.004) * (0.97 if math.cos(theta) > 0 else 0.94) * fold
        if y < 0.93:
            pos[1] += 0.009 * math.sin(theta * 7 + 1.2)
        return pos
    add_lathe("Shirt", [
        (0.885, 0.190, 0.129, 0.004),
        (0.960, 0.176, 0.122, 0.004),
        (1.020, 0.168, 0.118, 0.004),
        (1.090, 0.164, 0.115, 0.005),
        (1.160, 0.168, 0.117, 0.005),
        (1.230, 0.178, 0.121, 0.006),
        (1.300, 0.190, 0.125, 0.006),
        (1.365, 0.204, 0.125, 0.005),
        (1.425, 0.203, 0.118, 0.003),
        (1.475, 0.188, 0.106, 0.001),
        (1.515, 0.104, 0.080, -0.002),
        (1.525, 0.067, 0.059, -0.002),
    ], torso_skin, radial=56, uv_v=(1, 0), shape=shirt_shape)
    # Collar ribbing.
    add_torus("Leather", (0, 1.518, -0.002), 0.064, 0.012,
              weights(("Chest", 0.55), ("Neck", 0.45)),
              rotation=quat_euler_xyz(90, 0, 0), major_seg=32, minor_seg=8)
    # Pelvis / cargo trousers top.
    add_lathe("CargoPants", [
        (0.845, 0.168, 0.122, 0.002),
        (0.925, 0.182, 0.130, 0.002),
        (1.005, 0.178, 0.126, 0.003),
        (1.045, 0.170, 0.120, 0.003),
    ], lambda y, t: weights(("Hips", 1)), radial=34)
    # Belt + buckle.
    add_lathe("Leather", [
        (1.005, 0.184, 0.132, 0.003),
        (1.045, 0.182, 0.130, 0.003),
    ], lambda y, t: weights(("Hips", 1)), radial=34)
    add_rounded_box("Silver", (0, 1.025, 0.132), (0.072, 0.038, 0.014),
                    weights(("Hips", 1)), radius=0.006, segments=3)

def build_leg(side):
    s = 1 if side == "L" else -1
    hip = v3(0.105 * s, 0.965, 0)
    knee = v3(0.115 * s, 0.52, 0.008)
    ankle = v3(0.115 * s, 0.115, -0.008)
    # Baggy cargo leg, tapering a little at the ankle.
    pts = [hip + v3(0, 0.035, 0), v3(0.108*s, 0.80, 0.002),
           v3(0.112*s, 0.64, 0.006), knee, v3(0.116*s, 0.36, 0.002),
           v3(0.115*s, 0.20, -0.004), ankle + v3(0, 0.025, 0)]
    radii = [0.100, 0.097, 0.089, 0.081, 0.074, 0.067, 0.060]
    def leg_skin(t, _p):
        if t < 0.48:
            return blend_weights(f"UpperLeg_{side}", f"LowerLeg_{side}",
                                 clamp((t - 0.34) / 0.24, 0, 1))
        return blend_weights(f"LowerLeg_{side}", f"Foot_{side}",
                             clamp((t - 0.86) / 0.14, 0, 1))
    add_tube("CargoPants", pts, radii, leg_skin, radial=22,
             uv_scale=(1, 1.6), ellipse=(0.92, 1.0))
    # Gathered ankle cuff.
    add_tube("CargoPants", [v3(0.115*s, 0.175, -0.006), v3(0.115*s, 0.125, -0.008)],
             [0.064, 0.060], lambda t, p: weights((f"LowerLeg_{side}", 0.7),
                                                  (f"Foot_{side}", 0.3)),
             radial=20)
    # Cargo pocket + flap on the outer thigh.
    pocket_skin = weights((f"UpperLeg_{side}", 1))
    add_rounded_box("CargoPants", (0.205*s, 0.735, 0.018),
                    (0.052, 0.155, 0.128), pocket_skin, radius=0.018, segments=4)
    add_rounded_box("CargoPants", (0.212*s, 0.805, 0.018),
                    (0.045, 0.052, 0.136), pocket_skin, radius=0.014, segments=4)
    add_ellipsoid("Silver", (0.238*s, 0.792, 0.018), (0.008, 0.012, 0.012),
                  pocket_skin, lon=12, lat=8)
    # Front slash pocket hint.
    add_rounded_box("CargoPants", (0.125*s, 0.955, 0.108),
                    (0.105, 0.030, 0.026), weights(("Hips", 1)),
                    radius=0.010, segments=3,
                    rotation=quat_euler_xyz(0, 0, -18*s))
    # Skate shoe: sole, upper, toe cap, heel and laces.
    foot_skin = weights((f"Foot_{side}", 0.78), (f"Toe_{side}", 0.22))
    add_rounded_box("Sole", (0.115*s, 0.032, 0.040), (0.110, 0.045, 0.272),
                    foot_skin, radius=0.020, segments=5)
    add_ellipsoid("Shoe", (0.115*s, 0.082, 0.028), (0.055, 0.052, 0.126),
                  foot_skin, lon=24, lat=16)
    add_ellipsoid("Shoe", (0.115*s, 0.068, 0.132), (0.053, 0.040, 0.056),
                  weights((f"Toe_{side}", 1)), lon=24, lat=14)
    add_rounded_box("Shoe", (0.115*s, 0.105, -0.055), (0.098, 0.105, 0.070),
                    weights((f"Foot_{side}", 1)), radius=0.026, segments=4)
    for i in range(4):
        z = 0.018 + i * 0.034
        y = 0.126 - i * 0.009
        add_tube("Sole", [v3(0.078*s, y, z), v3(0.115*s, y+0.008, z+0.012),
                          v3(0.152*s, y, z)],
                 [0.006, 0.006, 0.006], lambda t, p: foot_skin, radial=8)

def build_arm(side):
    s = 1 if side == "L" else -1
    shoulder = BONE_POS[f"UpperArm_{side}"]
    elbow = BONE_POS[f"Forearm_{side}"]
    wrist = BONE_POS[f"Hand_{side}"]
    # Deltoid / shoulder mass under the sleeve.
    add_ellipsoid("TattooSkin", (0.214*s, 1.450, 0), (0.052, 0.058, 0.054),
                  weights((f"Shoulder_{side}", 0.45), (f"UpperArm_{side}", 0.55)),
                  lon=24, lat=16)
    # Upper arm (tattooed), slightly fuller near the shoulder.
    upper_pts = [shoulder + v3(-0.018*s, 0.018, 0),
                 v3(0.325*s, 1.365, 0.002), v3(0.405*s, 1.285, 0.004), elbow]
    add_tube("TattooSkin", upper_pts, [0.059, 0.057, 0.050, 0.043],
             lambda t, p: blend_weights(f"UpperArm_{side}", f"Forearm_{side}",
                                        clamp((t-0.78)/0.22, 0, 1)),
             radial=22, uv_scale=(1, 0.9), ellipse=(0.94, 1.0))
    # Shirt shoulder cap blending torso into the sleeve.
    add_ellipsoid("ShirtPlain", (0.198*s, 1.468, 0), (0.066, 0.060, 0.060),
                  weights((f"Shoulder_{side}", 0.55), (f"UpperArm_{side}", 0.45)),
                  lon=24, lat=16)
    # Loose short sleeve over the top half of the upper arm.
    sleeve_pts = [v3(0.196*s, 1.472, 0), v3(0.284*s, 1.404, 0.001),
                  v3(0.368*s, 1.322, 0.003), v3(0.416*s, 1.264, 0.004)]
    add_tube("ShirtPlain", sleeve_pts, [0.064, 0.065, 0.062, 0.057],
             lambda t, p: weights((f"Shoulder_{side}", 0.15*(1-t)),
                                   (f"UpperArm_{side}", 0.85+0.15*t)),
             radial=24, cap_start=False, uv_scale=(1, 0.45), ellipse=(0.96, 1.0))
    # Forearm with the skull tattoo texture.
    fore_pts = [elbow, v3(0.545*s, 1.115, 0.010), v3(0.605*s, 1.040, 0.014), wrist]
    add_tube("TattooSkin", fore_pts, [0.044, 0.046, 0.038, 0.030],
             lambda t, p: blend_weights(f"Forearm_{side}", f"Hand_{side}",
                                        clamp((t-0.82)/0.18, 0, 1)),
             radial=22, uv_scale=(1, 1.15), ellipse=(0.92, 1.0))
    # Studded leather wristband.
    band_center = wrist + v3(-0.026*s, 0.034, -0.002)
    direction = norm(wrist - elbow)
    # Build the band as a short tube aligned with the forearm.
    add_tube("Leather", [band_center - direction*0.030, band_center + direction*0.030],
             [0.043, 0.041], lambda t, p: weights((f"Forearm_{side}", 0.65),
                                                  (f"Hand_{side}", 0.35)),
             radial=22)
    _, side_vec, up_vec = frame_for(direction)
    for i in range(10):
        a = 2 * math.pi * i / 10
        pos = band_center + (side_vec*math.cos(a) + up_vec*math.sin(a)) * 0.044
        add_ellipsoid("Silver", pos, (0.0075, 0.0075, 0.0075),
                      weights((f"Forearm_{side}", 0.65), (f"Hand_{side}", 0.35)),
                      lon=10, lat=8)
    build_hand(side)

def build_hand(side):
    s = 1 if side == "L" else -1
    wrist = BONE_POS[f"Hand_{side}"]
    palm_center = wrist + v3(0.020*s, -0.055, 0.004)
    hand_skin = weights((f"Hand_{side}", 1))
    # Palm, slightly cupped by scaling; fingers are separate tapered tubes.
    add_ellipsoid("Skin", palm_center, (0.040, 0.062, 0.018), hand_skin,
                  lon=22, lat=16)
    finger_data = [
        ("Thumb", v3(0.620*s, 0.938, 0.050), v3(0.600*s, 0.875, 0.078), 0.0145),
        ("Index", v3(0.672*s, 0.902, 0.034), v3(0.684*s, 0.812, 0.040), 0.0125),
        ("Middle", v3(0.686*s, 0.898, 0.012), v3(0.700*s, 0.798, 0.016), 0.0130),
        ("Ring", v3(0.686*s, 0.900, -0.011), v3(0.698*s, 0.812, -0.014), 0.0122),
        ("Pinky", v3(0.676*s, 0.906, -0.032), v3(0.684*s, 0.832, -0.038), 0.0108),
    ]
    for name, base, tip, radius in finger_data:
        mid = (base + tip) / 2 + v3(0.004*s, 0.002, 0.004)
        add_tube("Skin", [base, mid, tip], [radius, radius*0.92, radius*0.72],
                 lambda t, p, n=name: blend_weights(f"Hand_{side}", f"{n}_{side}",
                                                    clamp(t*1.25, 0, 1)),
                 radial=12, ellipse=(0.9, 1.0))
        # Fingernail hint.
        add_ellipsoid("Nail", tip + v3(0.001*s, 0.009, 0.009),
                      (0.007, 0.009, 0.0035), weights((f"{name}_{side}", 1)),
                      lon=10, lat=8)

def build_head():
    head_skin = weights(("Head", 0.92), ("Neck", 0.08))
    neck_skin = weights(("Neck", 0.72), ("Chest", 0.28))
    # Neck and trapezius.
    add_tube("Skin", [v3(0, 1.455, -0.004), v3(0, 1.525, 0.000), v3(0, 1.585, 0.004)],
             [0.054, 0.047, 0.044], lambda t, p: neck_skin, radial=24,
             ellipse=(0.92, 1.0))
    add_ellipsoid("Skin", (0, 1.480, -0.018), (0.142, 0.048, 0.078),
                  weights(("Chest", 0.7), ("Neck", 0.3)), lon=28, lat=14)
    # Head sculpted by deformation: brow, cheekbones, tapered jaw, chin.
    def face_deform(pos, local):
        p = pos.copy()
        ly, lz = local[1], local[2]
        # Width profile from crown to chin.
        if ly > 0.55:
            width = 0.97
        elif ly > 0.12:
            width = 1.00
        elif ly > -0.28:
            width = 1.03          # cheekbones
        elif ly > -0.68:
            width = 0.84          # jaw
        else:
            width = 0.64          # chin
        p[0] *= width
        if lz > 0:
            if ly > 0.42:
                p[2] -= 0.010 * (ly - 0.42)          # forehead slope
            elif 0.05 < ly <= 0.42:
                p[2] += 0.004                        # brow ridge
            elif -0.72 < ly <= -0.45:
                p[2] -= 0.006                        # mouth recess
            elif ly <= -0.72:
                p[2] += 0.008                        # chin projection
        if lz < -0.55:
            p[2] += 0.010 * (-lz - 0.55)             # flatter occiput
        return p
    add_ellipsoid("Face", (0, 1.698, 0.004), (0.089, 0.117, 0.099),
                  head_skin, lon=48, lat=34, deform=face_deform)
    for s in (1, -1):
        # Ear.
        add_ellipsoid("Skin", (0.094*s, 1.684, 0.000), (0.013, 0.029, 0.021),
                      head_skin, lon=16, lat=12)
    # Nose: bridge, tip and nostril base.
    add_tube("Skin", [v3(0, 1.706, 0.098), v3(0, 1.684, 0.112), v3(0, 1.664, 0.109)],
             [0.010, 0.0125, 0.015], lambda t, p: head_skin, radial=16,
             ellipse=(0.80, 1.0))
    add_ellipsoid("Skin", (0, 1.656, 0.103), (0.019, 0.009, 0.011),
                  head_skin, lon=18, lat=12)
    # Small hoop earring on the character's left ear.
    add_torus("Silver", (0.100, 1.652, 0.002), 0.015, 0.003, head_skin,
              rotation=quat_euler_xyz(0, 90, 0), major_seg=24, minor_seg=8)
    build_hair(head_skin)
    build_necklace()

def build_hair(head_skin):
    # Scalp mass with a defined hairline; face stays open.
    def scalp_deform(pos, local):
        p = pos.copy()
        if local[2] > 0.22 and local[1] < 0.38:
            p[2] -= 0.060 * (local[2] - 0.22)
            p[1] += 0.020
        if local[1] > 0.72:
            p[1] += 0.010 * (local[1] - 0.72)   # slight volume on top
        return p
    add_ellipsoid("Hair", (0, 1.734, -0.026), (0.097, 0.120, 0.101),
                  head_skin, lon=44, lat=30, deform=scalp_deform)
    # Many thin wavy locks around sides/back; varied length, centre parting.
    locks = []
    count = 52
    for i in range(count):
        a = math.radians(38 + i * (284 / (count - 1)))
        x = math.sin(a) * 0.099
        z = math.cos(a) * 0.099 - 0.014
        top_y = 1.806 - 0.052 * abs(math.sin(a)) - 0.018 * max(0.0, math.cos(a))
        back = max(0.0, -math.cos(a))
        length = 0.195 + 0.065 * random.random() + 0.070 * back
        sway = random.uniform(-0.028, 0.028)
        wave = random.uniform(0.014, 0.028)
        pts = []
        for k in range(5):
            t = k / 4
            bow = 1.0 + 0.10 * math.sin(t * math.pi)
            pts.append(v3(
                x * (0.70 + 0.34 * t) * bow + sway * math.sin(t * 5.2 + i),
                top_y - length * t,
                z * (0.70 + 0.34 * t) * bow + wave * math.sin(t * 4.4 + i * 1.7),
            ))
        locks.append((pts, random.uniform(0.0135, 0.0195)))
    # Front strands sweeping from the parting down beside the face.
    for s in (1, -1):
        for k in range(4):
            x0 = s * (0.014 + k * 0.018)
            pts = [
                v3(x0, 1.812 - k * 0.006, 0.058 - k * 0.008),
                v3(x0 + s * 0.034, 1.748 - k * 0.008, 0.078 - k * 0.007),
                v3(s * (0.082 + k * 0.006), 1.672 - k * 0.014, 0.072 - k * 0.006),
                v3(s * (0.090 + k * 0.005), 1.592 - k * 0.020, 0.056 - k * 0.005),
                v3(s * (0.096 + k * 0.004), 1.562 - k * 0.020, 0.042 - k * 0.004),
            ]
            locks.append((pts, 0.0145 - k * 0.0012))
    for pts, r in locks:
        add_tube("Hair", pts, [r, r * 1.06, r * 0.96, r * 0.72, r * 0.38],
                 lambda t, p: head_skin, radial=10, uv_scale=(1, 2.4),
                 ellipse=(0.60, 1.0))

def build_necklace():
    skin = weights(("Chest", 0.62), ("Neck", 0.38))
    # Chain dipping to the sternum.
    pts = []
    for i in range(25):
        t = i / 24
        ang = math.pi * (1 - t)  # from one side of neck to the other, front low
        x = math.cos(ang) * 0.082
        y = 1.520 - math.sin(ang) * 0.145
        z = 0.030 + math.sin(ang) * 0.092
        pts.append(v3(x, y, z))
    add_tube("Silver", pts, [0.0038] * len(pts), lambda t, p: skin, radial=8)
    # Circular pendant with a five-point star.
    center = v3(0, 1.362, 0.132)
    add_torus("Silver", center, 0.023, 0.0038, skin, major_seg=36, minor_seg=8)
    star = []
    for i in range(5):
        ang = math.pi/2 + i * 4 * math.pi / 5
        star.append(center + v3(math.cos(ang)*0.019, math.sin(ang)*0.019, 0.002))
    star.append(star[0])
    add_tube("Silver", star, [0.0028] * len(star), lambda t, p: skin, radial=6)

def build_wallet_chain():
    skin = weights(("Hips", 1))
    # Sagging chain from front belt loop to the side pocket.
    pts = []
    for i in range(21):
        t = i / 20
        x = 0.055 + t * 0.150
        y = 1.012 - math.sin(t * math.pi) * 0.150 - t * 0.035
        z = 0.126 - t * 0.045 + math.sin(t * math.pi) * 0.018
        pts.append(v3(x, y, z))
    add_tube("Silver", pts, [0.0045] * len(pts), lambda t, p: skin, radial=8)
    for i in range(0, 21, 2):
        add_torus("Silver", pts[i], 0.010, 0.0026, skin,
                  rotation=quat_euler_xyz(18 if i % 4 else 72, 25, 0),
                  major_seg=14, minor_seg=6)

def build_character():
    build_torso_and_clothes()
    build_leg("L")
    build_leg("R")
    build_arm("L")
    build_arm("R")
    build_head()
    build_wallet_chain()

# ---------------------------------------------------------------------------
# Animation library
# Rotations are Euler degrees relative to the A-pose bind skeleton.
# Character faces +Z: limb swing forward = negative X, knee bend = +X,
# torso lean forward = +X, left-arm raise = +Z, right-arm raise = -Z.
# ---------------------------------------------------------------------------

BASE_POSE = {
    "Hips": (0, 0, 0), "Spine": (2, 0, 0), "Chest": (2, 0, 0),
    "Neck": (-2, 0, 0), "Head": (-2, 0, 0),
    "Shoulder_L": (0, 0, -4), "UpperArm_L": (2, 0, -27),
    "Forearm_L": (-11, 0, -4), "Hand_L": (0, 0, -2),
    "Shoulder_R": (0, 0, 4), "UpperArm_R": (2, 0, 27),
    "Forearm_R": (-11, 0, 4), "Hand_R": (0, 0, 2),
    "UpperLeg_L": (0, 0, 1.5), "LowerLeg_L": (3, 0, 0), "Foot_L": (-3, 0, 0),
    "UpperLeg_R": (0, 0, -1.5), "LowerLeg_R": (3, 0, 0), "Foot_R": (-3, 0, 0),
}
for _side in ("L", "R"):
    for _finger in ("Thumb", "Index", "Middle", "Ring", "Pinky"):
        BASE_POSE[f"{_finger}_{_side}"] = (-8, 0, 0)

def pose(**overrides):
    p = dict(BASE_POSE)
    p.update(overrides)
    return p

def gait_pose(phase, thigh=30, knee=42, arm=22, lean=5, bob=0.028,
              elbow=18, crouch=0.0, backward=False):
    direction = -1 if backward else 1
    a = 2 * math.pi * phase * direction
    s, c = math.sin(a), math.cos(a)
    def leg(offset):
        ph = phase + offset
        swing = -thigh * math.sin(2 * math.pi * ph * direction)
        bend_phase = ph - 0.5 if not backward else ph
        bend = 4 + knee * max(0.0, math.sin(2 * math.pi * bend_phase)) ** 1.35
        ankle = -(swing + bend) * 0.42 - 4 * math.cos(2 * math.pi * ph * direction)
        return swing, bend, ankle
    l_thigh, l_knee, l_ankle = leg(0.0)
    r_thigh, r_knee, r_ankle = leg(0.5)
    crouch_thigh = -72 * crouch
    crouch_knee = 96 * crouch
    root_y = -bob * (0.5 - 0.5 * math.cos(4 * math.pi * phase)) - 0.335 * crouch
    return pose(
        Hips=(lean * 0.35 + 16*crouch, 7*s, 3.5*c),
        Spine=(lean * 0.45 + 10*crouch, -5*s, -2*c),
        Chest=(lean * 0.55 + 8*crouch, -7*s, -2.5*c),
        Neck=(-lean * 0.45 - 12*crouch, 4*s, 0),
        Head=(-lean * 0.35 - 8*crouch, 3*s, 0),
        UpperArm_L=(arm*s + 8*crouch, 0, -27 - 3*c),
        Forearm_L=(-elbow - 10*max(0, -s) - 18*crouch, 0, -4),
        UpperArm_R=(-arm*s + 8*crouch, 0, 27 + 3*c),
        Forearm_R=(-elbow - 10*max(0, s) - 18*crouch, 0, 4),
        UpperLeg_L=(l_thigh + crouch_thigh, 0, 1.5),
        LowerLeg_L=(l_knee + crouch_knee, 0, 0),
        Foot_L=(l_ankle - 25*crouch, 0, 0),
        UpperLeg_R=(r_thigh + crouch_thigh, 0, -1.5),
        LowerLeg_R=(r_knee + crouch_knee, 0, 0),
        Foot_R=(r_ankle - 25*crouch, 0, 0),
    ), (0.0, root_y, 0.0)

def idle_pose(phase, look=False):
    a = 2 * math.pi * phase
    breath = math.sin(a)
    yaw = 24 * math.sin(a * 0.5) if look else 3 * math.sin(a * 0.5)
    return pose(
        Hips=(0, 1.5*math.sin(a*0.5), 1.2*math.sin(a*0.5)),
        Spine=(2 + 1.1*breath, 0, 0),
        Chest=(2 + 1.5*breath, 1.5*math.sin(a*0.5), 0),
        Neck=(-2, yaw*0.45, 0), Head=(-2 + 1.5*math.sin(a+0.7), yaw, 1.5*math.sin(a*0.5)),
        UpperArm_L=(2 + 2.2*breath, 0, -27 - 1.4*breath),
        Forearm_L=(-11 - 2*breath, 0, -4),
        UpperArm_R=(2 + 2.2*breath, 0, 27 + 1.4*breath),
        Forearm_R=(-11 - 2*breath, 0, 4),
    ), (0, 0.006*breath, 0)

def strafe_pose(phase, side=1):
    a = 2 * math.pi * phase
    s = math.sin(a)
    lead = max(0.0, s)
    trail = max(0.0, -s)
    return pose(
        Hips=(4, -8*side, 4*s*side), Spine=(4, 5*side, -2*s),
        Chest=(5, 8*side, -3*s), Head=(-4, -6*side, 0),
        UpperArm_L=(10*s, 0, -31), Forearm_L=(-24, 0, -5),
        UpperArm_R=(-10*s, 0, 31), Forearm_R=(-24, 0, 5),
        UpperLeg_L=(-7*lead, 0, 4 + 17*lead*side if side > 0 else 4 - 8*trail),
        LowerLeg_L=(8 + 24*trail, 0, 0), Foot_L=(-6, 0, 0),
        UpperLeg_R=(-7*trail, 0, -4 - 17*lead if side < 0 else -4 + 8*trail),
        LowerLeg_R=(8 + 24*lead, 0, 0), Foot_R=(-6, 0, 0),
    ), (0.035*s*side, -0.018*(0.5-0.5*math.cos(2*a)), 0)

def turn_pose(phase, side=1):
    a = 2 * math.pi * phase
    return pose(
        Hips=(3, 16*side*math.sin(a), 2*math.cos(a)),
        Chest=(4, 10*side*math.sin(a+0.4), 0),
        Head=(-3, 12*side, 0),
        UpperArm_L=(12*math.sin(a), 0, -30), Forearm_L=(-20, 0, -5),
        UpperArm_R=(-12*math.sin(a), 0, 30), Forearm_R=(-20, 0, 5),
        UpperLeg_L=(-18*max(0, math.sin(a)), 0, 5),
        LowerLeg_L=(10 + 34*max(0, math.sin(a-0.7)), 0, 0),
        UpperLeg_R=(-18*max(0, -math.sin(a)), 0, -5),
        LowerLeg_R=(10 + 34*max(0, -math.sin(a-0.7)), 0, 0),
    ), (0, -0.016*(0.5-0.5*math.cos(2*a)), 0)

def fall_pose(phase):
    a = 2 * math.pi * phase
    return pose(
        Hips=(-4, 4*math.sin(a), 3*math.sin(a*0.5)),
        Spine=(-5, 0, 0), Chest=(-6, 3*math.cos(a), 0), Head=(7, 0, 0),
        UpperArm_L=(-18 + 16*math.sin(a), 0, 38 + 12*math.cos(a)),
        Forearm_L=(-24, 0, 10),
        UpperArm_R=(-18 - 16*math.sin(a), 0, -38 - 12*math.cos(a)),
        Forearm_R=(-24, 0, -10),
        UpperLeg_L=(-22 + 9*math.sin(a), 0, 8), LowerLeg_L=(38, 0, 0),
        Foot_L=(18, 0, 0),
        UpperLeg_R=(-14 - 9*math.sin(a), 0, -8), LowerLeg_R=(48, 0, 0),
        Foot_R=(18, 0, 0),
    ), (0, 0.02*math.sin(a), 0)

def ladder_pose(phase):
    a = 2 * math.pi * phase
    s = math.sin(a)
    return pose(
        Hips=(10, 5*s, 3*s), Spine=(8, -4*s, 0), Chest=(8, -5*s, 0),
        Head=(-13, 0, 0),
        UpperArm_L=(-84 + 30*s, 0, 58), Forearm_L=(-34 - 30*max(0, -s), 0, 10),
        UpperArm_R=(-84 - 30*s, 0, -58), Forearm_R=(-34 - 30*max(0, s), 0, -10),
        UpperLeg_L=(-58 + 34*s, 0, 7), LowerLeg_L=(72 - 28*s, 0, 0),
        Foot_L=(8, 0, 0),
        UpperLeg_R=(-58 - 34*s, 0, -7), LowerLeg_R=(72 + 28*s, 0, 0),
        Foot_R=(8, 0, 0),
    ), (0.018*s, 0.035*math.sin(2*a), 0)

def swim_pose(phase):
    a = 2 * math.pi * phase
    s, c = math.sin(a), math.cos(a)
    return pose(
        Hips=(76, 7*s, 5*c), Spine=(5, -4*s, 0), Chest=(4, -6*s, 0),
        Neck=(-42, 0, 0), Head=(-38, 8*s, 0),
        UpperArm_L=(-72 + 72*s, 0, 42*c), Forearm_L=(-28 - 34*max(0, c), 0, 8),
        UpperArm_R=(-72 - 72*s, 0, -42*c), Forearm_R=(-28 - 34*max(0, -c), 0, -8),
        UpperLeg_L=(16*math.sin(2*a), 0, 3), LowerLeg_L=(18 + 16*max(0, math.cos(2*a)), 0, 0),
        Foot_L=(38, 0, 0),
        UpperLeg_R=(-16*math.sin(2*a), 0, -3), LowerLeg_R=(18 + 16*max(0, -math.cos(2*a)), 0, 0),
        Foot_R=(38, 0, 0),
    ), (0, 0.16 + 0.025*c, 0)

def greet_pose(phase):
    a = 2 * math.pi * phase
    wave = math.sin(a * 3)
    return pose(
        Chest=(2, -6, 0), Head=(-3, -7, 3),
        UpperArm_R=(-12, 0, -128), Forearm_R=(-16, 0, -24 + 22*wave),
        Hand_R=(0, 0, 18*wave),
        UpperArm_L=(3, 0, -28), Forearm_L=(-13, 0, -4),
    ), (0, 0.008*abs(math.sin(a)), 0)

# Keyframed one-shot actions: (time, pose overrides, root offset)
def key_clip(keys):
    return [(t, pose(**over), root) for t, over, root in keys]

JUMP_KEYS = key_clip([
    (0.00, {}, (0, 0, 0)),
    (0.16, {"Hips": (18,0,0), "Spine": (16,0,0), "Chest": (14,0,0),
            "UpperArm_L": (42,0,-20), "UpperArm_R": (42,0,20),
            "Forearm_L": (-8,0,-3), "Forearm_R": (-8,0,3),
            "UpperLeg_L": (-62,0,3), "UpperLeg_R": (-62,0,-3),
            "LowerLeg_L": (82,0,0), "LowerLeg_R": (82,0,0),
            "Foot_L": (-24,0,0), "Foot_R": (-24,0,0)}, (0, -0.24, -0.03)),
    (0.34, {"Hips": (-5,0,0), "Spine": (-6,0,0), "Chest": (-7,0,0),
            "Head": (5,0,0),
            "UpperArm_L": (-104,0,52), "UpperArm_R": (-104,0,-52),
            "Forearm_L": (-18,0,5), "Forearm_R": (-18,0,-5),
            "UpperLeg_L": (14,0,3), "UpperLeg_R": (18,0,-3),
            "LowerLeg_L": (22,0,0), "LowerLeg_R": (30,0,0),
            "Foot_L": (34,0,0), "Foot_R": (34,0,0)}, (0, 0.20, 0.10)),
    (0.58, {"Hips": (4,0,0), "Chest": (2,0,0),
            "UpperArm_L": (-48,0,34), "UpperArm_R": (-48,0,-34),
            "Forearm_L": (-28,0,8), "Forearm_R": (-28,0,-8),
            "UpperLeg_L": (-42,0,6), "UpperLeg_R": (-26,0,-6),
            "LowerLeg_L": (72,0,0), "LowerLeg_R": (58,0,0),
            "Foot_L": (16,0,0), "Foot_R": (16,0,0)}, (0, 0.34, 0.24)),
    (0.86, {"Hips": (8,0,0), "Chest": (8,0,0),
            "UpperArm_L": (-18,0,8), "UpperArm_R": (-18,0,-8),
            "UpperLeg_L": (-24,0,4), "UpperLeg_R": (-14,0,-4),
            "LowerLeg_L": (34,0,0), "LowerLeg_R": (28,0,0)}, (0, 0.02, 0.40)),
    (1.00, {}, (0, 0, 0.46)),
])

LAND_KEYS = key_clip([
    (0.00, {"UpperArm_L": (-34,0,18), "UpperArm_R": (-34,0,-18),
            "UpperLeg_L": (-20,0,4), "UpperLeg_R": (-12,0,-4),
            "LowerLeg_L": (26,0,0), "LowerLeg_R": (22,0,0)}, (0, 0.03, 0)),
    (0.18, {"Hips": (20,0,0), "Spine": (18,0,0), "Chest": (16,0,0),
            "UpperArm_L": (30,0,-16), "UpperArm_R": (30,0,16),
            "UpperLeg_L": (-68,0,5), "UpperLeg_R": (-60,0,-5),
            "LowerLeg_L": (92,0,0), "LowerLeg_R": (84,0,0),
            "Foot_L": (-26,0,0), "Foot_R": (-26,0,0)}, (0, -0.27, 0.05)),
    (0.48, {"Hips": (7,0,0), "Chest": (6,0,0),
            "UpperLeg_L": (-28,0,3), "UpperLeg_R": (-24,0,-3),
            "LowerLeg_L": (38,0,0), "LowerLeg_R": (34,0,0)}, (0, -0.10, 0.08)),
    (0.72, {}, (0, 0, 0.10)),
])

VAULT_KEYS = key_clip([
    (0.00, {"Hips": (8,0,0), "Chest": (10,0,0),
            "UpperArm_L": (-28,0,-24), "UpperArm_R": (24,0,26),
            "UpperLeg_L": (-38,0,3), "UpperLeg_R": (24,0,-3),
            "LowerLeg_L": (42,0,0), "LowerLeg_R": (18,0,0)}, (0, -0.05, 0)),
    (0.28, {"Hips": (24,-10,0), "Spine": (20,-8,0), "Chest": (20,-10,0),
            "Head": (-16,8,0),
            "UpperArm_L": (-76,0,-8), "Forearm_L": (-8,0,-2),
            "UpperArm_R": (48,0,42), "Forearm_R": (-34,0,8),
            "UpperLeg_L": (-76,0,10), "UpperLeg_R": (-34,0,-18),
            "LowerLeg_L": (96,0,0), "LowerLeg_R": (74,0,0)}, (0.04, 0.34, 0.48)),
    (0.55, {"Hips": (30,-14,4), "Chest": (24,-12,0), "Head": (-18,10,0),
            "UpperArm_L": (-54,0,18), "Forearm_L": (-42,0,6),
            "UpperArm_R": (62,0,52), "Forearm_R": (-48,0,10),
            "UpperLeg_L": (-88,0,14), "UpperLeg_R": (-58,0,-22),
            "LowerLeg_L": (112,0,0), "LowerLeg_R": (96,0,0)}, (0.06, 0.48, 0.88)),
    (0.82, {"Hips": (14,-6,0), "Chest": (14,-5,0),
            "UpperArm_L": (-24,0,-18), "UpperArm_R": (22,0,30),
            "UpperLeg_L": (-34,0,5), "UpperLeg_R": (20,0,-5),
            "LowerLeg_L": (48,0,0), "LowerLeg_R": (24,0,0)}, (0.02, 0.05, 1.22)),
    (1.05, {}, (0, 0, 1.38)),
])

MANTLE_KEYS = key_clip([
    (0.00, {"Hips": (6,0,0), "Chest": (6,0,0), "Head": (-16,0,0),
            "UpperArm_L": (-96,0,60), "UpperArm_R": (-96,0,-60),
            "Forearm_L": (-16,0,4), "Forearm_R": (-16,0,-4),
            "UpperLeg_L": (-18,0,5), "UpperLeg_R": (-8,0,-5),
            "LowerLeg_L": (34,0,0), "LowerLeg_R": (28,0,0)}, (0, 0, 0)),
    (0.34, {"Hips": (16,0,0), "Spine": (14,0,0), "Chest": (14,0,0),
            "Head": (-18,0,0),
            "UpperArm_L": (-80,0,44), "UpperArm_R": (-80,0,-44),
            "Forearm_L": (-76,0,5), "Forearm_R": (-76,0,-5),
            "UpperLeg_L": (-72,0,9), "UpperLeg_R": (-42,0,-9),
            "LowerLeg_L": (96,0,0), "LowerLeg_R": (72,0,0)}, (0, 0.38, 0.20)),
    (0.66, {"Hips": (28,-8,0), "Spine": (24,-6,0), "Chest": (22,-7,0),
            "Head": (-20,6,0),
            "UpperArm_L": (-58,0,-12), "UpperArm_R": (-72,0,-4),
            "Forearm_L": (-92,0,-4), "Forearm_R": (-70,0,-3),
            "UpperLeg_L": (-96,0,12), "UpperLeg_R": (-66,0,-12),
            "LowerLeg_L": (118,0,0), "LowerLeg_R": (92,0,0)}, (0.03, 0.72, 0.42)),
    (0.94, {"Hips": (18,0,0), "Chest": (16,0,0),
            "UpperArm_L": (24,0,-18), "UpperArm_R": (18,0,18),
            "UpperLeg_L": (-58,0,6), "UpperLeg_R": (-34,0,-6),
            "LowerLeg_L": (76,0,0), "LowerLeg_R": (52,0,0)}, (0, 0.94, 0.58)),
    (1.20, {}, (0, 1.00, 0.68)),
])

PICKUP_KEYS = key_clip([
    (0.00, {}, (0, 0, 0)),
    (0.42, {"Hips": (34,0,0), "Spine": (30,0,0), "Chest": (26,0,0),
            "Head": (-24,0,0),
            "UpperArm_R": (-72,0,12), "Forearm_R": (-12,0,3),
            "UpperArm_L": (18,0,-24), "Forearm_L": (-22,0,-5),
            "UpperLeg_L": (-48,0,5), "UpperLeg_R": (-34,0,-5),
            "LowerLeg_L": (66,0,0), "LowerLeg_R": (52,0,0),
            "Foot_L": (-20,0,0), "Foot_R": (-20,0,0)}, (0, -0.30, 0.08)),
    (0.68, {"Hips": (38,0,0), "Spine": (32,0,0), "Chest": (28,0,0),
            "Head": (-26,0,0), "UpperArm_R": (-82,0,10),
            "Forearm_R": (-28,0,3),
            "UpperLeg_L": (-52,0,5), "UpperLeg_R": (-38,0,-5),
            "LowerLeg_L": (70,0,0), "LowerLeg_R": (56,0,0)}, (0, -0.33, 0.10)),
    (1.08, {"Hips": (8,0,0), "Chest": (8,0,0), "Head": (-8,0,0),
            "UpperArm_R": (-38,0,18), "Forearm_R": (-64,0,6),
            "UpperLeg_L": (-20,0,3), "UpperLeg_R": (-16,0,-3),
            "LowerLeg_L": (28,0,0), "LowerLeg_R": (24,0,0)}, (0, -0.08, 0.04)),
    (1.35, {}, (0, 0, 0)),
])

PUNCH_KEYS = key_clip([
    (0.00, {"Hips": (4,-18,0), "Chest": (5,-24,0), "Head": (-4,14,0),
            "UpperArm_L": (-62,0,-14), "Forearm_L": (-104,0,-4),
            "UpperArm_R": (18,0,34), "Forearm_R": (-118,0,8),
            "UpperLeg_L": (-16,0,5), "UpperLeg_R": (12,0,-6),
            "LowerLeg_L": (24,0,0), "LowerLeg_R": (18,0,0)}, (0, -0.04, 0)),
    (0.16, {"Hips": (7,26,0), "Spine": (7,24,0), "Chest": (8,34,0),
            "Head": (-5,-18,0),
            "UpperArm_L": (28,0,-38), "Forearm_L": (-96,0,-8),
            "UpperArm_R": (-88,0,4), "Forearm_R": (-4,0,2),
            "UpperLeg_L": (-24,0,5), "UpperLeg_R": (20,0,-7),
            "LowerLeg_L": (30,0,0), "LowerLeg_R": (12,0,0),
            "Foot_R": (28,0,0)}, (0, -0.02, 0.16)),
    (0.34, {"Hips": (5,10,0), "Chest": (6,14,0), "Head": (-4,-8,0),
            "UpperArm_R": (-58,0,18), "Forearm_R": (-72,0,5),
            "UpperArm_L": (-34,0,-24), "Forearm_L": (-98,0,-5)}, (0, -0.03, 0.10)),
    (0.58, {}, (0, 0, 0.06)),
])

KICK_KEYS = key_clip([
    (0.00, {"Hips": (5,-12,0), "Chest": (6,-16,0), "Head": (-5,10,0),
            "UpperArm_L": (-42,0,-28), "Forearm_L": (-72,0,-6),
            "UpperArm_R": (20,0,36), "Forearm_R": (-66,0,8),
            "UpperLeg_L": (-12,0,5), "UpperLeg_R": (16,0,-6),
            "LowerLeg_L": (20,0,0), "LowerLeg_R": (42,0,0)}, (0, -0.05, 0)),
    (0.22, {"Hips": (10,-28,5), "Spine": (8,-22,0), "Chest": (8,-28,0),
            "Head": (-6,18,0),
            "UpperArm_L": (-58,0,-44), "Forearm_L": (-54,0,-8),
            "UpperArm_R": (52,0,58), "Forearm_R": (-38,0,10),
            "UpperLeg_L": (-8,0,7), "UpperLeg_R": (-58,0,-10),
            "LowerLeg_L": (16,0,0), "LowerLeg_R": (104,0,0)}, (0, 0.02, 0.05)),
    (0.38, {"Hips": (12,-42,7), "Spine": (9,-34,0), "Chest": (9,-40,0),
            "Head": (-7,26,0),
            "UpperArm_L": (-72,0,-58), "Forearm_L": (-42,0,-10),
            "UpperArm_R": (68,0,72), "Forearm_R": (-30,0,12),
            "UpperLeg_L": (-5,0,8), "UpperLeg_R": (-96,0,-12),
            "LowerLeg_L": (14,0,0), "LowerLeg_R": (8,0,0),
            "Foot_R": (24,0,0)}, (0, 0.05, 0.16)),
    (0.66, {"Hips": (7,-18,3), "Chest": (7,-20,0),
            "UpperLeg_R": (-44,0,-8), "LowerLeg_R": (72,0,0),
            "UpperArm_L": (-36,0,-34), "UpperArm_R": (34,0,44)}, (0, -0.02, 0.10)),
    (0.92, {}, (0, 0, 0.08)),
])

SIT_KEYS = key_clip([
    (0.00, {}, (0, 0, 0)),
    (0.55, {"Hips": (8,0,0), "Spine": (8,0,0), "Chest": (8,0,0),
            "UpperArm_L": (-18,0,-22), "UpperArm_R": (-18,0,22),
            "Forearm_L": (-38,0,-5), "Forearm_R": (-38,0,5),
            "UpperLeg_L": (-88,0,6), "UpperLeg_R": (-88,0,-6),
            "LowerLeg_L": (88,0,0), "LowerLeg_R": (88,0,0),
            "Foot_L": (-4,0,0), "Foot_R": (-4,0,0)}, (0, -0.46, -0.06)),
    (1.10, {"Hips": (9,0,0), "Spine": (9,0,0), "Chest": (9,0,0),
            "Head": (-6,0,0),
            "UpperArm_L": (-24,0,-20), "UpperArm_R": (-24,0,20),
            "Forearm_L": (-48,0,-5), "Forearm_R": (-48,0,5),
            "UpperLeg_L": (-88,0,7), "UpperLeg_R": (-88,0,-7),
            "LowerLeg_L": (88,0,0), "LowerLeg_R": (88,0,0)}, (0, -0.46, -0.06)),
])

DRIVE_KEYS = key_clip([
    (0.00, {"Hips": (7,0,0), "Spine": (7,0,0), "Chest": (7,0,0),
            "Head": (-7,0,0),
            "UpperArm_L": (-58,0,-10), "UpperArm_R": (-58,0,10),
            "Forearm_L": (-34,0,-8), "Forearm_R": (-34,0,8),
            "UpperLeg_L": (-82,0,8), "UpperLeg_R": (-76,0,-8),
            "LowerLeg_L": (72,0,0), "LowerLeg_R": (58,0,0),
            "Foot_L": (-8,0,0), "Foot_R": (-22,0,0)}, (0, -0.44, -0.04)),
    (0.70, {"Hips": (7,0,0), "Spine": (7,2,0), "Chest": (7,4,0),
            "Head": (-7,16,0),
            "UpperArm_L": (-62,0,-4), "UpperArm_R": (-52,0,18),
            "Forearm_L": (-42,0,-10), "Forearm_R": (-24,0,10),
            "UpperLeg_L": (-82,0,8), "UpperLeg_R": (-76,0,-8),
            "LowerLeg_L": (72,0,0), "LowerLeg_R": (66,0,0),
            "Foot_R": (-12,0,0)}, (0, -0.44, -0.04)),
    (1.40, {"Hips": (7,0,0), "Spine": (7,-2,0), "Chest": (7,-4,0),
            "Head": (-7,-14,0),
            "UpperArm_L": (-52,0,-18), "UpperArm_R": (-62,0,4),
            "Forearm_L": (-24,0,-10), "Forearm_R": (-42,0,10),
            "UpperLeg_L": (-82,0,8), "UpperLeg_R": (-76,0,-8),
            "LowerLeg_L": (72,0,0), "LowerLeg_R": (58,0,0),
            "Foot_R": (-22,0,0)}, (0, -0.44, -0.04)),
    (2.10, {"Hips": (7,0,0), "Spine": (7,0,0), "Chest": (7,0,0),
            "Head": (-7,0,0),
            "UpperArm_L": (-58,0,-10), "UpperArm_R": (-58,0,10),
            "Forearm_L": (-34,0,-8), "Forearm_R": (-34,0,8),
            "UpperLeg_L": (-82,0,8), "UpperLeg_R": (-76,0,-8),
            "LowerLeg_L": (72,0,0), "LowerLeg_R": (58,0,0)}, (0, -0.44, -0.04)),
])

PHONE_KEYS = key_clip([
    (0.00, {}, (0, 0, 0)),
    (0.45, {"Chest": (5,-5,0), "Head": (18,-8,0), "Neck": (12,-4,0),
            "UpperArm_R": (-34,0,14), "Forearm_R": (-112,0,10),
            "Hand_R": (-18,0,8),
            "UpperArm_L": (4,0,-28), "Forearm_L": (-18,0,-4)}, (0, -0.01, 0)),
    (1.20, {"Chest": (5,-5,0), "Head": (20,-4,2), "Neck": (13,-2,0),
            "UpperArm_R": (-36,0,13), "Forearm_R": (-116,0,11),
            "Hand_R": (-22,0,10)}, (0, -0.012, 0)),
    (1.90, {"Chest": (5,-5,0), "Head": (18,-10,-2), "Neck": (12,-5,0),
            "UpperArm_R": (-34,0,15), "Forearm_R": (-110,0,9),
            "Hand_R": (-16,0,7)}, (0, -0.01, 0)),
    (2.40, {}, (0, 0, 0)),
])

HIT_KEYS = key_clip([
    (0.00, {}, (0, 0, 0)),
    (0.12, {"Hips": (-10,18,6), "Spine": (-12,14,4), "Chest": (-14,20,5),
            "Head": (-16,24,8),
            "UpperArm_L": (-42,0,28), "UpperArm_R": (36,0,58),
            "Forearm_L": (-54,0,10), "Forearm_R": (-42,0,12),
            "UpperLeg_L": (-18,0,7), "UpperLeg_R": (14,0,-8),
            "LowerLeg_L": (30,0,0), "LowerLeg_R": (20,0,0)}, (-0.05, -0.03, -0.10)),
    (0.38, {"Hips": (6,8,2), "Chest": (6,10,2), "Head": (4,10,2),
            "UpperArm_L": (-18,0,-12), "UpperArm_R": (12,0,34),
            "UpperLeg_L": (-12,0,5), "UpperLeg_R": (8,0,-5),
            "LowerLeg_L": (24,0,0), "LowerLeg_R": (16,0,0)}, (-0.02, -0.05, -0.06)),
    (0.72, {}, (0, 0, -0.03)),
])

DEATH_KEYS = key_clip([
    (0.00, {}, (0, 0, 0)),
    (0.35, {"Hips": (-18,10,8), "Spine": (-16,8,5), "Chest": (-18,12,6),
            "Head": (-22,16,10),
            "UpperArm_L": (-36,0,42), "UpperArm_R": (28,0,66),
            "UpperLeg_L": (-16,0,8), "UpperLeg_R": (12,0,-9),
            "LowerLeg_L": (28,0,0), "LowerLeg_R": (18,0,0)}, (0, -0.08, -0.12)),
    (0.85, {"Hips": (-72,6,10), "Spine": (-10,4,4), "Chest": (-12,6,5),
            "Head": (-18,10,8),
            "UpperArm_L": (-28,0,74), "UpperArm_R": (42,0,88),
            "Forearm_L": (-24,0,14), "Forearm_R": (-18,0,16),
            "UpperLeg_L": (-8,0,12), "UpperLeg_R": (10,0,-14),
            "LowerLeg_L": (18,0,0), "LowerLeg_R": (26,0,0)}, (0.03, -0.58, -0.34)),
    (1.35, {"Hips": (-88,4,12), "Spine": (-6,2,3), "Chest": (-8,4,4),
            "Head": (-12,18,10),
            "UpperArm_L": (-18,0,86), "UpperArm_R": (54,0,96),
            "Forearm_L": (-16,0,18), "Forearm_R": (-12,0,18),
            "UpperLeg_L": (-4,0,14), "UpperLeg_R": (8,0,-16),
            "LowerLeg_L": (12,0,0), "LowerLeg_R": (20,0,0)}, (0.05, -0.86, -0.48)),
    (1.80, {"Hips": (-88,4,12), "Spine": (-6,2,3), "Chest": (-8,4,4),
            "Head": (-12,18,10),
            "UpperArm_L": (-18,0,86), "UpperArm_R": (54,0,96),
            "Forearm_L": (-16,0,18), "Forearm_R": (-12,0,18),
            "UpperLeg_L": (-4,0,14), "UpperLeg_R": (8,0,-16),
            "LowerLeg_L": (12,0,0), "LowerLeg_R": (20,0,0)}, (0.05, -0.86, -0.48)),
])

@dataclass
class Clip:
    name: str
    duration: float
    loop: bool
    sampler: object = None       # function(phase) -> (pose, root)
    keys: list = None            # [(time, pose, root)]
    root_motion: str = "in_place"
    recommended_speed_mps: float = None
    notes: str = ""

    def sample(self, time):
        if self.sampler is not None:
            phase = (time / self.duration) % 1.0
            if time >= self.duration and self.loop:
                phase = 0.0
            return self.sampler(phase)
        keys = self.keys
        if time <= keys[0][0]:
            return keys[0][1], keys[0][2]
        if time >= keys[-1][0]:
            return keys[-1][1], keys[-1][2]
        for i in range(len(keys) - 1):
            t0, p0, r0 = keys[i]
            t1, p1, r1 = keys[i+1]
            if t0 <= time <= t1:
                u = smoothstep((time - t0) / (t1 - t0))
                merged = {}
                for bone in set(p0) | set(p1):
                    a = p0.get(bone, BASE_POSE.get(bone, (0, 0, 0)))
                    b = p1.get(bone, BASE_POSE.get(bone, (0, 0, 0)))
                    merged[bone] = tuple(a[k] + (b[k] - a[k]) * u for k in range(3))
                root = tuple(r0[k] + (r1[k] - r0[k]) * u for k in range(3))
                return merged, root
        return keys[-1][1], keys[-1][2]

CLIPS = [
    Clip("Idle", 4.0, True, sampler=lambda p: idle_pose(p), notes="Respiração e micro-movimentos."),
    Clip("IdleLookAround", 6.0, True, sampler=lambda p: idle_pose(p, look=True), notes="Idle olhando ao redor."),
    Clip("Walk", 1.0, True, sampler=lambda p: gait_pose(p, thigh=29, knee=40, arm=21, lean=4, bob=0.026, elbow=16),
         recommended_speed_mps=1.45, notes="Ciclo de caminhada no lugar."),
    Clip("Run", 0.72, True, sampler=lambda p: gait_pose(p, thigh=46, knee=76, arm=38, lean=10, bob=0.052, elbow=58),
         recommended_speed_mps=3.6, notes="Corrida no lugar."),
    Clip("Sprint", 0.58, True, sampler=lambda p: gait_pose(p, thigh=62, knee=108, arm=54, lean=17, bob=0.068, elbow=82),
         recommended_speed_mps=6.2, notes="Sprint no lugar."),
    Clip("WalkBackward", 1.05, True, sampler=lambda p: gait_pose(p, thigh=22, knee=34, arm=15, lean=-2, bob=0.022, elbow=20, backward=True),
         recommended_speed_mps=1.0, notes="Andar para trás."),
    Clip("StrafeLeft", 0.82, True, sampler=lambda p: strafe_pose(p, 1),
         recommended_speed_mps=1.25, notes="Deslocamento lateral para a esquerda do personagem."),
    Clip("StrafeRight", 0.82, True, sampler=lambda p: strafe_pose(p, -1),
         recommended_speed_mps=1.25, notes="Deslocamento lateral para a direita do personagem."),
    Clip("TurnLeft", 0.72, True, sampler=lambda p: turn_pose(p, 1), notes="Passos de giro no lugar."),
    Clip("TurnRight", 0.72, True, sampler=lambda p: turn_pose(p, -1), notes="Passos de giro no lugar."),
    Clip("CrouchIdle", 3.2, True, sampler=lambda p: (pose(
        Hips=(18, 2*math.sin(2*math.pi*p), 0), Spine=(14,0,0), Chest=(12,0,0),
        Head=(-20, 8*math.sin(2*math.pi*p*0.5), 0),
        UpperArm_L=(16,0,-22), Forearm_L=(-34,0,-5),
        UpperArm_R=(16,0,22), Forearm_R=(-34,0,5),
        UpperLeg_L=(-74,0,6), UpperLeg_R=(-68,0,-6),
        LowerLeg_L=(98,0,0), LowerLeg_R=(92,0,0),
        Foot_L=(-26,0,0), Foot_R=(-26,0,0)), (0, -0.345 + 0.006*math.sin(2*math.pi*p), 0)),
        notes="Agachado parado."),
    Clip("CrouchWalk", 1.15, True, sampler=lambda p: gait_pose(p, thigh=24, knee=34, arm=13, lean=8, bob=0.018, elbow=30, crouch=1.0),
         recommended_speed_mps=0.85, notes="Andar agachado."),
    Clip("Jump", 1.0, False, keys=JUMP_KEYS, root_motion="forward_0.46m",
         notes="Antecipação, salto, tuck e preparação de pouso."),
    Clip("Fall", 0.9, True, sampler=fall_pose, notes="Queda livre em loop."),
    Clip("Land", 0.72, False, keys=LAND_KEYS, root_motion="forward_0.10m",
         notes="Pouso com absorção."),
    Clip("Vault", 1.05, False, keys=VAULT_KEYS, root_motion="forward_1.38m_up_0.48m",
         notes="Parkour: apoiar a mão e passar por cima de muro/carro baixo."),
    Clip("Mantle", 1.20, False, keys=MANTLE_KEYS, root_motion="forward_0.68m_up_1.00m",
         notes="Escalar borda e subir em telhado/muro."),
    Clip("LadderClimb", 1.1, True, sampler=ladder_pose,
         notes="Escada/grade em loop; mover o root pelo código."),
    Clip("Swim", 1.25, True, sampler=swim_pose, recommended_speed_mps=1.5,
         notes="Nado crawl em loop."),
    Clip("Pickup", 1.35, False, keys=PICKUP_KEYS, notes="Agachar e pegar item do chão."),
    Clip("Greet", 1.6, True, sampler=greet_pose, notes="Acenar/cumprimentar."),
    Clip("Punch", 0.58, False, keys=PUNCH_KEYS, root_motion="forward_0.06m",
         notes="Soco direto com rotação de quadril."),
    Clip("Kick", 0.92, False, keys=KICK_KEYS, root_motion="forward_0.08m",
         notes="Chute frontal."),
    Clip("Sit", 1.10, False, keys=SIT_KEYS, notes="Sentar e permanecer sentado no último frame."),
    Clip("Drive", 2.10, True, keys=DRIVE_KEYS, notes="Dirigir: mãos no volante e olhar para os lados."),
    Clip("UsePhone", 2.40, False, keys=PHONE_KEYS, notes="Olhar o celular."),
    Clip("HitReact", 0.72, False, keys=HIT_KEYS, root_motion="backward_0.03m",
         notes="Reação a impacto."),
    Clip("Death", 1.80, False, keys=DEATH_KEYS, root_motion="backward_0.48m_down",
         notes="Queda para trás; último frame é o corpo no chão."),
]

# ---------------------------------------------------------------------------
# glTF / GLB writer
# ---------------------------------------------------------------------------

class GLBBuilder:
    def __init__(self):
        self.buffer = bytearray()
        self.buffer_views = []
        self.accessors = []

    def _align(self):
        while len(self.buffer) % 4:
            self.buffer.append(0)

    def add_view(self, data, target=None):
        self._align()
        offset = len(self.buffer)
        self.buffer.extend(data)
        view = {"buffer": 0, "byteOffset": offset, "byteLength": len(data)}
        if target is not None:
            view["target"] = target
        self.buffer_views.append(view)
        return len(self.buffer_views) - 1

    def add_accessor(self, array, target=None, normalized=False):
        arr = np.asarray(array)
        if arr.dtype == np.float64:
            arr = arr.astype(np.float32)
        component = {
            np.dtype(np.float32): 5126,
            np.dtype(np.uint32): 5125,
            np.dtype(np.uint16): 5123,
            np.dtype(np.uint8): 5121,
        }[arr.dtype]
        if arr.ndim == 1:
            type_name, count = "SCALAR", arr.shape[0]
        elif arr.shape[1] == 2:
            type_name, count = "VEC2", arr.shape[0]
        elif arr.shape[1] == 3:
            type_name, count = "VEC3", arr.shape[0]
        elif arr.shape[1] == 4 and arr.ndim == 2:
            type_name, count = "VEC4", arr.shape[0]
        elif arr.shape[1:] == (4, 4):
            type_name, count = "MAT4", arr.shape[0]
            arr = np.transpose(arr, (0, 2, 1))  # column-major in glTF
        else:
            raise ValueError(f"Unsupported accessor shape {arr.shape}")
        view = self.add_view(np.ascontiguousarray(arr).tobytes(), target)
        accessor = {
            "bufferView": view,
            "componentType": component,
            "count": int(count),
            "type": type_name,
        }
        if normalized:
            accessor["normalized"] = True
        if arr.dtype == np.float32 and type_name in ("SCALAR", "VEC2", "VEC3"):
            flat = arr.reshape(count, -1)
            accessor["min"] = [float(x) for x in flat.min(axis=0)]
            accessor["max"] = [float(x) for x in flat.max(axis=0)]
        self.accessors.append(accessor)
        return len(self.accessors) - 1

def bone_nodes():
    children = {name: [] for name, _, _ in BONES}
    for name, parent, _ in BONES:
        if parent:
            children[parent].append(BONE_INDEX[name])
    nodes = []
    for name, parent, pos in BONES:
        local = np.array(pos) - (np.array(BONES[BONE_INDEX[parent]][2]) if parent else 0)
        node = {"name": name, "translation": [float(x) for x in local]}
        if children[name]:
            node["children"] = children[name]
        nodes.append(node)
    return nodes

def animation_gltf(builder, clip, fps=30):
    frame_count = max(2, int(round(clip.duration * fps)) + 1)
    times = np.linspace(0, clip.duration, frame_count, dtype=np.float32)
    samples = [clip.sample(float(t)) for t in times]
    time_accessor = builder.add_accessor(times)
    channels, samplers = [], []
    animated_bones = [name for name, _, _ in BONES if name in BASE_POSE]
    for bone in animated_bones:
        quats = []
        for pose_dict, _root in samples:
            euler = pose_dict.get(bone, BASE_POSE.get(bone, (0, 0, 0)))
            quats.append(quat_euler_xyz(*euler))
        out = builder.add_accessor(np.array(quats, dtype=np.float32))
        samplers.append({"input": time_accessor, "output": out,
                         "interpolation": "LINEAR"})
        channels.append({"sampler": len(samplers) - 1,
                         "target": {"node": BONE_INDEX[bone], "path": "rotation"}})
    hips_bind = BONE_POS["Hips"]
    translations = np.array([hips_bind + np.array(root) for _p, root in samples],
                            dtype=np.float32)
    out = builder.add_accessor(translations)
    samplers.append({"input": time_accessor, "output": out,
                     "interpolation": "LINEAR"})
    channels.append({"sampler": len(samplers) - 1,
                     "target": {"node": BONE_INDEX["Hips"], "path": "translation"}})
    return {"name": clip.name, "channels": channels, "samplers": samplers,
            "extras": {"loop": clip.loop, "duration": clip.duration,
                       "rootMotion": clip.root_motion,
                       "recommendedSpeedMps": clip.recommended_speed_mps,
                       "notes": clip.notes}}

def write_glb(path, clips=(), include_mesh=True):
    builder = GLBBuilder()
    gltf = {
        "asset": {"version": "2.0", "generator": "Gravatai character asset builder",
                  "copyright": "Original procedural character for the Gravatai open-world project"},
        "scene": 0,
        "scenes": [{"name": "GravataiCharacter", "nodes": [0]}],
        "nodes": bone_nodes(),
    }
    if include_mesh:
        # Images / textures / materials.
        texture_keys = []
        for _name, (_color, _rough, _metal, tex, ntex) in MATERIALS.items():
            for key in (tex, ntex):
                if key and key not in texture_keys:
                    texture_keys.append(key)
        images, textures = [], []
        for key in texture_keys:
            buf = io.BytesIO()
            if key.endswith("_normal"):
                TEXTURE_IMAGES[key].convert("RGB").save(buf, format="PNG", optimize=True)
                mime = "image/png"
            else:
                TEXTURE_IMAGES[key].convert("RGB").save(buf, format="JPEG", quality=90)
                mime = "image/jpeg"
            view = builder.add_view(buf.getvalue())
            images.append({"name": key, "mimeType": mime, "bufferView": view})
            textures.append({"name": key, "source": len(images) - 1, "sampler": 0})
        gltf["images"] = images
        gltf["textures"] = textures
        gltf["samplers"] = [{"magFilter": 9729, "minFilter": 9987,
                             "wrapS": 10497, "wrapT": 10497}]
        material_index = {}
        materials = []
        for name, (color, rough, metal, tex, ntex) in MATERIALS.items():
            pbr = {"baseColorFactor": list(color), "roughnessFactor": rough,
                   "metallicFactor": metal}
            if tex:
                pbr["baseColorTexture"] = {"index": texture_keys.index(tex)}
            material = {"name": name, "pbrMetallicRoughness": pbr,
                              "doubleSided": name in ("Hair", "Shirt")}
            if ntex:
                material["normalTexture"] = {"index": texture_keys.index(ntex), "scale": 0.85}
            materials.append(material)
            material_index[name] = len(materials) - 1
        gltf["materials"] = materials
        primitives = []
        for material, prim in MESH.primitives.items():
            pos = np.array(prim.positions, dtype=np.float32)
            nor = prim.normals()
            uv = np.array(prim.uvs, dtype=np.float32)
            joints = np.array(prim.joints, dtype=np.uint16)
            skin_w = np.array(prim.skin_weights, dtype=np.float32)
            idx = np.array(prim.indices, dtype=np.uint32)
            primitives.append({
                "attributes": {
                    "POSITION": builder.add_accessor(pos, target=34962),
                    "NORMAL": builder.add_accessor(nor, target=34962),
                    "TEXCOORD_0": builder.add_accessor(uv, target=34962),
                    "JOINTS_0": builder.add_accessor(joints, target=34962),
                    "WEIGHTS_0": builder.add_accessor(skin_w, target=34962),
                },
                "indices": builder.add_accessor(idx, target=34963),
                "material": material_index[material],
            })
        gltf["meshes"] = [{"name": "GravataiBoy_Body", "primitives": primitives}]
        ibm = []
        for _name, _parent, pos in BONES:
            m = np.eye(4)
            m[:3, 3] = -np.array(pos)
            ibm.append(m)
        gltf["skins"] = [{
            "name": "GravataiBoy_Skeleton",
            "inverseBindMatrices": builder.add_accessor(np.array(ibm, dtype=np.float32)),
            "skeleton": 0,
            "joints": list(range(len(BONES))),
        }]
        gltf["nodes"].append({"name": "GravataiBoy", "mesh": 0, "skin": 0})
        gltf["scenes"][0]["nodes"] = [0, len(gltf["nodes"]) - 1]
    if clips:
        gltf["animations"] = [animation_gltf(builder, clip) for clip in clips]
    gltf["buffers"] = [{"byteLength": len(builder.buffer)}]
    gltf["bufferViews"] = builder.buffer_views
    gltf["accessors"] = builder.accessors
    json_bytes = json.dumps(gltf, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    json_bytes += b" " * ((4 - len(json_bytes) % 4) % 4)
    bin_bytes = bytes(builder.buffer)
    bin_bytes += b"\0" * ((4 - len(bin_bytes) % 4) % 4)
    total = 12 + 8 + len(json_bytes) + 8 + len(bin_bytes)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total))
        f.write(struct.pack("<II", len(json_bytes), 0x4E4F534A))
        f.write(json_bytes)
        f.write(struct.pack("<II", len(bin_bytes), 0x004E4942))
        f.write(bin_bytes)
    return path

def read_glb_json(path):
    data = Path(path).read_bytes()
    magic, version, length = struct.unpack_from("<III", data, 0)
    assert magic == 0x46546C67 and version == 2 and length == len(data), path
    json_len, json_type = struct.unpack_from("<II", data, 12)
    assert json_type == 0x4E4F534A
    return json.loads(data[20:20+json_len].decode("utf-8")), len(data)

# ---------------------------------------------------------------------------
# Preview renderer (orthographic, texture-sampled, CPU skinned)
# ---------------------------------------------------------------------------

def bone_matrices(pose_dict, root_offset=(0, 0, 0)):
    global_mats = {}
    for name, parent, pos in BONES:
        local_pos = np.array(pos, dtype=np.float64)
        if parent:
            local_pos = local_pos - BONE_POS[parent]
        if name == "Hips":
            local_pos = local_pos + np.array(root_offset)
        euler = pose_dict.get(name, (0, 0, 0))
        local = np.eye(4)
        local[:3, :3] = quat_matrix(quat_euler_xyz(*euler))
        local[:3, 3] = local_pos
        global_mats[name] = local if parent is None else global_mats[parent] @ local
    skin_mats = []
    for name, _parent, pos in BONES:
        inv_bind = np.eye(4)
        inv_bind[:3, 3] = -np.array(pos)
        skin_mats.append(global_mats[name] @ inv_bind)
    return np.array(skin_mats)

_PRIM_CACHE = None
def primitive_arrays():
    global _PRIM_CACHE
    if _PRIM_CACHE is None:
        _PRIM_CACHE = []
        for material, prim in MESH.primitives.items():
            pos = np.array(prim.positions, dtype=np.float64)
            nor = prim.normals().astype(np.float64)
            uv = np.array(prim.uvs, dtype=np.float64)
            joints = np.array(prim.joints, dtype=np.int64)
            skin_w = np.array(prim.skin_weights, dtype=np.float64)
            idx = np.array(prim.indices, dtype=np.int64).reshape(-1, 3)
            base_color, _r, _m, tex_key, _ntex = MATERIALS[material]
            if tex_key and tex_key in TEXTURE_IMAGES:
                tex = np.asarray(TEXTURE_IMAGES[tex_key])[:, :, :3].astype(np.float64)
                centroid = uv[idx].mean(axis=1)
                tx = ((centroid[:, 0] % 1.0) * (tex.shape[1] - 1)).astype(int)
                ty = ((centroid[:, 1] % 1.0) * (tex.shape[0] - 1)).astype(int)
                tri_colors = tex[ty, tx] * np.array(base_color[:3])
            else:
                tri_colors = np.tile(np.array(base_color[:3]) * 255, (len(idx), 1))
            if tex_key and tex_key in TEXTURE_IMAGES:
                tex = np.asarray(TEXTURE_IMAGES[tex_key])[:, :, :3].astype(np.float64)
                tx = ((uv[:, 0] % 1.0) * (tex.shape[1] - 1)).astype(int)
                ty = ((uv[:, 1] % 1.0) * (tex.shape[0] - 1)).astype(int)
                vert_colors = tex[ty, tx] * np.array(base_color[:3])
            else:
                vert_colors = np.tile(np.array(base_color[:3]) * 255, (len(pos), 1))
            _PRIM_CACHE.append((material, pos, nor, uv, joints, skin_w, idx,
                                tri_colors, vert_colors))
    return _PRIM_CACHE

def render_pose(pose_dict, root_offset=(0, 0, 0), size=(520, 680),
                yaw_degrees=0, pitch_degrees=4, label=None, fit=True,
                smooth=0, background="studio", view_center_y=0.92,
                view_height=2.05, ground=True):
    width, height = size
    img = Image.new("RGB", size, (232, 226, 214))
    draw = ImageDraw.Draw(img, "RGBA")
    if background == "golden":
        top, bottom = (122, 158, 196), (238, 196, 138)
    else:
        top, bottom = (238, 231, 218), (196, 188, 172)
    for y in range(height):
        t = y / height
        col = tuple(int(a + (b - a) * t) for a, b in zip(top, bottom))
        draw.line((0, y, width, y), fill=col)
    if background == "golden":
        draw.rectangle((0, height*0.88, width, height), fill=(96, 82, 70, 235))
    mats = bone_matrices(pose_dict, root_offset)
    yaw = math.radians(yaw_degrees)
    pitch = math.radians(pitch_degrees)
    rot_y = np.array([[math.cos(yaw), 0, math.sin(yaw)], [0, 1, 0],
                      [-math.sin(yaw), 0, math.cos(yaw)]])
    rot_x = np.array([[1, 0, 0], [0, math.cos(pitch), -math.sin(pitch)],
                      [0, math.sin(pitch), math.cos(pitch)]])
    camera = rot_x @ rot_y
    light = norm(v3(-0.45, 0.75, 0.85))
    tri_pts, tri_depth, tri_colors = [], [], []
    all_points = []
    for (material, pos, nor, uv, joints, skin_w, idx,
         base_tri_colors, vert_colors) in primitive_arrays():
        vert_mats = np.einsum("vi,vijk->vjk", skin_w, mats[joints])
        pos_h = np.concatenate([pos, np.ones((len(pos), 1))], axis=1)
        world = np.einsum("vij,vj->vi", vert_mats, pos_h)[:, :3]
        world_n = np.einsum("vij,vj->vi", vert_mats[:, :3, :3], nor)
        lens = np.linalg.norm(world_n, axis=1)
        lens[lens < 1e-9] = 1
        world_n = world_n / lens[:, None]
        cam = world @ camera.T
        cam_n = world_n @ camera.T
        all_points.append(cam)
        pts = cam[idx]
        normals_tri = cam_n[idx]
        colors_tri = vert_colors[idx]
        avg_normal = normals_tri.mean(axis=1)
        visible = avg_normal[:, 2] > -0.08
        pts, normals_tri, colors_tri = pts[visible], normals_tri[visible], colors_tri[visible]
        for _level in range(int(smooth)):
                # Split each triangle into four with interpolated normals/colours:
                # approximates the smooth shading a real engine produces.
                def mid(arr):
                    return (arr[:, 0] + arr[:, 1]) / 2, (arr[:, 1] + arr[:, 2]) / 2, (arr[:, 2] + arr[:, 0]) / 2
                def subdivide(arr):
                    ab, bc, ca = mid(arr)
                    return np.concatenate([
                        np.stack([arr[:, 0], ab, ca], axis=1),
                        np.stack([ab, arr[:, 1], bc], axis=1),
                        np.stack([ca, bc, arr[:, 2]], axis=1),
                        np.stack([ab, bc, ca], axis=1),
                    ], axis=0)
                pts = subdivide(pts)
                normals_tri = subdivide(normals_tri)
                colors_tri = subdivide(colors_tri)
        normals = normals_tri.mean(axis=1)
        nl = np.linalg.norm(normals, axis=1)
        nl[nl < 1e-9] = 1
        normals = normals / nl[:, None]
        shade = 0.40 + 0.60 * np.clip(normals @ light, 0, 1)
        # Soft rim light from behind-left for separation.
        rim = np.clip(1.0 - np.abs(normals[:, 2]), 0, 1) ** 2 * 0.10
        tri_pts.append(pts[:, :, :2])
        tri_depth.append(pts[:, :, 2].mean(axis=1))
        tri_colors.append(np.clip(
            colors_tri.mean(axis=1) * shade[:, None] + rim[:, None] * 255, 0, 255))
    tri_pts = np.concatenate(tri_pts)
    tri_depth = np.concatenate(tri_depth)
    tri_colors = np.concatenate(tri_colors)
    points = np.concatenate(all_points, axis=0)
    if fit:
        min_x, min_y = points[:, 0].min(), points[:, 1].min()
        max_x, max_y = points[:, 0].max(), points[:, 1].max()
        scale = min((width - 56) / max(0.2, max_x - min_x),
                    (height - 92) / max(0.2, max_y - min_y))
        cx, cy = (min_x + max_x) / 2, (min_y + max_y) / 2
    else:
        scale, cx, cy = height / view_height, 0.0, view_center_y
    def project(p):
        return (width/2 + (p[0] - cx) * scale, height/2 - (p[1] - cy) * scale)
    # Ground shadow.
    if ground:
        ground_y = project((0, 0.0))[1] if not fit else height - 38
        draw.ellipse((width*0.22, ground_y - 13, width*0.78, ground_y + 15),
                     fill=(70, 62, 52, 58))
        if background != "golden":
            draw.line((24, ground_y, width-24, ground_y),
                      fill=(120, 110, 96, 110), width=2)
    order = np.argsort(tri_depth)
    screen = np.empty_like(tri_pts)
    screen[:, :, 0] = width/2 + (tri_pts[:, :, 0] - cx) * scale
    screen[:, :, 1] = height/2 - (tri_pts[:, :, 1] - cy) * scale
    for i in order:
        pts = screen[i]
        draw.polygon([(pts[0,0], pts[0,1]), (pts[1,0], pts[1,1]), (pts[2,0], pts[2,1])],
                     fill=tuple(int(x) for x in tri_colors[i]))
    if label:
        _tb = draw.textbbox((0, 0), label, font=font(19))
        draw.rounded_rectangle((14, 14, 34 + (_tb[2]-_tb[0]), 48), radius=8,
                               fill=(28, 26, 25, 205))
        draw.text((24, 22), label, font=font(19), fill=(245, 240, 230))
    return img

def make_previews():
    neutral = {}  # bind A-pose, no animation rotations
    front = render_pose(neutral, size=(560, 760), yaw_degrees=0, label="A-POSE / FRENTE", fit=False, smooth=2)
    side = render_pose(neutral, size=(560, 760), yaw_degrees=90, label="A-POSE / LADO", fit=False, smooth=2)
    back = render_pose(neutral, size=(560, 760), yaw_degrees=180, label="A-POSE / COSTAS", fit=False, smooth=2)
    sheet = Image.new("RGB", (1680, 760), (232, 226, 214))
    sheet.paste(front, (0, 0)); sheet.paste(side, (560, 0)); sheet.paste(back, (1120, 0))
    sheet.save(PREVIEWS / "personagem_pose_neutra.png", optimize=True)
    front.save(PREVIEWS / "personagem_frente.png", optimize=True)

    clip_by_name = {c.name: c for c in CLIPS}
    selected = [
        ("Idle", 0.8), ("Walk", 0.25), ("Run", 0.25), ("Sprint", 0.25),
        ("CrouchWalk", 0.25), ("Jump", 0.58), ("Vault", 0.55), ("Mantle", 0.66),
        ("LadderClimb", 0.25), ("Swim", 0.25), ("Punch", 0.16), ("Kick", 0.38),
    ]
    panel_w, panel_h = 430, 540
    contact = Image.new("RGB", (panel_w*4, panel_h*3), (232, 226, 214))
    for i, (name, t) in enumerate(selected):
        clip = clip_by_name[name]
        p, root = clip.sample(t)
        yaw = -24 if name not in ("Swim",) else -55
        panel = render_pose(p, root, size=(panel_w, panel_h), yaw_degrees=yaw,
                            label=name.upper(), fit=True, smooth=1)
        contact.paste(panel, ((i % 4) * panel_w, (i // 4) * panel_h))
    contact.save(PREVIEWS / "animacoes_contact_sheet.png", optimize=True)

    # Hero shot (golden hour, like the reference) and face close-up.
    idle_clip = clip_by_name["Idle"]
    hero_pose, hero_root = idle_clip.sample(0.8)
    hero = render_pose(hero_pose, hero_root, size=(720, 960), yaw_degrees=-26,
                       pitch_degrees=2, fit=True, smooth=2, background="golden")
    hero.save(PREVIEWS / "personagem_hero.png", optimize=True)
    face = render_pose(hero_pose, hero_root, size=(640, 640), yaw_degrees=-16,
                       pitch_degrees=2, fit=False, smooth=2,
                       view_center_y=1.64, view_height=0.66, ground=False)
    face.save(PREVIEWS / "personagem_rosto.png", optimize=True)

    frames = []
    idle = clip_by_name["Idle"]
    for i in range(18):
        p, root = idle.sample(i / 18 * idle.duration)
        frames.append(render_pose(p, root, size=(420, 560),
                                  yaw_degrees=i * 20, label="TURNTABLE", fit=False))
    frames[0].save(PREVIEWS / "personagem_turntable.gif", save_all=True,
                   append_images=frames[1:], duration=110, loop=0, optimize=True)

# ---------------------------------------------------------------------------
# Manifest, documentation, validation and packaging
# ---------------------------------------------------------------------------

def write_docs(stats):
    manifest = {
        "name": "GravataiBoy_OpenWorld_CharacterPack",
        "version": "4.0.0",
        "units": "metres",
        "up_axis": "Y",
        "forward_axis": "+Z",
        "bind_pose": "relaxed A-pose",
        "height_m": 1.84,
        "mesh": stats,
        "skeleton": {
            "bones": [name for name, _p, _pos in BONES],
            "root": "Hips",
            "bone_count": len(BONES),
        },
        "files": {
            "master": "models/GravataiBoy_Master_AllAnimations.glb",
            "neutral_pose": "models/GravataiBoy_NeutralPose.glb",
            "animation_only_directory": "animations/",
            "textures_directory": "textures/",
            "previews_directory": "previews/",
        },
        "animations": [
            {
                "name": c.name,
                "file": f"animations/{c.name}.glb",
                "duration_seconds": c.duration,
                "loop": c.loop,
                "fps": 30,
                "root_motion": c.root_motion,
                "recommended_speed_mps": c.recommended_speed_mps,
                "notes": c.notes,
            } for c in CLIPS
        ],
        "materials": list(MATERIALS.keys()),
        "notes": [
            "Locomotion clips are in-place; move the character root in code.",
            "Vault, Mantle, Jump and Land include authored root translation.",
            "The shirt print is original artwork inspired by the reference, not a band logo.",
            "Regenerate everything with source/build_character_assets.py (requires numpy and Pillow).",
        ],
    }
    (ROOT / "manifest.json").write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")
    with open(ROOT / "animations.csv", "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["name", "file", "duration_seconds", "loop", "fps",
                         "root_motion", "recommended_speed_mps", "notes"])
        for c in CLIPS:
            writer.writerow([c.name, f"animations/{c.name}.glb", c.duration,
                             str(c.loop).lower(), 30, c.root_motion,
                             c.recommended_speed_mps or "", c.notes])

    rows = "\n".join(
        f"| `{c.name}` | {c.duration:.2f}s | {'sim' if c.loop else 'não'} | "
        f"{c.root_motion} | {c.recommended_speed_mps or '—'} | {c.notes} |"
        for c in CLIPS)
    readme = f"""# Charlie — personagem de mundo aberto de Gravataí (v4)

Pacote de personagem 3D rigado em **pose neutra (A-pose)** com biblioteca de
animações, criado a partir da imagem de referência enviada: jovem magro de
cabelo preto longo e ondulado, cavanhaque, brinco, colar com pingente,
camiseta preta desgastada de metal, braços fechados de tatuagem com caveira,
munhequeiras com tachas, calça cargo preta e corrente de carteira.

> A estampa da camiseta é arte original inspirada na referência
> (lettering “GRAVATAI” + sigilo), não o logotipo de uma banda.

## Arquivos principais

- `models/GravataiBoy_Master_AllAnimations.glb` — personagem + **{len(CLIPS)} animações** em um arquivo só.
- `models/GravataiBoy_NeutralPose.glb` — só o personagem em A-pose, sem animações.
- `animations/*.glb` — cada animação separada, só com o esqueleto (mesmos nomes de ossos), para retargeting/importação individual.
- `textures/` — texturas JPG (tatuagem, camiseta, calça, cabelo, pele).
- `previews/` — pose neutra frente/lado/costas, hero em luz dourada, close do rosto, contact sheet das animações e turntable em GIF.
- `manifest.json` e `animations.csv` — lista de clipes, durações, loops e velocidades recomendadas.
- `source/build_character_assets.py` — código-fonte procedural que gera todo o pacote.

## Novidades da v4 (refino)

- Cabelo com mechas mais grossas, achatadas e em menor quantidade,
  menos efeito "dread de palito" e rosto mais aberto.
- Mangas e ombros mais enxutos, sem o efeito sino.
- Estampa da camiseta redesenhada com nitidez (lettering vermelho
  desgastado + sigilo), em vez do recorte fotográfico borrado.
- Tatuagem mais escura e tom de pele menos pálido nas mãos.

## Novidades da v3 (visual)

- Texturas derivadas da referência A-pose do Charlie: rosto, estampa da
  camiseta, tatuagem dos braços e cabelo vêm da imagem de referência,
  projetados nas UVs do modelo.
- Rosto sem geometria caricata de olhos/lábios: quem carrega a expressão
  é a textura, com o nariz e o cavanhaque mantendo volume.
- Cabeça um pouco menor e proporções mais adultas.

## Novidades da v2 (visual)

- Rosto remodelado: sobrancelha, íris marrom, pálpebras, nariz e lábios menores, cavanhaque só no queixo (sem barba cheia).
- Cabelo com muito mais mechas finas e onduladas, repartido no meio, caindo ao lado do rosto e passando dos ombros.
- Torso com cintura/peito anatômicos, dobras de tecido na camiseta e barra irregular; manga mais curta.
- Braços com taper muscular, tatuagem com sombreado em cinza, rosas, stippling e caveira maior.
- **Normal maps** em camiseta, calça, tatuagem, cabelo e pele para detalhe de superfície no motor do jogo.
- Previews com sombreamento suave, próximo do que o motor renderiza.

## Especificações

- Formato: **glTF 2.0 binário (.glb)**, texturas embutidas, materiais PBR.
- Escala: metros; altura aproximada de **1,84 m**; eixo Y para cima; personagem olha para **+Z**.
- Malha: {stats['vertices']:,} vértices, {stats['triangles']:,} triângulos, {stats['primitives']} primitivas/materiais.
- Esqueleto: {len(BONES)} ossos (`Hips`, `Spine`, `Chest`, `Neck`, `Head`, braços com dedos, pernas com `Toe`), skinning com até 4 influências por vértice.
- Animações amostradas a **30 fps**, rotação por quaternion + translação do `Hips`.

## Animações

| Clipe | Duração | Loop | Root motion | Velocidade sugerida (m/s) | Uso |
|---|---:|---|---|---:|---|
{rows}

## Como usar

### Three.js (jogo web atual)
```js
import {{ GLTFLoader }} from 'three/addons/loaders/GLTFLoader.js';
const gltf = await new GLTFLoader().loadAsync('GravataiBoy_Master_AllAnimations.glb');
scene.add(gltf.scene);
const mixer = new THREE.AnimationMixer(gltf.scene);
const actions = {{}};
for (const clip of gltf.animations) actions[clip.name] = mixer.clipAction(clip);
actions.Walk.play();
// no loop do jogo: mixer.update(delta);
```
Locomoção é **no lugar**: mova o objeto pai do personagem pela física do jogo
e troque `Idle/Walk/Run/Sprint` conforme a velocidade (veja
`recommended_speed_mps` no manifest). `Vault`, `Mantle`, `Jump` e `Land`
trazem translação de root autoral — desative o deslocamento por código
durante esses clipes ou some os dois com cuidado.

### Unity
Arraste o `.glb` para o projeto (com um importador glTF como o glTFast) ou
converta para FBX no Blender. Configure o rig como **Humanoid** mapeando os
nomes de ossos do manifest; os clipes separados em `animations/` servem para
montar o Animator Controller.

### Unreal
Importe o `.glb` (Interchange) como Skeletal Mesh; os clipes viram
Animation Sequences com os mesmos nomes. Crie um Blend Space 1D com
`Idle → Walk → Run → Sprint` usando as velocidades sugeridas.

### Blender
`Arquivo > Importar > glTF 2.0`. A A-pose é o bind pose; as ações aparecem
no Action Editor/NLA com os nomes dos clipes.

## Rota gratuita para um modelo mais realista (imagem → 3D)

O pacote inclui `previews/referencia_apose_para_ia3d.png`: o personagem de
corpo inteiro em A-pose, fundo limpo, pronto para enviar a uma IA de
imagem-para-3D. Também inclui `previews/referencia_video_3d.png`, com frames
do turntable em vídeo usado como referência de frente/perfil/costas.

Opções sem assinatura cara (verifique os limites atuais antes de usar):

- **TRELLIS.2 no Hugging Face** — demo gratuita com cota diária de GPU;
  exporta GLB texturizado.
- **Hunyuan3D 2.1 no Hugging Face** — demo gratuita com cota diária;
  exporta GLB/OBJ.
- **Tripo (conta gratuita)** — créditos mensais e exportações limitadas;
  confira a licença do plano gratuito.
- **Meshy (conta gratuita)** — downloads gratuitos limitados e sem textura
  no plano free atual.

Depois de baixar o GLB/OBJ gerado, envie o arquivo para o Muse: ele pode
limpar a malha, ajustar escala/origem, ligar o modelo neste mesmo esqueleto
de 32 ossos e reaproveitar as 28 animações deste pacote.

## Regenerar / ajustar

```bash
pip install numpy pillow
python3 source/build_character_assets.py
```
Proporções, cores, texturas e poses ficam no topo do script, em seções
comentadas. Editar e rodar de novo recria modelos, animações, previews e docs.
"""
    (ROOT / "README.md").write_text(readme, encoding="utf-8")
    (DOCS / "LEIA-ME.md").write_text(readme, encoding="utf-8")

def validate_package():
    checks = []
    master = MODELS / "GravataiBoy_Master_AllAnimations.glb"
    neutral = MODELS / "GravataiBoy_NeutralPose.glb"
    for path, expected_anims in [(master, len(CLIPS)), (neutral, 0)]:
        gltf, size = read_glb_json(path)
        anims = gltf.get("animations", [])
        checks.append({
            "file": str(path.relative_to(ROOT)), "bytes": size,
            "animations": len(anims),
            "animation_names": [a["name"] for a in anims],
            "nodes": len(gltf["nodes"]), "meshes": len(gltf.get("meshes", [])),
            "skins": len(gltf.get("skins", [])),
            "ok": len(anims) == expected_anims and len(gltf.get("skins", [])) == 1,
        })
    for clip in CLIPS:
        path = ANIMS / f"{clip.name}.glb"
        gltf, size = read_glb_json(path)
        anims = gltf.get("animations", [])
        checks.append({
            "file": str(path.relative_to(ROOT)), "bytes": size,
            "animations": len(anims),
            "animation_names": [a["name"] for a in anims],
            "nodes": len(gltf["nodes"]),
            "ok": len(anims) == 1 and anims[0]["name"] == clip.name,
        })
    # Skin-weight sanity.
    max_weight_error = 0.0
    min_y, max_y = 1e9, -1e9
    for prim in MESH.primitives.values():
        for w in prim.skin_weights:
            max_weight_error = max(max_weight_error, abs(sum(w) - 1.0))
        for p in prim.positions:
            min_y, max_y = min(min_y, p[1]), max(max_y, p[1])
    report = {
        "all_ok": all(c["ok"] for c in checks) and max_weight_error < 1e-5,
        "mesh": MESH.stats(),
        "height_m": round(max_y - min_y, 3),
        "min_y": round(min_y, 3), "max_y": round(max_y, 3),
        "max_skin_weight_sum_error": max_weight_error,
        "files": checks,
    }
    (ROOT / "validation.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    if not report["all_ok"]:
        raise RuntimeError(f"Validation failed: {report}")
    return report

def package_zip():
    zip_path = ROOT.parent / "personagem-gravatai-assets.zip"
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for path in sorted(ROOT.rglob("*")):
            if path.is_file() and path != zip_path:
                z.write(path, Path("personagem-gravatai-assets") / path.relative_to(ROOT))
    return zip_path

def main():
    build_textures()
    build_character()
    stats = MESH.stats()
    print("Mesh:", stats)
    write_glb(MODELS / "GravataiBoy_NeutralPose.glb", clips=(), include_mesh=True)
    write_glb(MODELS / "GravataiBoy_Master_AllAnimations.glb", clips=CLIPS, include_mesh=True)
    for clip in CLIPS:
        write_glb(ANIMS / f"{clip.name}.glb", clips=[clip], include_mesh=False)
    print(f"Wrote {len(CLIPS)} animation GLBs")
    make_previews()
    print("Previews done")
    write_docs(stats)
    report = validate_package()
    print("Validation:", report["all_ok"], "height", report["height_m"])
    zip_path = package_zip()
    print("ZIP:", zip_path, zip_path.stat().st_size)

if __name__ == "__main__":
    main()
