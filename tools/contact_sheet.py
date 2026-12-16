import os
from PIL import Image

ROOT = "/home/sobhan0/Projects/gravebound"
ASSETS = os.path.join(ROOT, "assets")
names = [
    "lich.png", "enemy_husk.png", "enemy_shambler.png", "enemy_warden.png",
    "enemy_stalker.png", "enemy_leech.png", "enemy_reaver.png",
    "minion_skeleton.png", "minion_archer.png",
    "boss_warden.png", "boss_sovereign.png",
    "bolt.png", "orb.png", "arrow.png", "soul.png", "torch.png",
    "door_closed.png", "door_open.png", "pillar.png", "tombstone.png",
    "icon_bolt.png", "icon_drain.png", "icon_raise.png", "icon_dash.png",
    "icon_heart.png", "icon_soul.png", "icon_essence.png", "emblem.png",
]
cell = 110
cols = 7
rows = (len(names) + cols - 1) // cols
sheet = Image.new("RGBA", (cols * cell, rows * cell), (24, 18, 36, 255))
for i, name in enumerate(names):
    img = Image.open(os.path.join(ASSETS, name)).convert("RGBA")
    scale = 2
    img = img.resize((img.width * scale, img.height * scale), Image.NEAREST)
    if img.width > cell - 8 or img.height > cell - 8:
        img = img.resize((min(img.width, cell - 8), min(img.height, cell - 8)), Image.NEAREST)
    x = (i % cols) * cell + (cell - img.width) // 2
    y = (i // cols) * cell + (cell - img.height) // 2
    sheet.alpha_composite(img, (x, y))
out = "/home/sobhan0/.hermes/cache/scratch/gravebound_contact.png"
sheet.save(out)
print("sheet", out, sheet.size)
