import os
from PIL import Image

assets_dir = '/home/aarush/Myoffice/donkey/assets/mascots'
for root, _, files in os.walk(assets_dir):
    for f in files:
        if f.endswith('.png'):
            path = os.path.join(root, f)
            try:
                with Image.open(path) as img:
                    width, height = img.size
                    mode = img.mode
                    # Check corner pixels
                    corners = [
                        img.getpixel((0, 0)),
                        img.getpixel((width - 1, 0)),
                        img.getpixel((0, height - 1)),
                        img.getpixel((width - 1, height - 1))
                    ]
                    print(f"{f}: {width}x{height} {mode} corners: {corners}")
            except Exception as e:
                print(f"Error reading {f}: {e}")
            break # Just check a few
    break
