import os
import sys
import numpy as np
from PIL import Image
from rembg import remove

def process_image(input_path, output_path):
    print(f"Processing {input_path} -> {output_path}")
    try:
        input_img = Image.open(input_path).convert("RGBA")
        output_img = remove(input_img)
        np_img = np.array(output_img)
        alpha = np_img[:, :, 3]
        coords = np.argwhere(alpha > 10)
        
        if coords.size == 0:
            print(f"  Warning: No foreground found in {input_path}")
            return
            
        y_min, x_min = coords.min(axis=0)
        y_max, x_max = coords.max(axis=0)
        cropped_img = output_img.crop((x_min, y_min, x_max + 1, y_max + 1))
        
        crop_width, crop_height = cropped_img.size
        pad_x = int(crop_width * 0.05)
        pad_y = int(crop_height * 0.05)
        
        new_width = crop_width + 2 * pad_x
        new_height = crop_height + 2 * pad_y
        
        final_img = Image.new("RGBA", (new_width, new_height), (0, 0, 0, 0))
        final_img.paste(cropped_img, (pad_x, pad_y))
        
        os.makedirs(os.path.dirname(output_path), exist_ok=True)
        final_img.save(output_path, "PNG")
        print(f"  Saved to {output_path}")
    except Exception as e:
        print(f"  Error processing {input_path}: {e}")

assets_dir = 'assets/mascots/'
output_dir = 'assets/mascots/processed/'

for root, _, files in os.walk(assets_dir):
    if "processed" in root or "Avatars" in root:
        continue
    for f in files:
        if f.lower().endswith('.png'):
            input_path = os.path.join(root, f)
            # e.g., root is "assets/mascots/donkey" -> relative is "donkey"
            rel_dir = os.path.relpath(root, assets_dir)
            output_path = os.path.join(output_dir, rel_dir, f)
            
            if os.path.exists(output_path):
                print(f"Skipping {input_path}, {output_path} already exists.")
                continue
            process_image(input_path, output_path)

print("Done processing assets.")
