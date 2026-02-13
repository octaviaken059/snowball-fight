#!/bin/bash
# 推送到GitHub脚本

if [ -z "$1" ]; then
    echo "用法: ./push-to-github.sh <github-username>"
    echo "例如: ./push-to-github.sh kenblueriver"
    exit 1
fi

USERNAME=$1
REPO_URL="https://github.com/$USERNAME/snowball-fight.git"

echo "🚀 推送到 $REPO_URL"

git remote add origin "$REPO_URL" 2>/dev/null || git remote set-url origin "$REPO_URL"
git branch -M main
git push -u origin main

echo "✅ 完成！"
