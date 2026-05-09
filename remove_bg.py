from PIL import Image
import numpy as np

img = Image.open('assets/streamer.png').convert('RGBA')
data = np.array(img)

# Checkerboard colors are usually exact hex values, but let's just make pure white and light greys transparent if they are on the edges.
# Actually, since it's a solid checkerboard, we can just find pixels that are exactly [255, 255, 255] or [230, 230, 230] (or similar)
# Let's check the top-left pixel color.
r, g, b, a = data[0, 0]
print(f"Top-left color: {r}, {g}, {b}")

