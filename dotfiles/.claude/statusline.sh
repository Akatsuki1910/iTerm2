#!/bin/bash
# 標準入力からJSON形式のデータを読み込む
input=$(cat)

# 各種情報を取得
model=$(echo "$input" | jq -r '.model.display_name // "Claude"')
dir=$(echo "$input" | jq -r '.workspace.project_dir // "unknown"' | sed "s|^$HOME|~|")
input_tokens=$(echo "$input" | jq -r '.context_window.total_input_tokens // "0"')
output_tokens=$(echo "$input" | jq -r '.context_window.total_output_tokens // "0"')
used=$(echo "$input" | jq -r '.context_window.used_percentage // "0"')
fiveHour=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // "0"')
sevenDay=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // "0"')
duration_ms=$(echo "$input" | jq -r '.cost.total_api_duration_ms // "0"')
level=$(echo "$input" | jq -r '.effort.level // "unknown"')
reponame=$(echo "$input" | jq -r '.workspace.repo.name // "unknown"')
branch=$(echo "$input" | jq -r '.workspace.branch // "unknown"')

# レイテンシを秒に変換（小数点1桁）
latency=$(echo "scale=1; $duration_ms / 1000" | bc)

# ステータスライン表示
echo "${model} ${level} | ${dir} | ${reponame}:${branch} | 5h: ${fiveHour}% | 7d: ${sevenDay}% | 🔑 ${input_tokens}/${output_tokens} | 📝 ${used}% | ${latency}s"
