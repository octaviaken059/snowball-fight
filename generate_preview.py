from PIL import Image, ImageDraw, ImageFont
import os

# 创建画布
width, height = 1200, 800
img = Image.new('RGB', (width, height), color='#1e3c72')
draw = ImageDraw.Draw(img)

# 绘制渐变背景
for y in range(height):
    r = int(30 + (42-30) * y / height)
    g = int(60 + (82-60) * y / height)
    b = int(114 + (152-114) * y / height)
    draw.line([(0, y), (width, y)], fill=(r, g, b))

# 尝试加载字体
try:
    title_font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 42)
    normal_font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 20)
    small_font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 16)
except:
    title_font = ImageFont.load_default()
    normal_font = ImageFont.load_default()
    small_font = ImageFont.load_default()

# 标题
draw.text((width//2, 30), "Snowball Fight - Winter Game", fill='white', font=title_font, anchor='mt')

# 游戏画面区域 (左侧)
game_x, game_y = 40, 100
game_w, game_h = 800, 600

# 游戏背景 - 天空渐变
for y in range(game_h):
    if y < game_h // 2:
        r, g, b = 135, 206, 235  # 天蓝
    else:
        ratio = (y - game_h // 2) / (game_h // 2)
        r = int(255 * ratio + 135 * (1 - ratio))
        g = int(255 * ratio + 206 * (1 - ratio))
        b = int(255 * ratio + 235 * (1 - ratio))
    draw.line([(game_x, game_y + y), (game_x + game_w, game_y + y)], fill=(r, g, b))

# 雪地
snow_y = game_y + game_h // 2
draw.rectangle([game_x, snow_y, game_x + game_w, game_y + game_h], fill=(240, 248, 255))

# 雪坡
draw.pieslice([game_x, snow_y - 50, game_x + game_w, snow_y + 100], 0, 180, fill=(255, 255, 255))

# 绘制雪人玩家 (左下角)
player_x, player_y = game_x + 100, snow_y + 50
# 身体
draw.ellipse([player_x - 25, player_y - 25, player_x + 25, player_y + 25], fill=(255, 255, 255), outline=(200, 200, 200))
# 头
draw.ellipse([player_x - 18, player_y - 53, player_x + 18, player_y - 17], fill=(255, 255, 255), outline=(200, 200, 200))
# 眼睛
draw.ellipse([player_x - 12, player_y - 45, player_x - 6, player_y - 39], fill=(0, 0, 0))
draw.ellipse([player_x + 6, player_y - 45, player_x + 12, player_y - 39], fill=(0, 0, 0))
# 鼻子 (胡萝卜)
draw.polygon([(player_x, player_y - 42), (player_x + 15, player_y - 38), (player_x, player_y - 34)], fill=(255, 102, 0))
# 帽子
draw.rectangle([player_x - 15, player_y - 70, player_x + 15, player_y - 55], fill=(51, 51, 51))
draw.rectangle([player_x - 10, player_y - 90, player_x + 10, player_y - 70], fill=(51, 51, 51))
# 围巾
draw.rectangle([player_x - 20, player_y - 30, player_x + 20, player_y - 22], fill=(255, 0, 0))

# 绘制敌人 (右侧)
enemy_x, enemy_y = game_x + 600, snow_y + 30
# 身体
draw.ellipse([enemy_x - 20, enemy_y - 20, enemy_x + 20, enemy_y + 20], fill=(139, 69, 19))
# 头
draw.ellipse([enemy_x - 15, enemy_y - 45, enemy_x + 15, enemy_y - 15], fill=(222, 184, 135))
# 愤怒的眼睛
draw.ellipse([enemy_x - 10, enemy_y - 40, enemy_x - 5, enemy_y - 35], fill=(255, 0, 0))
draw.ellipse([enemy_x + 5, enemy_y - 40, enemy_x + 10, enemy_y - 35], fill=(255, 0, 0))

# 雪球
draw.ellipse([player_x + 50, player_y - 30, player_x + 66, player_y - 14], fill=(255, 255, 255), outline=(200, 200, 200))

# 道具图标 (使用颜色块代替emoji)
powerups = [
    (game_x + 300, snow_y - 100, (255, 215, 0), "Rapid"),    # 黄色 - 快速
    (game_x + 400, snow_y - 80, (255, 69, 0), "Explosive"),  # 红色 - 爆炸
    (game_x + 500, snow_y - 120, (220, 20, 60), "Heal")      # 深红 - 恢复
]
for px, py, color, name in powerups:
    draw.ellipse([px-15, py-15, px+15, py+15], fill=color, outline=(255, 255, 255))
    draw.text((px, py+25), name, fill=(255, 255, 255), font=small_font, anchor='mt')

# UI元素
draw.text((game_x + 20, game_y + 20), "Score: 1280", fill=(0, 0, 0), font=small_font)
draw.text((game_x + 20, game_y + 45), "High: 2560", fill=(0, 0, 0), font=small_font)
draw.text((game_x + game_w - 150, game_y + 20), "Wave: 5", fill=(0, 0, 0), font=small_font)
draw.text((game_x + game_w - 100, game_y + 45), "Lives: 3", fill=(0, 0, 0), font=small_font)
draw.text((game_x + game_w//2, game_y + 100), "8 COMBO!", fill=(255, 102, 0), font=normal_font, anchor='mt')

# 游戏边框
draw.rectangle([game_x - 5, game_y - 5, game_x + game_w + 5, game_y + game_h + 5], outline=(255, 255, 255), width=3)

# 右侧功能列表
feature_x = game_x + game_w + 40
features = [
    ("CORE GAMEPLAY", "Throw snowballs to defeat enemies!"),
    ("COMBO SYSTEM", "Consecutive hits for bonus points"),
    ("POWER-UPS", "Rapid | Explosive | Health"),
    ("AUDIO SYSTEM", "BGM + Full sound effects"),
    ("MOBILE SUPPORT", "Touch controls included"),
]

y_offset = 120
for title, desc in features:
    # 功能卡片背景
    draw.rounded_rectangle([feature_x, y_offset, feature_x + 300, y_offset + 70], radius=10, fill=(50, 50, 80))
    draw.text((feature_x + 15, y_offset + 10), title, fill=(255, 215, 0), font=small_font)
    draw.text((feature_x + 15, y_offset + 35), desc, fill=(255, 255, 255), font=small_font)
    y_offset += 85

# 底部控制说明
control_y = height - 100
draw.rounded_rectangle([40, control_y, 350, control_y + 80], radius=10, fill=(30, 30, 50))
draw.text((50, control_y + 10), "KEYBOARD", fill=(135, 206, 235), font=small_font)
draw.text((50, control_y + 35), "Arrows: Move | Space: Shoot", fill=(255, 255, 255), font=small_font)
draw.text((50, control_y + 55), "P: Pause", fill=(255, 255, 255), font=small_font)

draw.rounded_rectangle([380, control_y, 700, control_y + 80], radius=10, fill=(30, 30, 50))
draw.text((390, control_y + 10), "TOUCH", fill=(135, 206, 235), font=small_font)
draw.text((390, control_y + 35), "Left: Move | Right: Shoot", fill=(255, 255, 255), font=small_font)

draw.rounded_rectangle([730, control_y, 1050, control_y + 80], radius=10, fill=(30, 30, 50))
draw.text((740, control_y + 10), "FEATURES", fill=(135, 206, 235), font=small_font)
draw.text((740, control_y + 35), "Particles | Save Progress", fill=(255, 255, 255), font=small_font)
draw.text((740, control_y + 55), "Infinite Waves | Difficulty+", fill=(255, 255, 255), font=small_font)

# 保存图片
img.save('preview-final.png')
print("Preview generated: preview-final.png (1200x800)")
print(f"File size: {os.path.getsize('preview-final.png') / 1024:.1f} KB")