# Seviye üretici kütüphane: Python'da yazılan yerleşimi Godot sahnesine (.tscn) çevirir.
# Her alanın betiği (tools/level/ch1_*.py) bunu kullanır.
# DİKKAT: Sahneyi Godot editöründe elle düzenlediysen betiği tekrar çalıştırma; değişikliğin silinir.
import math, random, os, json, struct

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))

THEMES = {
    "grass": ((0.55,0.82,0.25),(0.47,0.74,0.22),(0.95,0.70,0.45),(0.87,0.58,0.36)),
    "grass2": ((0.62,0.85,0.30),(0.52,0.77,0.25),(0.98,0.80,0.50),(0.90,0.68,0.40)),
    "sand": ((0.97,0.86,0.58),(0.93,0.80,0.52),(0.95,0.70,0.45),(0.87,0.58,0.36)),
    "canyon": ((0.95,0.62,0.38),(0.90,0.55,0.33),(0.86,0.45,0.28),(0.76,0.38,0.24)),
    "stone": ((0.78,0.80,0.84),(0.72,0.74,0.79),(0.62,0.64,0.70),(0.55,0.57,0.63)),
    "quarry": ((0.80,0.74,0.64),(0.74,0.68,0.58),(0.66,0.58,0.48),(0.58,0.50,0.42)),
    "wood": ((0.80,0.55,0.32),(0.74,0.50,0.29),(0.66,0.43,0.25),(0.58,0.37,0.21)),
    "floor": ((0.78,0.62,0.45),(0.74,0.58,0.42),(0.55,0.45,0.38),(0.50,0.40,0.34)),
    "factory": ((0.55,0.58,0.64),(0.50,0.53,0.60),(0.42,0.45,0.52),(0.36,0.39,0.46)),
    "purple": ((0.70,0.55,0.90),(0.64,0.50,0.85),(0.56,0.42,0.75),(0.50,0.37,0.68)),
    "yellow": ((0.98,0.84,0.32),(0.95,0.78,0.28),(0.95,0.70,0.45),(0.87,0.58,0.36)),
    "blue": ((0.45,0.70,1.00),(0.40,0.64,0.95),(0.35,0.55,0.85),(0.30,0.48,0.78)),
    "snow": ((0.95,0.97,1.00),(0.88,0.92,0.98),(0.62,0.70,0.82),(0.54,0.62,0.75)),
    "ice": ((0.72,0.90,1.00),(0.65,0.85,0.98),(0.50,0.72,0.90),(0.44,0.64,0.84)),
    "castle": ((0.80,0.80,0.84),(0.74,0.74,0.79),(0.70,0.70,0.76),(0.62,0.62,0.68)),
    "green": ((0.45,0.85,0.45),(0.40,0.80,0.40),(0.35,0.70,0.35),(0.30,0.62,0.30)),
    "red": ((0.95,0.45,0.40),(0.90,0.40,0.36),(0.80,0.35,0.30),(0.72,0.30,0.26)),
    "cloud": ((0.98,0.97,1.00),(0.92,0.90,0.98),(0.82,0.78,0.95),(0.74,0.70,0.90)),
    "qstrata": ((0.80,0.74,0.64),(0.74,0.68,0.58),(0.66,0.58,0.48),(0.58,0.50,0.42)),
    "strata": ((0.95,0.62,0.38),(0.90,0.55,0.33),(0.86,0.45,0.28),(0.76,0.38,0.24)),
    "kitside": ((0.80,0.82,0.86),(0.76,0.78,0.83),(0.70,0.72,0.78),(0.64,0.66,0.72)),
}

# Tema → (yan doku, üst doku): freegameassets.com "Painterly Fantasy Textures" (CC0), 512 px.
# Listede olmayan temalar (renkli oyun blokları: yellow, red, blue, purple, cloud) düz renkli kalır.
TEX_DIR = "res://assets/textures/freegameassets/painterly/"
THEME_TEX = {
    "grass": ("mossy-earth", "lush-meadow-grass"), "grass2": ("mossy-earth", "lush-meadow-grass"),
    "sand": ("sandstone-block", "fine-beach-sand"), "strata": ("desert-cliff", "red-desert-dust"), "qstrata": ("cracked-cliff-face", "brown-crushed-rock"), "castle": ("pale-limestone-blocks", "cracked-stone-ground"), "canyon": ("desert-cliff", "red-desert-dust"),
    "quarry": ("cracked-cliff-face", "brown-crushed-rock"), "stone": ("granite-rock", "cracked-stone-ground"),
    "kitside": ("pale-limestone-blocks", None), "wood": ("weathered-planks", "dock-boards"),
    "floor": ("dock-boards", "dock-boards"), "factory": ("rivet-metal", "rivet-metal"),
    "snow": ("icy-rock-wall", "powder-snow"), "ice": ("icy-granite-cliff", "blue-ice-cracks"),
}

# Katmanlı kaya temaları (shader yüksekliğe göre şerit boyar). None = shader'daki kanyon renkleri.
STRATA = {"strata": None, "qstrata": ((0.78,0.74,0.68),(0.92,0.80,0.58),(0.62,0.56,0.50),(0.85,0.70,0.52))}

# Koyu dokuları aydınlat (tema → çarpan)
TEX_GAIN = {"factory": 1.75, "castle": 1.45, "grass": 1.35, "grass2": 1.35}

# KayKit Platformer Pack (CC0, Kay Lousberg): yürünen zeminlerin üstü bu renkli karolarla kaplanır.
# Tema → karo rengi. Listede olmayan temalar (kar, bulut, ahşap, iç mekân) eski görünümünde kalır.
KIT_DIR = "res://assets/models/kaykit/platformer/"
# Doğal temalar: üstü kit_top gölgelendiricisiyle (dokulu, saçaklı) çizilir, gövde temanın kendi dokusunu taşır.
NATURAL = ("grass", "grass2", "sand", "canyon", "quarry", "stone", "castle", "factory", "snow", "ice", "cloud")
KIT_COLOR = {"snow": "blue", "cloud": "blue", "castle": "blue", "grass": "green", "grass2": "green", "sand": "yellow", "yellow": "yellow", "quarry": "yellow",
             "canyon": "red", "red": "red", "green": "green", "stone": "blue", "factory": "blue", "blue": "blue", "ice": "blue"}

SKIES = {
    "day":     dict(top=(0.25,0.55,0.95), hor=(0.72,0.88,1.0), sun=(1,0.96,0.88), sun_e=1.25, amb=1.1, fog=(0.72,0.86,1.0), fog_d=0.0035, sun_rx=-50, sun_ry=30),
    "sunset":  dict(top=(0.35,0.45,0.85), hor=(1.0,0.75,0.55), sun=(1,0.82,0.62), sun_e=1.3, amb=1.0, fog=(1.0,0.8,0.65), fog_d=0.004, sun_rx=-28, sun_ry=60),
    "indoor":  dict(top=(0.30,0.35,0.50), hor=(0.55,0.55,0.65), sun=(1,0.9,0.75), sun_e=1.0, amb=1.3, fog=(0.45,0.45,0.55), fog_d=0.006, sun_rx=-60, sun_ry=20),
    "factory": dict(top=(0.30,0.40,0.60), hor=(0.65,0.70,0.80), sun=(0.95,0.95,1.0), sun_e=1.15, amb=1.15, fog=(0.6,0.65,0.75), fog_d=0.005, sun_rx=-55, sun_ry=-40),
    "quarry":  dict(top=(0.35,0.60,0.95), hor=(0.95,0.88,0.75), sun=(1,0.93,0.8), sun_e=1.3, amb=1.05, fog=(0.95,0.88,0.78), fog_d=0.004, sun_rx=-45, sun_ry=10),
    "night":   dict(ground=(0.03,0.04,0.12), top=(0.04,0.06,0.16), hor=(0.15,0.18,0.32), sun=(0.6,0.7,1.0), sun_e=0.35, amb=0.5, fog=(0.1,0.12,0.25), fog_d=0.01, sun_rx=-40, sun_ry=30),
    "storm":   dict(top=(0.12,0.10,0.22), hor=(0.30,0.25,0.42), sun=(0.8,0.7,1.0), sun_e=0.6, amb=0.8, fog=(0.25,0.22,0.38), fog_d=0.006, sun_rx=-50, sun_ry=30),
}

DECOR = {
    # ad: (dosya, temel ölçek, y düzeltmesi oranı)
    "tree": ("Tree", 0.55, 0), "tree_fruit": ("Tree_Fruit", 0.55, 0), "bush": ("Bush", 0.4, 0),
    "bush_fruit": ("Bush_Fruit", 0.4, 0), "grass": ("Grass_1", 1.0, -0.92), "grass2": ("Grass_2", 1.0, -0.92),
    "grass3": ("Grass_3", 1.0, -0.92), "rock": ("Rock_1", 0.7, 0), "rock2": ("Rock_2", 0.7, 0),
    "cloud": ("Cloud_1", 2.4, 0), "cloud2": ("Cloud_2", 2.4, 0), "cloud3": ("Cloud_3", 2.4, 0),
    "flag": ("Goal_Flag", 0.9, 0), "arrow": ("Arrow", 0.8, 0), "arrow_up": ("Arrow_Up", 0.6, 0),
    "arrow_side": ("Arrow_Side", 0.6, 0), "plant": ("Plant_Large", 0.8, 0), "plant_small": ("Plant_Small", 0.8, 0),
    "fence": ("Fence_Middle", 0.8, 0), "fence_corner": ("Fence_Corner", 0.8, 0), "pipe": ("Pipe_Straight", 0.5, 0.5),
    "pipe90": ("Pipe_90", 0.5, 0.5), "pipe_end": ("Pipe_End", 0.5, 0.5), "tower": ("Tower", 0.5, 0), "chest": ("Chest", 0.5, 0),
    "door": ("Door", 0.6, 0), "lever": ("Lever", 0.8, 0), "cannon": ("Cannon", 0.5, 0.27), "bomb": ("Bomb", 0.5, 0.29),
    "gem": ("Gem_Blue", 0.4, 0.42), "gem_pink": ("Gem_Pink", 0.4, 0.4), "star": ("Star", 0.5, 0.32), "key": ("Key", 0.6, 0.3),
    "rockplat": ("RockPlatforms_1", 0.7, 0), "rockplat2": ("RockPlatforms_2", 0.7, 0), "rocktall": ("RockPlatform_Tall", 0.7, 0),
    "bricks": ("Cube_Bricks", 0.5, 0.5), "qblock": ("Cube_Question", 0.5, 0.5), "bridge": ("Bridge_Small", 0.6, 0.17),
    "stairs": ("Stairs", 0.6, 0.6), "spikes_deco": ("Spikes", 0.4, 0),
    # Kenney Platformer Kit (CC0): ağaç, çiçek, çimen, kaya — KayKit karolarıyla aynı oyuncak tarzı
    "k_tree": ("kenney:tree", 3.0, 0), "k_pine": ("kenney:tree-pine", 2.4, 0),
    "k_tree_snow": ("kenney:tree-snow", 3.0, 0), "k_pine_snow": ("kenney:tree-pine-snow", 2.4, 0),
    "k_flowers": ("kenney:flowers", 2.6, 0), "k_flowers_tall": ("kenney:flowers-tall", 2.4, 0),
    "k_grass": ("kenney:grass", 2.4, 0), "k_plant": ("kenney:plant", 2.6, 0),
    "k_rocks": ("kenney:rocks", 2.2, 0), "k_stones": ("kenney:stones", 2.4, 0),
    "k_mushrooms": ("kenney:mushrooms", 2.4, 0),
}

# Eski Quaternius süsleri → Kenney Platformer Kit karşılıkları (kit açıkken)
KIND_ALIAS = {"tree": "k_tree", "tree_fruit": "k_pine", "bush": "k_flowers_tall", "bush_fruit": "k_mushrooms",
              "grass": "k_grass", "grass2": "k_flowers", "grass3": "k_plant", "rock": "k_rocks", "rock2": "k_rocks",
              "plant": "k_flowers_tall", "plant_small": "k_plant"}
KENNEY_DIR = "res://assets/models/kenney/platformer/"

ENTITIES = {
    "copy": ("Area3D", "res://scripts/abilities/copy_source.gd"),
    "battery": ("Area3D", "res://scripts/entities/battery.gd"),
    "screw": ("Area3D", "res://scripts/entities/golden_screw.gd"),
    "checkpoint": ("Area3D", "res://scripts/entities/checkpoint.gd"),
    "crate": ("StaticBody3D", "res://scripts/entities/crate.gd"),
    "enemy": ("CharacterBody3D", "res://scripts/entities/enemy.gd"),
    "hazard": ("Area3D", "res://scripts/entities/hazard.gd"),
    "wind": ("Area3D", "res://scripts/entities/wind_zone.gd"),
    "metal": ("StaticBody3D", "res://scripts/entities/metal_block.gd"),
    "cracked": ("StaticBody3D", "res://scripts/entities/cracked_floor.gd"),
    "button": ("Area3D", "res://scripts/entities/heavy_button.gd"),
    "gate": ("AnimatableBody3D", "res://scripts/entities/gate.gd"),
    "water": ("Area3D", "res://scripts/entities/water_zone.gd"),
    "exit": ("Area3D", "res://scripts/entities/area_exit.gd"),
    "platform": ("AnimatableBody3D", "res://scripts/entities/platforms.gd"),
    "hint": ("Area3D", "res://scripts/entities/hint_zone.gd"),
    "trampoline": ("Area3D", "res://scripts/entities/trampoline.gd"),
    "camzone": ("Area3D", "res://scripts/level/camera_zone.gd"),
    "trigger": ("Area3D", "res://scripts/entities/trigger.gd"),
    "prop": ("Node3D", "res://scripts/entities/prop.gd"),
    "cannon": ("Area3D", "res://scripts/setpiece/cannon.gd"),
    "vista": ("Area3D", "res://scripts/setpiece/vista.gd"),
    "setpiece": ("Area3D", "res://scripts/setpiece/setpiece.gd"),
    "menu": ("Area3D", "res://scripts/ui/menu_object.gd"),
    "boss": ("Node3D", "res://scripts/boss/crane_boss.gd"),
    "giant": ("Node3D", "res://scripts/boss/snow_giant_boss.gd"),
    "captain": ("Node3D", "res://scripts/boss/captain_boss.gd"),
    "statik": ("Node3D", "res://scripts/boss/static_boss.gd"),
}


def fmt(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return "%.6g" % v
    if isinstance(v, str):
        if v.startswith("@raw:"):
            return v[5:]
        return '"%s"' % v
    if isinstance(v, tuple) and len(v) == 3:
        return "Vector3(%s, %s, %s)" % tuple(fmt(c) for c in v)
    if isinstance(v, tuple) and len(v) == 2:
        return "Vector2(%s, %s)" % tuple(fmt(c) for c in v)
    if isinstance(v, tuple) and len(v) == 4:
        return "Color(%s, %s, %s, %s)" % tuple(fmt(c) for c in v)
    if isinstance(v, list):
        return 'Array[NodePath]([%s])' % ", ".join('NodePath("%s")' % p for p in v)
    raise ValueError(v)


# ---- Dönüşler: yol tasarımda dümdüz (-Z) yazılır, alan gerçekte köşeli/kıvrımlı kurulur ----
# TURNS: [(pivot_x, pivot_z, derece), ...] tasarım uzayında, pivot_z büyükten küçüğe. Tasarım z'si pivot_z'den
# küçük olan (yolun ilerisindeki) her şey o pivot etrafında döner; derece > 0 sola (batıya), < 0 sağa.
# Level.turns([...]) ile kurulur; sahne köküne metadata/turns olarak yazılır (testler tests/turns.gd ile okur).
TURNS = []
RAW = [False]     # True iken tf dönüş uygulamaz (ebeveynine göre yerel konumlar)
ZREF = [None]     # ayarlıysa bölge bu z'ye göre seçilir: bir zeminin karoları ve süsleri zeminle birlikte döner


def turn_point(x, z):
    """Tasarım noktası → dünya noktası ve toplam dönüş (radyan, Godot rotation.y yönünde)."""
    yaw = 0.0
    zr = z if ZREF[0] is None else ZREF[0]
    for (px, pz, deg) in reversed([t for t in TURNS if zr < t[1]]):
        a = math.radians(deg)
        dx, dz = x - px, z - pz
        x, z = px + dx * math.cos(a) + dz * math.sin(a), pz - dx * math.sin(a) + dz * math.cos(a)
        yaw += a
    return x, z, yaw


def turn_vec(v, z):
    """Tasarım yön vektörü (ör. platform ofseti) → dünya yönü; z: nesnenin tasarım z'si."""
    a = sum(math.radians(t[2]) for t in TURNS if z < t[1])
    return (v[0] * math.cos(a) + v[2] * math.sin(a), v[1], -v[0] * math.sin(a) + v[2] * math.cos(a))


# Zeminler (üst yüzeyi olan kutular): [cx, cz, sx, sz, üst y]. Bir zeminin üstüne konan her şey (sandık, pil, süs,
# düşman...) o zeminle AYNI bölgede sayılır. Yoksa dönüş noktasının üstünde duran bir platformda platform dönmez,
# üstündekilerin pivot_z'den ilerideki yarısı döner ve havada kalır (geliştirici testi 2026-11-22, Kaya Ocağı sütunu).
SUPPORTS = []


def _region(z):
    return sum(1 for t in TURNS if z < t[1])


def support_z(x, y, z):
    """(x,y,z) bir zeminin üstündeyse (üst yüzeyin 0,6 m altı ile 4 m üstü arası) ve o zemin başka bir dönüş
    bölgesindeyse zeminin merkez z'sini döndürür; değilse None."""
    best = None
    for (cx, cz, sx, sz, top, rz) in SUPPORTS:
        if abs(x - cx) <= sx / 2 + 0.05 and abs(z - cz) <= sz / 2 + 0.05 and top - 0.6 <= y <= top + 4.0:
            if best is None or top > best[1]:
                best = (rz, top)
    if best is not None and _region(best[0]) != _region(z):
        return best[0]
    return None


def ref_z(x, y, z):
    """Bir noktanın hangi dönüş bölgesinde sayılacağını veren z: elle ayarlanan bölge, yoksa altındaki zemin, yoksa kendi z'si."""
    if ZREF[0] is not None:
        return ZREF[0]
    sz = support_z(x, y, z)
    return z if sz is None else sz


def world_xz(x, y, z):
    """Tasarım noktası → dünya (x, z); tf ile aynı bölge kuralını kullanır."""
    if not TURNS:
        return x, z
    keep = ZREF[0]
    ZREF[0] = ref_z(x, y, z)
    try:
        wx, wz, _ = turn_point(x, z)
    finally:
        ZREF[0] = keep
    return wx, wz


def glb_bounds(path):
    """assets/models/ altına göre GLB yolunun köşe sınırları (en küçük, en büyük) — düğüm ölçeği yok sayılır."""
    with open(os.path.join(ROOT, "assets", "models", path), "rb") as f:
        d = f.read()
    n = struct.unpack("<I", d[12:16])[0]
    j = json.loads(d[20:20 + n])
    lo = [1e9] * 3; hi = [-1e9] * 3
    for m in j["meshes"]:
        for p in m["primitives"]:
            a = j["accessors"][p["attributes"]["POSITION"]]
            lo = [min(u, v) for u, v in zip(lo, a["min"])]; hi = [max(u, v) for u, v in zip(hi, a["max"])]
    return lo, hi


class _Region:
    """with L.region(z): bloğundaki her şey z'nin dönüş bölgesinde sayılır (dönüş noktasındaki bir platforma bağlı
    yan platformlar, gizli köşeler: platformla birlikte dursunlar)."""
    def __init__(self, z):
        self.z = z
    def __enter__(self):
        self.keep = ZREF[0]
        ZREF[0] = self.z
    def __exit__(self, *a):
        ZREF[0] = self.keep


def tf(x, y, z, rx=0.0, ry=0.0, s=1.0, rz=0.0):
    if TURNS and not RAW[0]:
        auto = support_z(x, y, z) if ZREF[0] is None else None
        if auto is not None:
            ZREF[0] = auto
        try:
            x, z, yaw = turn_point(x, z)
        finally:
            if auto is not None:
                ZREF[0] = None
        ry -= yaw          # tf'in ry'si Godot'un rotation.y'sinin tersi yönde yazılır (bkz. ramp notu)
    cx, sx = math.cos(rx), math.sin(rx)
    cy, sy = math.cos(ry), math.sin(ry)
    cz, sz = math.cos(rz), math.sin(rz)
    def rot(v):
        # Rz, sonra Rx, sonra Ry
        v = (cz*v[0]-sz*v[1], sz*v[0]+cz*v[1], v[2])
        v = (v[0], cx*v[1]-sx*v[2], sx*v[1]+cx*v[2])
        return (cy*v[0]+sy*v[2], v[1], -sy*v[0]+cy*v[2])
    X, Y, Z = [tuple(c*s if isinstance(s, (int, float)) else c for c in rot(v)) for v in ((1,0,0),(0,1,0),(0,0,1))]
    if isinstance(s, tuple):
        # Eksen başına ölçek YEREL eksenlerde uygulanır (parça dönünce ölçeği de onunla döner). Yazılan üçlüler
        # Godot'ta tabanın satırlarıdır; yerel ölçek için her satırın j. bileşeni s[j] ile çarpılır.
        # (2026-11-22'ye kadar satır başına çarpılıyordu: dönen zeminlerde uzun ince parçalar eski yönünde kalıyordu.)
        X = tuple(c*k for c, k in zip(X, s)); Y = tuple(c*k for c, k in zip(Y, s)); Z = tuple(c*k for c, k in zip(Z, s))
    f = lambda v: ", ".join("%.6g" % c for c in v)
    return "Transform3D(%s, %s, %s, %s)" % (f(X), f(Y), f(Z), f((x, y, z)))


class Level:
    def __init__(self, area_id, title, out, sky="day", music="res://assets/audio/opengameart/happy_clappy_loop.mp3",
                 kill_height=-12.0, safe=False, water=-8.0, seed=1, start_ability="", root_script="res://scripts/level/area.gd", extra_props=None, rig=True, kit=True):
        random.seed(seed)
        self.use_kit = kit
        self.kit_items = []
        self.kit_rng = random.Random(seed * 7 + 3)   # ayrı üreteç: eski süs yerleşimi değişmesin
        self.dress_rng = random.Random(seed * 13 + 5)   # Tripo kenar süsleri için ayrı üreteç (eski yerleşim aynı kalır)
        self.area_id, self.title, self.out = area_id, title, out
        self.sky, self.music, self.kill, self.safe, self.water = sky, music, kill_height, safe, water
        self.start_ability = start_ability
        self.root_script = root_script
        self.extra_props = extra_props or {}
        self.rig = rig
        self.nodes = []
        self.extra_subs = []
        self.ext = {}
        self.used_themes = set()
        self.counters = {}
        self.groups = ["Level", "Entities", "Batteries", "Decor", "Clouds", "Guide", "Labels"]
        self.grounds = []        # (cx, cz, sx, sz, top): uzak simgelerin yerini bulmak için
        self.landmark_req = None

    def _ext(self, kind, path):
        key = path
        if key not in self.ext:
            self.ext[key] = (kind, "e%d" % len(self.ext))
        return self.ext[key][1]

    def _name(self, base):
        n = self.counters.get(base, 0) + 1
        self.counters[base] = n
        return "%s_%d" % (base, n)

    # ---- Zemin kutuları (ölçülü, çarpışmalı) ----
    def box(self, x, y, z, sx, sy, sz, theme="grass", rx=0.0, ry=0.0, name=None, parent="Level"):
        self.used_themes.add(theme)
        if abs(rx) < 1e-6 and abs(math.sin(ry * 2)) < 1e-6 and sx >= 1.0 and sz >= 1.0:
            swap = abs(math.sin(ry)) > 0.5
            SUPPORTS.append([x, z, sz if swap else sx, sx if swap else sz, y + sy / 2, z if ZREF[0] is None else ZREF[0]])
        name = name or self._name("Kutu")
        self.nodes.append('[node name="%s" type="CSGBox3D" parent="%s"]\ntransform = %s\nuse_collision = true\nsize = Vector3(%s, %s, %s)\nmaterial = SubResource("m_%s")\n'
                          % (name, parent, tf(x, y, z, rx, ry), fmt(sx), fmt(sy), fmt(sz), theme))
        return name

    def top(self, cx, top, cz, sx, sz, depth=3.0, theme="grass", name=None, ry=0.0, side=None):
        """Üst yüzeyi 'top' yüksekliğinde olan kutu (çoğu zemin böyle).
        kit açıksa üstü KayKit platform karolarıyla kaplanır; kutu gri gövde olur."""
        keep = ZREF[0]
        if keep is None:
            ZREF[0] = cz  # örtü, karolar ve kenar süsleri zeminin kendisiyle aynı bölgede kalsın
        try:
            return self._top(cx, top, cz, sx, sz, depth, theme, name, ry, side)
        finally:
            ZREF[0] = keep

    def _top(self, cx, top, cz, sx, sz, depth, theme, name, ry, side):
        if sx * sz <= 1200:
            self.grounds.append((cx, cz, sx, sz, top) if abs(math.sin(ry)) < 0.5 else (cx, cz, sz, sx, top))
        if abs(math.sin(ry * 2)) < 1e-6:
            self._edge_dress(cx, top, cz, sx, sz, theme)
            self._tripo_dress(cx, top, cz, sx, sz, theme)
        if self.use_kit and theme in KIT_COLOR and abs(math.sin(ry * 2)) < 1e-6 and sx * sz <= 1200:   # uzaktaki dev zeminler karosuz
            if abs(math.sin(ry)) > 0.5:
                self._kit_tiles(cx, top, cz, sz, sx, KIT_COLOR[theme], theme)
            else:
                self._kit_tiles(cx, top, cz, sx, sz, KIT_COLOR[theme], theme)
            theme = side or (theme if theme in NATURAL else "kitside")
        return self.box(cx, top - depth / 2, cz, sx, depth, sz, theme, ry=ry, name=name)

    def island(self, cx, top, cz, sx, sz, theme="grass", skirt=True, under=True, depth=2.5):
        """Yüzen ada: üst zemin + (isteğe bağlı) 1,3 m aşağıda taşan ikinci kat + daralan alt gövde.
        Dikdörtgen yerine katmanlı, oyuncak blok gibi bir siluet verir."""
        self.top(cx, top, cz, sx, sz, depth=depth, theme=theme)
        if skirt:
            self.top(cx, top - 1.3, cz, sx + 1.6, sz + 1.6, depth=1.6, theme=theme)
        if under:
            b = top - (2.9 if skirt else depth)
            self.box(cx, b - 1.5, cz, sx * 0.75, 3.0, sz * 0.75, "grass")
            self.box(cx, b - 3.8, cz, sx * 0.45, 1.6, sz * 0.45, "grass")

    def kenney(self, model, x, y, z, ry=0.0, s=2.4, solid=True):
        """Kenney Platformer Kit süsü (MultiMesh), ör. kenney("fence-straight", 1, 0, 2). solid=False: çarpışmasız."""
        self.kit_items.append((KENNEY_DIR + model + ".glb" + ("" if solid else "#nosolid"), tf(x, y, z, 0, ry, s)))

    def kit(self, model, x, y, z, ry=0.0, s=1.0):
        """KayKit süsü (çarpışmasız), ör. kit("cone_red", 2, 0, 3)."""
        self.kit_items.append((KIT_DIR + model + ".gltf", tf(x, y, z, 0, ry, s)))

    def model(self, path, x, y, z, ry=0.0, s=1.0, solid=True):
        """Herhangi bir glTF/GLB süs (MultiMesh; iri olanlara oyunda çarpışma eklenir, bkz. decor_solid.gd), ör. model("kaykit/furniture/couch_pillows", ...).
        Yol assets/models/ altına göredir; uzantı yoksa .gltf eklenir."""
        if not path.endswith((".gltf", ".glb", ".fbx")):
            path += ".gltf"
        # solid=False: iri de olsa çarpışma eklenmez (zemin kenarı süsleri; zıplama yolunu kapatmasın). Bkz. decor_solid.gd
        self.kit_items.append(("res://assets/models/" + path + ("" if solid else "#nosolid"), tf(x, y, z, 0, ry, s)))

    # Tema → kenar süsleri (çarpışmasız). Geniş zeminlerin kenarlarına serpiştirilir; ortası yürüme alanı kalır.
    EDGE_DRESS = {
        "snow": ("kenney/holiday/snow-pile.glb", "kenney/holiday/rocks-small.glb", "kenney/holiday/rocks-medium.glb",
                 "kenney/holiday/tree-snow-a.glb", "kenney/holiday/tree-snow-b.glb", "kenney/holiday/snow-flat.glb"),
        "cloud": ("kaykit/medieval/cloud_big.gltf", "kaykit/medieval/cloud_small.gltf"),
    }

    def _edge_dress(self, cx, top, cz, sx, sz, theme):
        if theme not in self.EDGE_DRESS or not self.use_kit or sx * sz < 30 or sx * sz > 1200 or self.area_id == "ch3_magara":
            return
        models = self.EDGE_DRESS[theme]
        n = int((sx + sz) / 3.5)
        for _ in range(n):
            side = self.kit_rng.randrange(2, 4) if sx < sz * 1.5 else self.kit_rng.randrange(4)   # yol boyunca: yan kenarlar (kamera önü boş)
            t = self.kit_rng.uniform(-0.45, 0.45)
            inset = self.kit_rng.uniform(0.5, 1.2)
            if side < 2:
                x = cx + t * sx; z = cz + (sz / 2 - inset) * (1 if side == 0 else -1)
            else:
                z = cz + t * sz; x = cx + (sx / 2 - inset) * (1 if side == 2 else -1)
            m = self.kit_rng.choice(models)
            sc = self.kit_rng.uniform(1.2, 1.8) if "tree" not in m else self.kit_rng.uniform(1.3, 1.9)
            if "cloud" in m:
                sc = self.kit_rng.uniform(0.9, 1.4)
                self.model(m, x, top - 0.9, z, self.kit_rng.uniform(0, math.tau), sc, solid=False)
            else:
                self.model(m, x, top, z, self.kit_rng.uniform(0, math.tau), sc, solid=False)

    # Tema → Tripo Studio süsleri (çarpışmasız, zeminin kenar şeridinde, seyrek). (yol, en küçük, en büyük yükseklik m)
    TRIPO_DRESS = {
        "grass": (("tripo/decor/flower_bush.glb", 0.8, 1.2),),
        "grass2": (("tripo/decor/flower_bush.glb", 0.8, 1.2),),
        "sand": (("tripo/decor/barrels.glb", 1.0, 1.3), ("tripo/decor/buoy.glb", 1.2, 1.5),
                 ("tripo/decor/palm_tree.glb", 2.6, 3.4), ("tripo/decor/coral_rocks.glb", 0.8, 1.1)),
        "wood": (("tripo/decor/barrels.glb", 1.0, 1.3), ("tripo/decor/buoy.glb", 1.2, 1.5)),
        "factory": (("tripo/decor/barrels.glb", 1.0, 1.3), ("tripo/decor/toolbox.glb", 0.8, 1.0)),
        "snow": (("tripo/decor/snowy_pine.glb", 2.2, 3.0), ("tripo/decor/frozen_rocks.glb", 0.9, 1.3),
                 ("tripo/decor/ice_lantern.glb", 1.8, 2.1)),
        "ice": (("tripo/decor/frozen_rocks.glb", 0.9, 1.3),),
        "cloud": (("tripo/decor/sky_windmill.glb", 2.6, 3.4), ("tripo/decor/balloon_bunch.glb", 1.7, 2.2),
                  ("tripo/decor/cloud_bush.glb", 0.6, 0.9)),
        "castle": (("tripo/decor/balloon_bunch.glb", 1.7, 2.2), ("tripo/decor/cloud_bush.glb", 0.6, 0.9)),
        # Bölüm 5'in renkli oyuncak zeminleri ("red", "yellow", "green", "blue" temaları)
        "toy": (("tripo/decor/lollipop_tree.glb", 1.9, 2.6), ("tripo/decor/toy_soldier.glb", 1.6, 2.1),
                ("tripo/decor/toy_train.glb", 0.9, 1.1), ("tripo/decor/spinning_top.glb", 0.8, 1.1)),
    }

    def _tripo_dress(self, cx, top, cz, sx, sz, theme):
        only = {"sand": "ch2", "wood": "ch2", "snow": "ch3", "ice": "ch3", "cloud": "ch4", "castle": "ch4"}
        if theme in only and not self.area_id.startswith(only[theme]):
            return   # bölüme özgü süsler yalnızca kendi bölümünde (ör. liman süsleri kanyon kumunda değil)
        if theme in ("snow", "ice") and self.area_id == "ch3_magara":
            return   # mağarada tavan alçak
        if theme in ("red", "yellow", "green", "blue"):
            if not self.area_id.startswith("ch5"):
                return
            theme = "toy"
        if theme not in self.TRIPO_DRESS or not self.use_kit or sx * sz < 40 or sx * sz > 1200 or min(sx, sz) < 5:
            return
        n = int((sx + sz) / 14)
        for _ in range(n):
            path, hmin, hmax = self.dress_rng.choice(self.TRIPO_DRESS[theme])
            lo, hi = glb_bounds(path)
            sc = self.dress_rng.uniform(hmin, hmax) / (hi[1] - lo[1])
            inset = (max(hi[0] - lo[0], hi[2] - lo[2]) * sc) / 2 + 0.25
            side = self.dress_rng.randrange(2, 4) if sx < sz * 1.5 else self.dress_rng.randrange(4)   # yol boyunca: yan kenarlar
            t = self.dress_rng.uniform(-0.42, 0.42)
            if side < 2:
                x = cx + t * sx; z = cz + (sz / 2 - inset) * (1 if side == 0 else -1)
            else:
                z = cz + t * sz; x = cx + (sx / 2 - inset) * (1 if side == 2 else -1)
            self.model(path, x, top - lo[1] * sc, z, self.dress_rng.uniform(0, math.tau), sc, solid=False)

    def scatter(self, models, x0, x1, z0, z1, y, n, smin=1.0, smax=1.5, clear=None):
        """Bir alana süs serpiştir (çarpışmasız). models: assets/models/ altına göre yollar.
        clear=(xa, xb): bu x aralığını boş bırak (yürüme hattı)."""
        for _ in range(n):
            for _try in range(10):
                x = self.kit_rng.uniform(x0, x1)
                if not clear or not (clear[0] < x < clear[1]):
                    break
            self.model(self.kit_rng.choice(models), x, y, self.kit_rng.uniform(z0, z1), self.kit_rng.uniform(0, math.tau), self.kit_rng.uniform(smin, smax))

    def solid(self, x, y, z, sx, sy, sz, parent="Level"):
        """Görünmez çarpışma kutusu (görüntüyü modeller verirken duvar/mobilya çarpışması için)."""
        sid = "solid_%d" % len(self.extra_subs)
        self.extra_subs.append('[sub_resource type="BoxShape3D" id="%s"]\nsize = Vector3(%s, %s, %s)\n' % (sid, fmt(sx), fmt(sy), fmt(sz)))
        name = self._name("Duvar")
        self.nodes.append('[node name="%s" type="StaticBody3D" parent="%s"]\ntransform = %s\n' % (name, parent, tf(x, y, z)))
        self.nodes.append('[node name="Shape" type="CollisionShape3D" parent="%s/%s"]\nshape = SubResource("%s")\n' % (parent, name, sid))
        return name

    TRIPO_PLANTS = {"grass": "tripo/decor/grass_tuft.glb", "flowers": "tripo/decor/flower_patch.glb"}

    def _tripo_tile(self, color):
        """Bölüme göre Tripo zemin karosu (assets/models/ altına göre) ya da None (KayKit karosu kalır)."""
        a = self.area_id
        if a == "ch5_volkan":
            return "tripo/tiles/tile_volcano.glb"
        if a.startswith("ch4"):
            return "tripo/tiles/tile_sky.glb"
        if a.startswith("ch3"):
            return "tripo/tiles/tile_snow.glb"
        if a.startswith("ch2"):
            return "tripo/tiles/tile_dock.glb"
        if a.startswith("ch1") and color == "green":
            return "tripo/tiles/tile_grass.glb"
        return None

    def _kit_tiles(self, cx, top, cz, sx, sz, color, theme=""):
        if theme in NATURAL:
            # Doğal zemin: tek parça örtü (dikişsiz, 12 üçgen); kit_batch "cap#tema"yı kit_top gölgelendiricisiyle çizer
            self.kit_items.append(("cap#" + theme, tf(cx, top - 0.48, cz, 0, 0, (sx + 0.04, 1.0, sz + 0.04))))
        else:
            T = 2 if min(sx, sz) >= 1.5 else 1   # 2 m karolar: oyuncak blok görünümü (çizgiler sık)
            model = KIT_DIR + "platform_%dx%dx1_%s.gltf" % (T, T, color)
            nx = max(1, round(sx / T)); nz = max(1, round(sz / T))
            kx = (sx / nx + 0.04) / T; kz = (sz / nz + 0.04) / T   # 2 cm taşar: kutu kenarıyla titreşmez
            tile = self._tripo_tile(color) if T == 2 else None
            if tile:
                # Tripo karosu: kutusu (genişlik × 1 m × derinlik) karoya gerilir, üstü zeminle aynı hizada
                lo, hi = glb_bounds(tile)
                s3 = (kx * T / (hi[0] - lo[0]), 1.0 / (hi[1] - lo[1]), kz * T / (hi[2] - lo[2]))
                model = "res://assets/models/" + tile + "#nosolid"
            for i in range(nx):
                for k in range(nz):
                    x = cx - sx / 2 + (i + 0.5) * sx / nx
                    z = cz - sz / 2 + (k + 0.5) * sz / nz
                    if tile:
                        self.kit_items.append((model, tf(x - (lo[0] + hi[0]) / 2 * s3[0], top + 0.02 - hi[1] * s3[1],
                                                         z - (lo[2] + hi[2]) / 2 * s3[2], 0, 0, s3)))
                    else:
                        self.kit_items.append((model, tf(x, top - 0.98, z, 0, 0, (kx, 1.0, kz))))
        # Çiçek ve çimen serpiştir (çarpışmasız, MultiMesh): boş zeminler canlansın. Kenarlardan uzak.
        if color in ("green", "yellow") and sx * sz >= 16:
            n = int(sx * sz / 11)
            kinds = ("flowers", "grass", "flowers", "plant") if color == "green" else ("grass", "rocks", "plant", "stones")
            for _ in range(n):
                px = cx + self.kit_rng.uniform(-sx / 2 + 0.8, sx / 2 - 0.8)
                pz = cz + self.kit_rng.uniform(-sz / 2 + 0.8, sz / 2 - 0.8)
                k = self.kit_rng.choice(kinds)
                sc = self.kit_rng.uniform(1.2, 1.8) if k != "rocks" else self.kit_rng.uniform(0.8, 1.2)
                rot = self.kit_rng.uniform(0, math.tau)
                if k in self.TRIPO_PLANTS:
                    # Tripo çimen/çiçek: Kenney'nin yerine, yüksekliği ~0,3 m × sc
                    path = self.TRIPO_PLANTS[k]
                    lo, hi = glb_bounds(path)
                    s = 0.3 * sc / (hi[1] - lo[1])
                    self.kit_items.append(("res://assets/models/" + path + "#nosolid", tf(px, top - lo[1] * s, pz, 0, rot, s)))
                    continue
                self.kit_items.append((KENNEY_DIR + k + ".glb", tf(px, top, pz, 0, rot, sc)))
        # Geniş zeminlerin bir köşesine küçük süs: bayrak ya da koni (çarpışmasız)
        if sx >= 6 and sz >= 6 and self.kit_rng.random() < 0.55:
            ex = self.kit_rng.choice((-1, 1)); ez = self.kit_rng.choice((-1, 1))
            px = cx + ex * (sx / 2 - 0.6); pz = cz + ez * (sz / 2 - 0.6)
            c = self.kit_rng.choice(("blue", "green", "red", "yellow"))
            if self.kit_rng.random() < 0.5:
                self.kit("flag_A_%s" % c, px, top, pz, ry=self.kit_rng.uniform(0, math.tau))
            else:
                for q in range(self.kit_rng.randint(1, 3)):
                    self.kit("cone_%s" % c, px - ex * q * 0.55, top, pz, ry=self.kit_rng.uniform(0, math.tau))

    def ramp(self, cx, cz, length, width, rise, theme="grass2", ry=0.0, base=0.0):
        """base yüksekliğinden başlayıp yerel -Z yönünde 'rise' kadar yükselen rampa."""
        a = math.atan2(rise, length)
        L = math.hypot(length, rise)
        # tf() eğimi ry=0'da ters yazıyordu (ry=π'de doğru çıkıyor): yönü Godot'ta ölçülerek düzeltildi
        if math.cos(ry) > 0:
            a = -a
        return self.box(cx, base + rise / 2 - 0.2 * math.cos(a), cz, width, 0.4, L, theme, rx=a, ry=ry)

    # ---- Varlıklar ----
    def region(self, z):
        """with L.region(z): ... → bloktaki her şey z'nin dönüş bölgesinde kurulur. Bkz. _Region."""
        return _Region(z)

    def turns(self, lst):
        """Alanın dönüşlerini kur (betiğin başında, her şeyden önce). Bkz. TURNS."""
        TURNS[:] = sorted(lst, key=lambda t: -t[1])
        self._turns = list(TURNS)

    def wall_spans(self, z0, z1, dist=16.0, margin=6.0):
        """Yol boyunca yan duvar/bina dilimleri: [(yan, za, zb), ...] (yan -1 sol/batı, +1 sağ/doğu; tasarım z'si).
        Dilimler dönüş noktalarında bölünür ve dönüşün iç tarafında kısaltılır ki komşu yol kesiminin
        üstüne taşmasın. Dönüşsüz alanda iki yan için tek dilim döner."""
        cuts = [z0] + [t[1] for t in TURNS if z1 < t[1] < z0] + [z1]
        degs = [0.0] + [t[2] for t in TURNS if z1 < t[1] < z0] + [0.0]
        out = []
        for i in range(len(cuts) - 1):
            za, zb = cuts[i], cuts[i + 1]
            for side in (-1, 1):
                a, b = za, zb
                d_in, d_out = degs[i], degs[i + 1]
                # giriş dönüşünün iç tarafı: sola dönüşte sol yan; çıkış dönüşü için de aynı
                if d_in * -side > 0:
                    a -= min(dist * math.tan(math.radians(min(abs(d_in), 80))), 60) + margin
                if d_out * -side > 0:
                    b += min(dist * math.tan(math.radians(min(abs(d_out), 80))), 60) + margin
                if a - b >= 4:
                    out.append((side, a, b))
        return out

    def ent(self, etype, x, y, z, ry=0.0, name=None, parent="Entities", groups=None, meta=None, **props):
        typ, path = ENTITIES[etype]
        local = parent not in self.groups        # ebeveynine göre yerel konum: dönüş uygulanmaz
        if TURNS and not local:
            for k in ("offset", "move"):          # hareket yönleri de yolla birlikte döner
                if k in props and isinstance(props[k], tuple) and len(props[k]) == 3:
                    props[k] = turn_vec(props[k], ref_z(x, y, z))
        RAW[0] = local
        e = self._ext("Script", path)
        name = name or self._name(etype.capitalize())
        g = (' groups=[%s]' % ", ".join('"%s"' % x for x in groups)) if groups else ""
        lines = ['[node name="%s" type="%s" parent="%s"%s]' % (name, typ, parent, g), "transform = %s" % tf(x, y, z, 0, ry), 'script = ExtResource("%s")' % e]
        for k, v in props.items():
            lines.append("%s = %s" % (k, fmt(v)))
        for k, v in (meta or {}).items():
            lines.append("metadata/%s = %s" % (k, fmt(v)))
        self.nodes.append("\n".join(lines) + "\n")
        RAW[0] = False
        return name

    # ---- "Vay" anları (docs/features/vay-anlari/design.md). Hedefler tasarım koordinatıyla verilir; köşeli
    # alanlarda hedef başka bir yol parçasında olsa bile dünya yönü burada hesaplanır. ----
    def _world_offset(self, x, y, z, target):
        wx, wz = world_xz(x, y, z)
        tx, tz = world_xz(target[0], target[1], target[2])
        return "@raw:Vector3(%.6g, %.6g, %.6g)" % (tx - wx, target[1] - y, tz - wz)

    def cannon(self, x, y, z, target, arc=6.0, time=1.7, secret=False, finish=False):
        """Fırlatma Topu: Bip'i (x,y,z)'den target'a kavisle fırlatır. secret=True: mor kaide (gizli köşeye gider)."""
        return self.ent("cannon", x, y, z, offset=self._world_offset(x, y, z, target), arc=arc, time=time, secret=secret, finish=finish)

    def vista(self, x, y, z, target, title="", size=(8, 4, 4)):
        """Manzara anı: Bip buraya ilk girince kamera target'a döner, başlık çıkar."""
        return self.ent("vista", x, y, z, size=size, title=title, offset=self._world_offset(x, y, z, target))

    def setpiece(self, kind, x, y, z, center, size=(10, 5, 4), big=1.0, repeat=0.0, ry=0.0):
        """Tetiklenen gösteri (balina, patlama, havai fişek...): Bip kutuya ilk girince center'da oynar."""
        return self.ent("setpiece", x, y, z, ry=ry, kind=kind, size=size, big=big, repeat=repeat,
                        offset=self._world_offset(x, y, z, center))

    def secret(self, sid, x, y, z, sx, sz):
        """Gizli köşe: Bip ilk girince 'Gizli köşe!' afişi ve müziği (area.gd secret_found)."""
        return self.ent("trigger", x, y, z, size=(sx, 3, sz), method_name="secret_found", arg=sid)

    def battery(self, x, y, z):
        return self.ent("battery", x, y + 0.8, z, parent="Batteries", name=self._name("Pil"))

    def battery_line(self, a, b, n):
        for i in range(n):
            t = i / max(n - 1, 1)
            self.battery(a[0] + (b[0]-a[0])*t, a[1] + (b[1]-a[1])*t, a[2] + (b[2]-a[2])*t)

    def battery_arc(self, a, b, n, h):
        for i in range(n):
            t = i / max(n - 1, 1)
            self.battery(a[0] + (b[0]-a[0])*t, a[1] + (b[1]-a[1])*t + math.sin(t*math.pi)*h, a[2] + (b[2]-a[2])*t)

    def battery_ring(self, c, r, n, y=0.0):
        for i in range(n):
            a = math.tau * i / n
            self.battery(c[0] + math.cos(a)*r, c[1] + y, c[2] + math.sin(a)*r)

    def guide(self, x, y, z):
        self.nodes.append('[node name="%s" type="Marker3D" parent="Guide" groups=["piril_point"]]\ntransform = %s\n' % (self._name("Pirilnokta"), tf(x, y, z)))

    def label(self, x, y, z, text, size=56):
        self.nodes.append('[node name="%s" type="Label3D" parent="Labels"]\ntransform = %s\nbillboard = 1\nfont_size = %d\noutline_size = 16\noutline_modulate = Color(0.15, 0.2, 0.35, 1)\ntext = "%s"\n' % (self._name("Yazi"), tf(x, y, z), size, text))

    # ---- Süsler ----
    def deco(self, kind, x, y, z, s=1.0, ry=None, parent="Decor", collide=None):
        if self.use_kit:
            kind = KIND_ALIAS.get(kind, kind)
            if self.area_id.startswith("ch3"):
                kind = {"k_tree": "k_tree_snow", "k_pine": "k_pine_snow"}.get(kind, kind)
        file, base, yoff = DECOR[kind]
        if file.startswith("kenney:"):
            file = file[7:]
            e = self._ext("PackedScene", "res://assets/models/kenney/platformer/%s.glb" % file)
            file = "K" + file.replace("-", "_").title().replace("_", "")   # düğüm adı: KTreePine
        else:
            e = self._ext("PackedScene", "res://assets/models/quaternius/platformer/%s.gltf" % file)
        if ry is None:
            ry = random.uniform(0, math.tau)
        sc = base * s
        name = self._name(file)
        if collide:
            self.nodes.append('[node name="%s" type="StaticBody3D" parent="%s"]\ntransform = %s\n' % (name, parent, tf(x, y, z, 0, ry)))
            self.nodes.append('[node name="Model" parent="%s/%s" instance=ExtResource("%s")]\ntransform = %s\n' % (parent, name, e, tf(0, yoff*sc, 0, 0, 0, sc)))
            shape, off = collide
            self.nodes.append('[node name="Shape" type="CollisionShape3D" parent="%s/%s"]\ntransform = %s\nshape = SubResource("%s")\n' % (parent, name, tf(0, off, 0), shape))
        else:
            self.nodes.append('[node name="%s" parent="%s" instance=ExtResource("%s")]\ntransform = %s\n' % (name, parent, e, tf(x, y + yoff*sc, z, 0, ry, sc)))

    def tree(self, x, y, z, s=1.0, fruit=None):
        alt = fruit if fruit is not None else random.random() < 0.4
        snow = self.area_id.startswith("ch3")
        kind = ("k_pine_snow" if alt else "k_tree_snow") if snow else ("k_pine" if alt else "k_tree")
        self.deco(kind, x, y, z, s, collide=("trunk", 1.2))

    def rock(self, x, y, z, s=1.0):
        self.deco(random.choice(["k_rocks", "k_rocks"]), x, y, z, s, collide=("rockshape", 0.35*s))

    def bush(self, x, y, z, s=1.0):
        self.deco(random.choice(["k_flowers_tall", "k_mushrooms"]), x, y, z, s)

    def grass_patch(self, x0, x1, z0, z1, y, n, avoid=()):
        k = 0; tries = 0
        while k < n and tries < 400:
            tries += 1
            x = random.uniform(x0, x1); z = random.uniform(z0, z1)
            if any(a[0] <= x <= a[1] and a[2] <= z <= a[3] for a in avoid):
                continue
            self.deco(random.choice(["k_grass", "k_flowers", "k_plant"]), x, y, z, random.uniform(0.9, 1.3))
            k += 1

    def clouds(self, n=20, xr=(-80, 80), zr=(-160, 60), avoid=(-30, 30, -140, 30), low=(-6, -3), high=(10, 22)):
        k = 0
        while k < n:
            x = random.uniform(*xr); z = random.uniform(*zr)
            if avoid[0] < x < avoid[1] and avoid[2] < z < avoid[3]:
                continue
            y = random.choice([random.uniform(*low), random.uniform(*high)])
            self.deco(random.choice(["cloud", "cloud2", "cloud3"]), x, y, z, random.uniform(0.7, 1.3), parent="Clouds")
            k += 1

    def landmarks(self, items, margin=16.0, base=None, drop=4.0):
        """Uzak manzara simgeleri (Tripo modelleri, assets/models/tripo/...): oyun alanının iki yanına,
        yol boyunca sırayla sol/sağ dizilir; çarpışmasız. items: [(yol, yükseklik_m), ...].
        Yerleri yazarken bütün zeminlerden hesaplanır (betiğin neresinde çağrıldığı fark etmez).
        base: simgelerin taban yüksekliği (yoksa en alçak zeminin `drop` m altı)."""
        self.landmark_req = (items, margin, base, drop)

    def _place_landmarks(self):
        if not self.landmark_req or not self.grounds:
            return
        items, margin, base, drop = self.landmark_req
        xmin = min(g[0] - g[2] / 2 for g in self.grounds); xmax = max(g[0] + g[2] / 2 for g in self.grounds)
        zmin = min(g[1] - g[3] / 2 for g in self.grounds); zmax = max(g[1] + g[3] / 2 for g in self.grounds)
        if base is None:
            base = min(g[4] for g in self.grounds) - drop
        n = len(items)
        for i, (path, height) in enumerate(items):
            lo, hi = glb_bounds(path)
            nh = hi[1] - lo[1]
            sc = height / nh
            w = max(hi[0] - lo[0], hi[2] - lo[2]) * sc
            z = zmax - (i + 0.5) / n * (zmax - zmin)
            left = i % 2 == 0
            x = (xmin - margin - w / 2) if left else (xmax + margin + w / 2)
            # Tripo modellerinin önü +X: soldakiler yola (+X), sağdakiler -X'e baksın
            self.model(path, x, base - lo[1] * sc, z, 0.0 if left else math.pi, sc, solid=False)

    # ---- Yazma ----
    def write(self):
        self._place_landmarks()
        S = SKIES[self.sky]
        ext_lines = ['[ext_resource type="Script" path="%s" id="area"]' % self.root_script,
                     '[ext_resource type="PackedScene" path="res://scenes/common/game_rig.tscn" id="rig"]',
                     '[ext_resource type="Shader" path="res://assets/shaders/toon_terrain.gdshader" id="sh"]',
                     '[ext_resource type="Shader" path="res://assets/shaders/water.gdshader" id="water"]']
        if self.music:
            ext_lines.append('[ext_resource type="AudioStream" path="%s" id="music"]' % self.music)
        for path, (kind, eid) in self.ext.items():
            ext_lines.append('[ext_resource type="%s" path="%s" id="%s"]' % (kind, path, eid))
        c3 = lambda c: "Color(%.3f, %.3f, %.3f, 1)" % c
        subs = []
        for k in sorted(self.used_themes):
            t1, t2, a, b = THEMES[k]
            extra = ""
            if self.use_kit and k in THEME_TEX:
                side, top = THEME_TEX[k]
                for kind, name in (("side", side), ("top", top)):
                    if name:
                        tid = "tex_" + name.replace("-", "_")
                        line = '[ext_resource type="Texture2D" path="%s%s.png" id="%s"]' % (TEX_DIR, name, tid)
                        if line not in ext_lines:
                            ext_lines.append(line)
                        extra += 'shader_parameter/use_%s_tex = true\nshader_parameter/%s_tex = ExtResource("%s")\n' % (kind, kind, tid)
            if k in TEX_GAIN:
                extra += 'shader_parameter/tex_gain = %.2f\n' % TEX_GAIN[k]
            if k in STRATA:
                extra += 'shader_parameter/strata = true\n'
                for nm, c in zip("abcd", STRATA[k] or ()):
                    extra += 'shader_parameter/strata_%s = %s\n' % (nm, c3(c))
            subs.append('[sub_resource type="ShaderMaterial" id="m_%s"]\nrender_priority = 0\nshader = ExtResource("sh")\nshader_parameter/top_color = %s\nshader_parameter/top_color2 = %s\nshader_parameter/side_a = %s\nshader_parameter/side_b = %s\n%s' % (k, c3(t1), c3(t2), c3(a), c3(b), extra))
        subs.append('''[sub_resource type="CylinderShape3D" id="trunk"]
height = 2.4
radius = 0.35

[sub_resource type="SphereShape3D" id="rockshape"]
radius = 0.45

[sub_resource type="ShaderMaterial" id="water_mat"]
render_priority = 0
shader = ExtResource("water")

[sub_resource type="PlaneMesh" id="water_mesh"]
material = SubResource("water_mat")
size = Vector2(500, 500)
subdivide_width = 60
subdivide_depth = 60

[sub_resource type="ProceduralSkyMaterial" id="sky_mat"]
sky_top_color = %s
sky_horizon_color = %s
sky_curve = 0.12
ground_bottom_color = %s
ground_horizon_color = %s
sun_angle_max = 20.0

[sub_resource type="Sky" id="sky"]
sky_material = SubResource("sky_mat")

[sub_resource type="Environment" id="env"]
background_mode = 2
sky = SubResource("sky")
ambient_light_source = 3
ambient_light_color = Color(1, 1, 1, 1)
ambient_light_sky_contribution = 0.6
ambient_light_energy = %.3f
tonemap_mode = 2
tonemap_white = 6.0
glow_enabled = true
glow_intensity = 0.4
glow_bloom = 0.05
fog_enabled = true
fog_light_color = %s
fog_density = %.4f
fog_sky_affect = 0.0
adjustment_enabled = true
adjustment_saturation = 1.12
''' % (c3(S["top"]), c3(S["hor"]), c3(S.get("ground", (0.2, 0.45, 0.75))), c3(S["hor"]), S["amb"], c3(S["fog"]), S["fog_d"]))
        props = ['area_id = "%s"' % self.area_id, 'title = "%s"' % self.title, "kill_height = %s" % fmt(self.kill)]
        if getattr(self, "_turns", None):
            props.append("metadata/turns = [%s]" % ", ".join("Vector3(%s, %s, %s)" % (fmt(t[0]), fmt(t[1]), fmt(t[2])) for t in self._turns))
        if self.safe:
            props.append("safe = true")
        if self.start_ability:
            props.append('start_ability = "%s"' % self.start_ability)
        if self.music:
            props.append('music = ExtResource("music")')
        for k, v in self.extra_props.items():
            props.append("%s = %s" % (k, fmt(v)))
        root = ['[node name="%s" type="Node3D"]\nscript = ExtResource("area")\n%s\n' % (self.area_id, "\n".join(props)),
                '[node name="WorldEnvironment" type="WorldEnvironment" parent="."]\nenvironment = SubResource("env")\n',
                '[node name="Sun" type="DirectionalLight3D" parent="."]\ntransform = %s\nlight_color = %s\nlight_energy = %.2f\nshadow_enabled = true\nshadow_blur = 1.5\ndirectional_shadow_mode = 0\ndirectional_shadow_max_distance = 45.0\n'
                % (tf(0, 10, 0, math.radians(S["sun_rx"]), math.radians(S["sun_ry"])), c3(S["sun"]), S["sun_e"])]
        if self.water is not None:
            root.append('[node name="Sea" type="MeshInstance3D" parent="."]\ntransform = %s\nmesh = SubResource("water_mesh")\ncast_shadow = 0\n' % tf(0, self.water, -40))
        if self.rig:
            root.append('[node name="GameRig" parent="." instance=ExtResource("rig")]\n')
        for g in self.groups:
            root.append('[node name="%s" type="Node3D" parent="."]\n' % g)
        if self.kit_items:
            ext_lines.append('[ext_resource type="Script" path="res://scripts/level/kit_batch.gd" id="kitb"]')
            arr = ", ".join('"%s", %s' % (p, t) for p, t in self.kit_items)
            self.nodes.append('[node name="KitBatch" type="Node3D" parent="."]\nscript = ExtResource("kitb")\nitems = [%s]\n' % arr)
        subs += self.extra_subs
        txt = "[gd_scene format=3]\n\n" + "\n".join(ext_lines) + "\n\n" + "\n".join(subs) + "\n" + "\n".join(root) + "\n" + "\n".join(self.nodes)
        path = os.path.join(ROOT, self.out)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(txt)
        print("yazıldı:", self.out, "düğüm:", len(self.nodes))

    def start(self, x, y, z, ry=0.0):
        self.nodes.append('[node name="Start" type="Marker3D" parent="."]\ntransform = %s\n' % tf(x, y, z, 0, ry))
        # Başlangıçta yön tabelası (Tripo): adı olan dış mekân alanlarında, Bip'in soluna, kameraya dönük
        if self.title and self.sky != "indoor" and self.use_kit:
            path = "tripo/decor/signpost.glb"
            lo, hi = glb_bounds(path)
            sc = 1.6 / (hi[1] - lo[1])
            self.model(path, x - 2.6, y - lo[1] * sc, z - 1.2, math.pi / 2 + 0.35, sc, solid=False)
