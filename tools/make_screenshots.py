#!/usr/bin/env python3
"""
Generate App Store screenshot frames for mrkd.
Place your raw simulator screenshots in a folder called 'raw_screenshots/' on Desktop.
Name them: 1_map.png, 2_add.png, 3_pins.png, 4_list.png, 5_search.png
Output goes to Desktop/mrkd_appstore/
"""

from PIL import Image, ImageDraw, ImageFont
import os

# App Store 6.9" (iPhone 16 Pro Max): 1320 x 2868
WIDTH = 1320
HEIGHT = 2868
CORNER = 80

# Caption area at top
CAPTION_HEIGHT = 480
PHONE_MARGIN = 40
PHONE_CORNER = 60

BG_COLOR = (17, 17, 17)
TEXT_COLOR = (255, 255, 255)

captions = {
    "1_map": "mark where\nyou've been.",
    "2_add": "drop a mark\nanywhere.",
    "3_pins": "your marks.\nyour map.",
    "4_list": "everything you've\ndone, wanted,\nand got.",
    "5_search": "find any mark,\nanytime.",
    "6_want": "track what\nyou want.",
    "7_got": "finally got it?\nmark that too.",
}

def round_corners(img, radius):
    mask = Image.new("L", img.size, 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle([0, 0, img.size[0], img.size[1]], radius, fill=255)
    img.putalpha(mask)
    return img

def make_frame(screenshot_path, caption, output_path):
    # Create canvas
    canvas = Image.new("RGBA", (WIDTH, HEIGHT), BG_COLOR)
    draw = ImageDraw.Draw(canvas)

    # Try to load VT323, fall back to system monospace
    font_size = 88
    try:
        font = ImageFont.truetype("/Users/mk/Desktop/mrkd/mrkd/Fonts/VT323-Regular.ttf", font_size)
    except:
        try:
            font = ImageFont.truetype("/System/Library/Fonts/Courier.dfont", font_size)
        except:
            font = ImageFont.load_default()

    # Draw caption centered in top area
    lines = caption.split("\n")
    line_height = font_size + 12
    total_text_height = len(lines) * line_height
    y_start = (CAPTION_HEIGHT - total_text_height) // 2 + 40

    for i, line in enumerate(lines):
        bbox = draw.textbbox((0, 0), line, font=font)
        text_width = bbox[2] - bbox[0]
        x = (WIDTH - text_width) // 2
        draw.text((x, y_start + i * line_height), line, fill=TEXT_COLOR, font=font)

    # Load and place screenshot
    if os.path.exists(screenshot_path):
        screenshot = Image.open(screenshot_path).convert("RGBA")

        # Scale to fit within the frame
        available_width = WIDTH - (PHONE_MARGIN * 2)
        available_height = HEIGHT - CAPTION_HEIGHT - (PHONE_MARGIN * 2)

        ratio = min(available_width / screenshot.width, available_height / screenshot.height)
        new_w = int(screenshot.width * ratio)
        new_h = int(screenshot.height * ratio)
        screenshot = screenshot.resize((new_w, new_h), Image.LANCZOS)

        # Round corners
        screenshot = round_corners(screenshot, PHONE_CORNER)

        # Center horizontally, place below caption
        x = (WIDTH - new_w) // 2
        y = CAPTION_HEIGHT + PHONE_MARGIN
        canvas.paste(screenshot, (x, y), screenshot)

    # Save as PNG (App Store requires PNG or JPEG)
    canvas = canvas.convert("RGB")
    canvas.save(output_path, "PNG", quality=100)
    print(f"  ✓ {output_path}")

IPAD_WIDTH = 2048
IPAD_HEIGHT = 2732
IPAD_CAPTION_HEIGHT = 400
IPAD_PHONE_MARGIN = 60
IPAD_PHONE_CORNER = 40

def make_ipad_frame(screenshot_path, caption, output_path):
    canvas = Image.new("RGBA", (IPAD_WIDTH, IPAD_HEIGHT), BG_COLOR)
    draw = ImageDraw.Draw(canvas)

    font_size = 96
    try:
        font = ImageFont.truetype("/Users/mk/Desktop/mrkd/mrkd/Fonts/VT323-Regular.ttf", font_size)
    except:
        try:
            font = ImageFont.truetype("/System/Library/Fonts/Courier.dfont", font_size)
        except:
            font = ImageFont.load_default()

    lines = caption.split("\n")
    line_height = font_size + 12
    total_text_height = len(lines) * line_height
    y_start = (IPAD_CAPTION_HEIGHT - total_text_height) // 2 + 40

    for i, line in enumerate(lines):
        bbox = draw.textbbox((0, 0), line, font=font)
        text_width = bbox[2] - bbox[0]
        x = (IPAD_WIDTH - text_width) // 2
        draw.text((x, y_start + i * line_height), line, fill=TEXT_COLOR, font=font)

    if os.path.exists(screenshot_path):
        screenshot = Image.open(screenshot_path).convert("RGBA")

        available_width = IPAD_WIDTH - (IPAD_PHONE_MARGIN * 2)
        available_height = IPAD_HEIGHT - IPAD_CAPTION_HEIGHT - (IPAD_PHONE_MARGIN * 2)

        ratio = min(available_width / screenshot.width, available_height / screenshot.height)
        new_w = int(screenshot.width * ratio)
        new_h = int(screenshot.height * ratio)
        screenshot = screenshot.resize((new_w, new_h), Image.LANCZOS)

        screenshot = round_corners(screenshot, IPAD_PHONE_CORNER)

        x = (IPAD_WIDTH - new_w) // 2
        y = IPAD_CAPTION_HEIGHT + IPAD_PHONE_MARGIN
        canvas.paste(screenshot, (x, y), screenshot)

    canvas = canvas.convert("RGB")
    canvas.save(output_path, "PNG", quality=100)
    print(f"  ✓ {output_path}")

def main():
    raw_dir = os.path.expanduser("~/Desktop/raw_screenshots")
    out_dir = os.path.expanduser("~/Desktop/mrkd_appstore")
    os.makedirs(out_dir, exist_ok=True)

    if not os.path.exists(raw_dir):
        os.makedirs(raw_dir, exist_ok=True)
        print(f"Created {raw_dir}/")
        print("Put your screenshots there named: 1_map.png, 2_add.png, 3_pins.png, 4_list.png, 5_search.png, 6_want.png, 7_got.png")
        print("Then run this script again.")
        return

    print("Generating iPhone App Store screenshots...")
    for name, caption in captions.items():
        screenshot_path = os.path.join(raw_dir, f"{name}.png")
        output_path = os.path.join(out_dir, f"mrkd_{name}.png")
        make_frame(screenshot_path, caption, output_path)

    print(f"  Resolution: {WIDTH}x{HEIGHT} (iPhone 16 Pro Max 6.9\")")

    print("\nGenerating iPad App Store screenshots...")
    for name, caption in captions.items():
        screenshot_path = os.path.join(raw_dir, f"{name}.png")
        output_path = os.path.join(out_dir, f"mrkd_ipad_{name}.png")
        make_ipad_frame(screenshot_path, caption, output_path)

    print(f"  Resolution: {IPAD_WIDTH}x{IPAD_HEIGHT} (iPad Pro 12.9\")")
    print(f"\nDone! Screenshots saved to {out_dir}/")

if __name__ == "__main__":
    main()
