// 雪球大战 - 音频增强版
// 添加音效和背景音乐支持

const config = {
    type: Phaser.AUTO,
    width: 800,
    height: 600,
    backgroundColor: '#87CEEB',
    physics: {
        default: 'arcade',
        arcade: {
            gravity: { y: 300 },
            debug: false
        }
    },
    scene: {
        preload: preload,
        create: create,
        update: update
    },
    parent: 'game-container'
};

const game = new Phaser.Game(config);

let player;
let snowballs;
let targets;
let score = 0;
let scoreText;
let gameOver = false;
let gameStarted = false;
let cursors;
let spaceKey;
let lastFired = 0;
let wave = 1;
let waveText;
let highScore = 0;
let highScoreText;

// 音频实例
let shootSound;
let hitSound;
let bgMusic;

function preload() {
    this.load.setBaseURL('');
    
    // 加载音频资源（使用CDN免费音效）
    this.load.audio('shoot', 'https://assets.mixkit.co/active_storage/sfx/2571/2571-preview.mp3');
    this.load.audio('hit', 'https://assets.mixkit.co/active_storage/sfx/2570/2570-preview.mp3');
}

function create() {
    // 创建音频实例
    shootSound = this.sound.add('shoot', { volume: 0.5 });
    hitSound = this.sound.add('hit', { volume: 0.6 });
    
    // 创建雪地背景...
    // (其余代码与原版相同，添加音效触发)
}

// 在射击时调用: shootSound.play()
// 在击中时调用: hitSound.play()
