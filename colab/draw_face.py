"""Hand-painted face for the adventurer, drawn in the coordinates of the bare model:
1000 px = 0.12 of body height, centred on x = face middle, height fraction 0.90."""
from PIL import Image, ImageDraw
K = 2
im = Image.new("RGB", (1000 * K, 1000 * K), "#dd9e78")
d = ImageDraw.Draw(im)
s = lambda pts: [(x * K, y * K) for x, y in pts]
box = lambda a, b, c, e: [a * K, b * K, c * K, e * K]
for cx, m in ((320, 1), (692, -1)):        # m mirrors the right eye
    X = lambda dx: cx + m * dx
    d.polygon(s([(X(-88), 522), (X(-60), 488), (X(0), 476), (X(55), 484), (X(84), 512), (X(52), 556), (X(-10), 566), (X(-62), 552)]), fill="#f6efe9")
    d.ellipse(box(cx - 42, 478, cx + 42, 566), fill="#7a3b20")
    d.ellipse(box(cx - 30, 488, cx + 30, 552), fill="#56260f")
    d.ellipse(box(cx - 16, 500, cx + 16, 536), fill="#170c08")
    d.ellipse(box(cx - 24, 490, cx - 6, 508), fill="#ffffff")
    d.line(s([(X(-100), 516), (X(-62), 482), (X(0), 470), (X(58), 479), (X(90), 510)]), fill="#1d0f0d", width=17 * K, joint="curve")
    d.line(s([(X(-56), 558), (X(0), 569), (X(52), 559)]), fill="#7a4a38", width=5 * K, joint="curve")
    d.polygon(s([(X(-112), 432), (X(-40), 412), (X(88), 452), (X(84), 470), (X(-44), 438), (X(-108), 448)]), fill="#241412")
d.polygon(s([(505, 655), (532, 690), (500, 697), (512, 688)]), fill="#c07e5c")
d.line(s([(438, 790), (478, 784), (510, 789), (542, 784), (580, 790)]), fill="#7d3830", width=10 * K, joint="curve")
d.polygon(s([(462, 800), (510, 797), (558, 800), (535, 822), (485, 822)]), fill="#c9776a")
im.resize((1000, 1000), Image.LANCZOS).save("outputs/adventurer_face.png")
