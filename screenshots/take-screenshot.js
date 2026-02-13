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
