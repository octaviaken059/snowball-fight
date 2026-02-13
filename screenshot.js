const puppeteer = require('puppeteer-core');

(async () => {
    try {
        // 尝试多个可能的浏览器路径
        const possiblePaths = [
            '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
            '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser',
            '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',
            '/System/Volumes/Preboot/Cryptexes/App/System/Applications/Safari.app/Contents/MacOS/Safari'
        ];
        
        let executablePath = null;
        for (const path of possiblePaths) {
            try {
                const fs = require('fs');
                if (fs.existsSync(path)) {
                    executablePath = path;
                    console.log('找到浏览器:', path);
                    break;
                }
            } catch(e) {}
        }
        
        if (!executablePath) {
            console.log('未找到系统浏览器，尝试下载 Chromium...');
            // 使用 puppeteer 自动下载
            const puppeteerFull = require('puppeteer');
            const browser = await puppeteerFull.launch({
                headless: true,
                args: ['--no-sandbox', '--disable-setuid-sandbox']
            });
            const page = await browser.newPage();
            await page.setViewport({ width: 1200, height: 800 });
            await page.goto('file://' + process.cwd() + '/preview.html', { waitUntil: 'networkidle0' });
            await page.waitForTimeout(2000);
            await page.screenshot({ path: 'preview-1.png', fullPage: false });
            await browser.close();
            console.log('✅ 预览图已生成: preview-1.png');
            return;
        }
        
        const browser = await puppeteer.launch({
            executablePath: executablePath,
            headless: true,
            args: ['--no-sandbox', '--disable-setuid-sandbox']
        });
        const page = await browser.newPage();
        await page.setViewport({ width: 1200, height: 800 });
        await page.goto('file://' + process.cwd() + '/preview.html', { waitUntil: 'networkidle0' });
        await page.waitForTimeout(2000);
        await page.screenshot({ path: 'preview-1.png', fullPage: false });
        await browser.close();
        console.log('✅ 预览图已生成: preview-1.png');
    } catch (error) {
        console.error('❌ 错误:', error.message);
        process.exit(1);
    }
})();