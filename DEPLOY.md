# 雪球大战 - 快速部署指南

## 🚀 GitHub Pages 部署（推荐）

### 步骤1：创建GitHub仓库
1. 访问 https://github.com/new
2. 仓库名称：`snowball-fight-game`
3. 选择 Public（公开）
4. 点击 Create repository

### 步骤2：上传代码
```bash
# 初始化本地仓库
git init
git add .
git commit -m "Initial commit: Snowball Fight v1.0"

# 关联远程仓库
git remote add origin https://github.com/你的用户名/snowball-fight-game.git

# 推送代码
git push -u origin main
```

### 步骤3：启用GitHub Pages
1. 进入仓库 Settings → Pages
2. Source 选择 "GitHub Actions"
3. 工作流会自动运行
4. 等待2-3分钟，访问提供的链接

---

## 🌐 其他部署方式

### Netlify（简单免费）
1. 访问 https://app.netlify.com/drop
2. 拖拽整个游戏文件夹
3. 获得即时在线链接

### Vercel
```bash
npm i -g vercel
vercel --prod
```

### 自有服务器
```bash
# 使用rsync上传
rsync -avz --delete ./ user@your-server:/var/www/snowball-fight/
```

---

## ✅ 部署前检查清单

- [ ] index.html 文件存在且完整
- [ ] assets/ 文件夹包含4张图片
- [ ] 图片能正常加载（无404错误）
- [ ] 游戏能在浏览器中正常运行
- [ ] 移动端触摸控制测试通过
- [ ] 音效正常播放

---

## 🔗 在线演示

部署成功后，你将获得类似这样的链接：
- `https://你的用户名.github.io/snowball-fight-game/`

可以立即分享给朋友试玩！

---

## 💡 小贴士

1. **压缩图片** - 如果加载慢，可用TinyPNG压缩素材
2. **CDN加速** - 国内访问可用jsdelivr CDN
3. **统计分析** - 添加Google Analytics追踪访问量
4. **SEO优化** - 修改index.html中的meta标签

---

**祝你的游戏大卖！** 🎉
