from PIL import Image
import numpy as np

img = Image.open('/Users/ahmet/.gemini/antigravity/brain/392e3db9-c7ca-448a-b0d3-125466573312/half_body_streamer_1777108942556.png').convert('RGBA')
data = np.array(img)

# The background is bright green. Let's find green pixels.
r, g, b, a = data[:, :, 0], data[:, :, 1], data[:, :, 2], data[:, :, 3]

# A pixel is green if G is much higher than R and B.
mask = (g > 200) & (r < 100) & (b < 100)

data[mask, 3] = 0

Image.fromarray(data).save('/Users/ahmet/Desktop/flutter/Simulator/simulator_yayin/assets/streamer.png')
print("Green removed!")
