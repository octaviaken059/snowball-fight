#!/bin/bash
# 游戏预览图自动生成脚本
# 使用Canvas或浏览器截图生成CodeCanyon/Gumroad所需的预览图

echo "🎨 游戏预览图生成器"
echo "===================="
echo ""

GAME_DIR="$HOME/.openclaw/workspace/games/snowball-fight"
OUTPUT_DIR="$GAME_DIR/screenshots"

# 创建输出目录
mkdir -p "$OUTPUT_DIR"

echo "📁 输出目录: $OUTPUT_DIR"
echo ""

# 检查是否安装了必要的工具
if ! command -v node &> /dev/null; then
    echo "⚠️  Node.js 未安装"
    echo "💡  安装命令: brew install node"
    exit 1
fi

echo "✅ Node.js 已安装"
echo ""

# 创建截图脚本
cat > "$OUTPUT_DIR/take-screenshot.js" << 'JSCODE'
const puppeteer = require('puppeteer');
const path = require('path');

(async () => {
    const browser = await puppeteer.launch();
    const page = await browser.newPage();
    
    // 设置视口大小 (CodeCanyon推荐: 590x300, Gumroad推荐: 1280x720)
    await page.setViewport({ width: 800, height: 600 });
    
    // 加载游戏页面
    const gamePath = path.resolve(__dirname, '../index.html');
    await page.goto('file://' + gamePath);
    
    // 等待游戏加载
    await page.waitForTimeout(2000);
    
    // 截图1: 开始界面
    await page.screenshot({ 
        path: path.resolve(__dirname, '01-start-screen.png'),
        clip: { x: 100, y: 50, width: 590, height: 300 }
    });
    console.log('✅ 截图1: 开始界面');
    
    // 点击开始按钮
    await page.click('canvas');
    await page.waitForTimeout(500);
    
    // 等待游戏进行
    await page.waitForTimeout(2000);
    
    // 截图2: 游戏进行中
    await page.screenshot({ 
        path: path.resolve(__dirname, '02-gameplay.png'),
        clip: { x: 100, y: 50, width: 590, height: 300 }
    });
    console.log('✅ 截图2: 游戏进行中');
    
    // 截图3: 移动端展示 (Gumroad)
    await page.setViewport({ width: 375, height: 667 });
    await page.waitForTimeout(1000);
    await page.screenshot({ 
        path: path.resolve(__dirname, '03-mobile.png')
    });
    console.log('✅ 截图3: 移动端展示');
    
    await browser.close();
    console.log('');
    console.log('🎉 所有截图已生成!');
    console.log('📁 位置: ' + __dirname);
})();
JSCODE

echo "📝 截图脚本已创建: $OUTPUT_DIR/take-screenshot.js"
echo ""
echo "💡 使用方法:"
echo "   cd $OUTPUT_DIR"
echo "   npm install puppeteer"
echo "   node take-screenshot.js"
echo ""
echo "⚠️  注意: 需要安装 Puppeteer (约100MB)"
echo ""

# 创建替代方案: HTML预览图生成器
cat > "$OUTPUT_DIR/preview-generator.html" << 'HTMLCODE'
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>游戏预览图生成器</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f5f5f5;
            padding: 20px;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        h1 {
            color: #1e3c72;
        }
        .preview-box {
            background: white;
            border-radius: 10px;
            padding: 20px;
            margin: 20px 0;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .preview-box h2 {
            margin-top: 0;
            color: #2a5298;
        }
        canvas {
            border: 2px solid #ddd;
            border-radius: 5px;
            display: block;
            margin: 10px 0;
        }
        .info {
            background: #e3f2fd;
            padding: 10px;
            border-radius: 5px;
            margin: 10px 0;
        }
        button {
            background: #4CAF50;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
            margin: 5px;
        }
        button:hover {
            background: #45a049;
        }
        .instructions {
            background: #fff3e0;
            padding: 15px;
            border-radius: 5px;
            margin: 20px 0;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎨 雪球大战 - 预览图生成器</h1>
        
        <div class="instructions">
            <h3>📖 使用说明:</h3>
            <ol>
                <li>点击下方按钮生成预览图</li>
                <li>右键点击生成的图片 → "图片另存为..."</li>
                <li>保存为 PNG 格式</li>
                <li>上传到 CodeCanyon / Gumroad</li>
            </ol>
        </div>
        
        <div class="preview-box">
            <h2>1️⃣ CodeCanyon 主预览图 (590x300)</h2>
            <div class="info">用途: CodeCanyon 主图 | 格式: PNG/JPG | 尺寸: 590x300</div>
            <canvas id="codecanyon-main" width="590" height="300"></canvas>
            <button onclick="generateMainPreview()">生成主预览图</button>
            <button onclick="downloadCanvas('codecanyon-main', 'snowball-fight-main.png')">下载图片</button>
        </div>
        
        <div class="preview-box">
            <h2>2️⃣ Gumroad 封面图 (1280x720)</h2>
            <div class="info">用途: Gumroad 封面 | 格式: PNG/JPG | 尺寸: 1280x720</div>
            <canvas id="gumroad-cover" width="1280" height="720"></canvas>
            <button onclick="generateGumroadCover()">生成封面图</button>
            <button onclick="downloadCanvas('gumroad-cover', 'snowball-fight-cover.png')">下载图片</button>
        </div>
        
        <div class="preview-box">
            <h2>3️⃣ 缩略图 (80x80)</h2>
            <div class="info">用途: CodeCanyon 缩略图 | 格式: PNG | 尺寸: 80x80</div>
            <canvas id="thumbnail" width="80" height="80"></canvas>
            <button onclick="generateThumbnail()">生成缩略图</button>
            <button onclick="downloadCanvas('thumbnail', 'snowball-fight-thumb.png')">下载图片</button>
        </div>
    </div>
    
    <script>
        function generateMainPreview() {
            const canvas = document.getElementById('codecanyon-main');
            const ctx = canvas.getContext('2d');
            
            // 背景 - 冬日渐变
            const gradient = ctx.createLinearGradient(0, 0, 590, 300);
            gradient.addColorStop(0, '#1e3c72');
            gradient.addColorStop(1, '#87CEEB');
            ctx.fillStyle = gradient;
            ctx.fillRect(0, 0, 590, 300);
            
            // 雪花效果
            ctx.fillStyle = 'rgba(255, 255, 255, 0.8)';
            for (let i = 0; i < 50; i++) {
                const x = Math.random() * 590;
                const y = Math.random() * 300;
                const size = Math.random() * 3 + 1;
                ctx.beginPath();
                ctx.arc(x, y, size, 0, Math.PI * 2);
                ctx.fill();
            }
            
            // 标题
            ctx.fillStyle = '#FFFFFF';
            ctx.font = 'bold 48px Arial';
            ctx.textAlign = 'center';
            ctx.shadowColor = 'rgba(0, 0, 0, 0.5)';
            ctx.shadowBlur = 10;
            ctx.fillText('❄️ 雪球大战 ❄️', 295, 120);
            
            // 副标题
            ctx.font = '24px Arial';
            ctx.fillText('HTML5 Casual Shooter Game', 295, 170);
            
            // 特性标签
            ctx.font = '16px Arial';
            ctx.fillStyle = '#FFD700';
            ctx.fillText('✨ 粒子效果  ✨ 波次系统  ✨ 响应式设计', 295, 220);
            
            // 价格标签
            ctx.fillStyle = '#4CAF50';
            ctx.fillRect(245, 250, 100, 35);
            ctx.fillStyle = '#FFFFFF';
            ctx.font = 'bold 20px Arial';
            ctx.fillText('$29', 295, 275);
            
            // 重置阴影
            ctx.shadowColor = 'transparent';
        }
        
        function generateGumroadCover() {
            const canvas = document.getElementById('gumroad-cover');
            const ctx = canvas.getContext('2d');
            
            // 背景
            const gradient = ctx.createLinearGradient(0, 0, 1280, 720);
            gradient.addColorStop(0, '#1e3c72');
            gradient.addColorStop(0.5, '#2a5298');
            gradient.addColorStop(1, '#87CEEB');
            ctx.fillStyle = gradient;
            ctx.fillRect(0, 0, 1280, 720);
            
            // 雪花
            ctx.fillStyle = 'rgba(255, 255, 255, 0.6)';
            for (let i = 0; i < 100; i++) {
                const x = Math.random() * 1280;
                const y = Math.random() * 720;
                const size = Math.random() * 4 + 1;
                ctx.beginPath();
                ctx.arc(x, y, size, 0, Math.PI * 2);
                ctx.fill();
            }
            
            // 主标题
            ctx.fillStyle = '#FFFFFF';
            ctx.font = 'bold 72px Arial';
            ctx.textAlign = 'center';
            ctx.shadowColor = 'rgba(0, 0, 0, 0.5)';
            ctx.shadowBlur = 20;
            ctx.fillText('❄️ 雪球大战 ❄️', 640, 280);
            
            // 副标题
            ctx.font = '36px Arial';
            ctx.fillText('Snowball Fight', 640, 340);
            
            // 描述
            ctx.font = '24px Arial';
            ctx.fillStyle = '#E3F2FD';
            ctx.fillText('HTML5 Casual Shooter Game with Particle Effects', 640, 400);
            
            // 特性列表
            ctx.font = '20px Arial';
            ctx.fillStyle = '#FFD700';
            const features = ['✨ Particle Effects', '🎮 Wave System', '📱 Mobile Responsive', '💾 Single File'];
            let yPos = 480;
            features.forEach(feature => {
                ctx.fillText(feature, 640, yPos);
                yPos += 40;
            });
            
            ctx.shadowColor = 'transparent';
        }
        
        function generateThumbnail() {
            const canvas = document.getElementById('thumbnail');
            const ctx = canvas.getContext('2d');
            
            // 背景
            const gradient = ctx.createLinearGradient(0, 0, 80, 80);
            gradient.addColorStop(0, '#1e3c72');
            gradient.addColorStop(1, '#87CEEB');
            ctx.fillStyle = gradient;
            ctx.fillRect(0, 0, 80, 80);
            
            // 雪人图标 (简化版)
            ctx.fillStyle = '#FFFFFF';
            ctx.beginPath();
            ctx.arc(40, 55, 18, 0, Math.PI * 2);
            ctx.fill();
            ctx.beginPath();
            ctx.arc(40, 30, 12, 0, Math.PI * 2);
            ctx.fill();
            
            // 眼睛
            ctx.fillStyle = '#000000';
            ctx.beginPath();
            ctx.arc(36, 28, 2, 0, Math.PI * 2);
            ctx.arc(44, 28, 2, 0, Math.PI * 2);
            ctx.fill();
            
            // 帽子
            ctx.fillStyle = '#FF6B6B';
            ctx.fillRect(28, 12, 24, 15);
            ctx.fillRect(24, 25, 32, 4);
        }
        
        function downloadCanvas(canvasId, filename) {
            const canvas = document.getElementById(canvasId);
            const link = document.createElement('a');
            link.download = filename;
            link.href = canvas.toDataURL('image/png');
            link.click();
        }
        
        // 页面加载时自动生成
        window.onload = function() {
            generateMainPreview();
            generateGumroadCover();
            generateThumbnail();
        };
    </script>
</body>
</html>
HTMLCODE

echo "🌐 HTML预览图生成器已创建: $OUTPUT_DIR/preview-generator.html"
echo ""
echo "📖 使用方法:"
echo "   1. 用浏览器打开 preview-generator.html"
echo "   2. 点击'下载图片'按钮"
echo "   3. 保存到本地"
echo ""
echo "✅ 预览图生成器准备完成!"
