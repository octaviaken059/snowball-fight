// 雪球大战 - 完整音频增强版
// 在关键位置添加音效触发

// 在preload函数中添加：
// this.load.audio('shoot', 'https://assets.mixkit.co/active_storage/sfx/2571/2571-preview.mp3');
// this.load.audio('hit', 'https://assets.mixkit.co/active_storage/sfx/2570/2570-preview.mp3');

// 在create函数中添加：
// shootSound = this.sound.add('shoot', { volume: 0.5 });
// hitSound = this.sound.add('hit', { volume: 0.6 });

// 修改后的fireSnowball函数（添加音效）：
function fireSnowball(scene, time) {
    const snowball = snowballs.get(player.x + 30, player.y - 10);
    
    if (snowball) {
        snowball.setActive(true);
        snowball.setVisible(true);
        snowball.setTexture('snowball');
        snowball.body.setVelocityX(400);
        snowball.body.setVelocityY(-100 + Math.random() * 50);
        snowball.body.setGravityY(100);
        
        // 🎵 播放射击音效
        if (scene.sound.get('shoot')) {
            scene.sound.play('shoot', { volume: 0.5 });
        }
        
        lastFired = time + 300;
    }
}

// 修改后的hitTarget函数（添加音效）：
function hitTarget(snowball, target) {
    if (!snowball.active || !target.active) return;
    
    snowball.setActive(false);
    snowball.setVisible(false);
    
    target.setActive(false);
    target.setVisible(false);
    
    // 🎵 播放击中音效
    if (this.sound.get('hit')) {
        this.sound.play('hit', { volume: 0.6 });
    }
    
    // 爆炸粒子效果...
    // (原有代码保持不变)
    
    score += 10;
    scoreText.setText('得分: ' + score);
}

// 使用说明：
// 1. 在preload()中加载音频资源
// 2. 在create()中创建音频实例
// 3. 在fireSnowball()和hitTarget()中播放音效
// 4. 音频文件使用CDN，无需本地存储
