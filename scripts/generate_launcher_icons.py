import os
from PIL import Image

def generate_icons(source_path):
    if not os.path.exists(source_path):
        print(f"Source file not found: {source_path}")
        return

    base_dir = r"c:\Users\micha\Desktop\Flutter Apps\NutriVision"
    res_dir = os.path.join(base_dir, "android", "app", "src", "main", "res")

    targets = {
        os.path.join(res_dir, "mipmap-mdpi", "ic_launcher.png"): (48, 48),
        os.path.join(res_dir, "mipmap-hdpi", "ic_launcher.png"): (72, 72),
        os.path.join(res_dir, "mipmap-xhdpi", "ic_launcher.png"): (96, 96),
        os.path.join(res_dir, "mipmap-xxhdpi", "ic_launcher.png"): (144, 144),
        os.path.join(res_dir, "mipmap-xxxhdpi", "ic_launcher.png"): (192, 192),
        os.path.join(base_dir, "assets", "icon", "app_icon_512.png"): (512, 512),
    }

    img = Image.open(source_path).convert("RGBA")

    for dest_path, size in targets.items():
        os.makedirs(os.path.dirname(dest_path), exist_ok=True)
        resized = img.resize(size, Image.Resampling.LANCZOS)
        resized.save(dest_path, "PNG")
        print(f"Generated: {dest_path} ({size[0]}x{size[1]})")

if __name__ == "__main__":
    src = r"c:\Users\micha\Desktop\Flutter Apps\NutriVision\assets\icon\app_icon.png"
    generate_icons(src)
