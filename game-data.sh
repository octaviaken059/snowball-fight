#!/bin/bash
# Snowball Fight - Game Data Manager
# 使用 sqlite3 管理游戏数据

DB_FILE="/home/miwoes/.openclaw/workspace/games/snowball-fight/game-data.db"

# 显示帮助
show_help() {
    echo "雪球大战 - 数据管理工具"
    echo ""
    echo "用法: $0 [命令] [参数]"
    echo ""
    echo "命令:"
    echo "  save-score <分数> [波次] [连击] [击败敌人]    保存新纪录"
    echo "  top [数量]                                    显示排行榜"
    echo "  stats                                         显示统计数据"
    echo "  today                                         显示今日数据"
    echo "  export <文件>                                 导出到CSV"
    echo "  backup                                        备份数据库"
    echo "  reset                                         重置所有数据"
    echo ""
}

# 保存分数
save_score() {
    local score=$1
    local wave=${2:-1}
    local combo=${3:-0}
    local enemies=${4:-0}
    
    sqlite3 "$DB_FILE" "
        INSERT INTO high_scores (score, wave, max_combo, enemies_defeated)
        VALUES ($score, $wave, $combo, $enemies);
    "
    
    # 更新今日统计
    sqlite3 "$DB_FILE" "
        INSERT INTO game_sessions (session_date, games_played, total_score, best_score)
        VALUES (CURRENT_DATE, 1, $score, $score)
        ON CONFLICT(session_date) DO UPDATE SET
            games_played = games_played + 1,
            total_score = total_score + $score,
            best_score = CASE 
                WHEN $score > best_score THEN $score 
                ELSE best_score 
            END,
            avg_score = (total_score + $score) * 1.0 / (games_played + 1);
    "
    
    echo "✅ 分数已保存: $score"
    
    # 检查是否是新纪录
    local rank=$(sqlite3 "$DB_FILE" "
        SELECT COUNT(*) + 1 FROM high_scores 
        WHERE score > $score;
    ")
    
    if [ "$rank" -eq 1 ]; then
        echo "🏆 新纪录！你是第一名！"
    elif [ "$rank" -le 3 ]; then
        echo "🥈 进入前三！当前排名: 第$rank名"
    else
        echo "📊 当前排名: 第${rank}名"
    fi
}

# 显示排行榜
show_top() {
    local limit=${1:-10}
    echo "🏆 雪球大战 - 排行榜 TOP $limit"
    echo ""
    sqlite3 "$DB_FILE" -header -column "
        SELECT 
            ROW_NUMBER() OVER (ORDER BY score DESC) as 排名,
            score as 分数,
            wave as 波次,
            max_combo as 最高连击,
            enemies_defeated as 击败敌人,
            datetime(created_at, 'localtime') as 时间
        FROM high_scores
        ORDER BY score DESC
        LIMIT $limit;
    "
}

# 显示统计
show_stats() {
    echo "📊 游戏统计"
    echo ""
    sqlite3 "$DB_FILE" -header -column "
        SELECT 
            COUNT(*) as 总游戏次数,
            MAX(score) as 最高分,
            AVG(score) as 平均分,
            MAX(wave) as 最高波次,
            SUM(enemies_defeated) as 总击败敌人
        FROM high_scores;
    "
    echo ""
    echo "📈 最近7天趋势:"
    sqlite3 "$DB_FILE" -column "
        SELECT 
            session_date as 日期,
            games_played as 游戏次数,
            best_score as 最高分,
            ROUND(avg_score, 1) as 平均分
        FROM game_sessions
        WHERE session_date >= date('now', '-7 days')
        ORDER BY session_date DESC
        LIMIT 7;
    "
}

# 显示今日数据
show_today() {
    echo "📅 今日数据"
    echo ""
    sqlite3 "$DB_FILE" -header -column "
        SELECT 
            games_played as 游戏次数,
            best_score as 最高分,
            total_score as 总分数,
            ROUND(avg_score, 1) as 平均分
        FROM game_sessions
        WHERE session_date = CURRENT_DATE;
    "
}

# 导出CSV
export_csv() {
    local output=${1:-game-scores.csv}
    sqlite3 "$DB_FILE" "
        .mode csv
        .headers on
        .output $output
        SELECT * FROM high_scores ORDER BY score DESC;
    "
    echo "📁 数据已导出到: $output"
}

# 备份数据库
backup_db() {
    local backup_file="game-data-backup-$(date +%Y%m%d-%H%M%S).db"
    cp "$DB_FILE" "/home/miwoes/.openclaw/workspace/games/snowball-fight/$backup_file"
    echo "💾 数据库已备份: $backup_file"
}

# 重置数据
reset_data() {
    read -p "⚠️ 确定要重置所有数据吗? (yes/no): " confirm
    if [ "$confirm" = "yes" ]; then
        sqlite3 "$DB_FILE" "
            DELETE FROM high_scores;
            DELETE FROM game_sessions;
            VACUUM;
        "
        echo "🗑️ 所有数据已重置"
    else
        echo "❌ 取消重置"
    fi
}

# 主命令处理
case "$1" in
    save-score)
        save_score "$2" "$3" "$4" "$5"
        ;;
    top)
        show_top "$2"
        ;;
    stats)
        show_stats
        ;;
    today)
        show_today
        ;;
    export)
        export_csv "$2"
        ;;
    backup)
        backup_db
        ;;
    reset)
        reset_data
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        show_help
        ;;
esac
