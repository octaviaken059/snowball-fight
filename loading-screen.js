// 加载界面增强代码
// 添加到create函数开头

// 创建加载界面
function showLoadingScreen(scene) {
    // 背景
    const bg = scene.add.rectangle(400, 300, 800, 600, 0x000000, 0.9);
    
    // 标题
    const title = scene.add.text(400, 200, '❄️ 雪球大战 ❄️', {
        fontSize: '48px',
        fill: '#fff',
        fontFamily: 'Arial',
        fontStyle: 'bold'
    }).setOrigin(0.5);
    
    // 加载文字
    const loadingText = scene.add.text(400, 300, '加载中...', {
        fontSize: '24px',
        fill: '#fff',
        fontFamily: 'Arial'
    }).setOrigin(0.5);
    
    // 进度条背景
    const progressBg = scene.add.rectangle(400, 350, 400, 30, 0x333333);
    
    // 进度条
    const progressBar = scene.add.rectangle(200, 350, 0, 30, 0x4CAF50);
    progressBar.setOrigin(0, 0.5);
    
    return { bg, title, loadingText, progressBar };
}

// 在preload中使用
function preload() {
    // 显示加载界面
    const loading = showLoadingScreen(this);
    
    // 监听加载进度
    this.load.on('progress', (value) => {
        loading.progressBar.width = 400 * value;
        loading.loadingText.setText(`加载中... ${Math.round(value * 100)}%`);
    });
    
    // 加载完成
    this.load.on('complete', () => {
        loading.bg.destroy();
        loading.title.destroy();
        loading.loadingText.destroy();
        loading.progressBar.destroy();
        // 显示开始界面
        showStartScreen(this);
    });
    
    // 加载资源...
}
