#!/bin/bash
# 在一次性 macOS 构建机运行应用，参数为 before 或 after，输出完整屏幕与菜单栏截图。
set -u
WORK="$RUNNER_TEMP/menu-$1"
OUT="$RUNNER_TEMP/comparison/$1"
MDM_EXE="$RUNNER_TEMP/Mister Download Manager.app/Contents/MacOS/misterdownloadmanager"
mkdir -p "$WORK" "$OUT"
. "$(dirname "$0")/lib.sh"
# 复用项目的窗口识别、桌面和隔离数据目录逻辑。
mactool_build || exit 1
desktop_quiet
read -r width height scale < <(main_display)
for mode in light dark; do
  appearance "$mode"
  # 两种语言各用独立的配置，避免上次运行的外观和窗口位置影响截图。
  for lang in de ar; do
    DATA="$WORK/$mode-$lang"
    prefix="$OUT/$mode-$lang"
    mdm_settings "$DATA" "$WORK/downloads" follow "\"language\":\"$lang\""
    mdm_start "$prefix.log" || exit 1
    park
    sleep 2
    # 保留完整屏幕，同时给出右侧菜单栏细节以便核对图标颜色和轮廓。
    screen "$prefix-screen.png" || exit 1
    screen "$prefix-menu.png" "$((width - 560)),0,560,36" || exit 1
    mdm_exit || exit 1
    test -s "$prefix-screen.png" && test -s "$prefix-menu.png" || exit 1
  done
done
