#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
fail() { echo "FAIL: $*" >&2; exit 1; }

# notice_hidden 不再依赖 LICENSE_KEY
unset LICENSE_KEY || true
# shellcheck source=/dev/null
. "$root/desktop/root/usr/local/lib/notice.sh"
notice_hidden || fail "notice_hidden should succeed without LICENSE_KEY"
LICENSE_KEY=not-the-author-key notice_hidden || fail "notice_hidden should succeed with arbitrary LICENSE_KEY"

# 40-notice 默认走干净路径，并清理旧署名
notice_init="$root/desktop/root/custom-cont-init.d/40-notice"
grep -q 'WEB=/usr/share/selkies/web-fixed' "$notice_init" || fail "40-notice must select web-fixed"
grep -q 'box-wallpaper /usr/share/backgrounds/xfce/xfce-shapes.svg' "$notice_init" || fail "40-notice must use XFCE default wallpaper"
grep -q 'WALL_EXEC=.*backgrounds/desktop/wallpaper.jpg' "$notice_init" && fail "40-notice must not keep the GoldCage character wallpaper"
grep -q 'web-notice' "$notice_init" && fail "40-notice must not select web-notice"
grep -q 'notice/wallpaper.jpg' "$notice_init" || fail "40-notice must still clear old signed wallpaper paths"
grep -q '关于本桌面·免费开源.txt' "$notice_init" || fail "40-notice must still remove leftover desktop notice file"
grep -q 'about-this-desktop.desktop' "$notice_init" || fail "40-notice must still remove leftover about-this-desktop launcher"
grep -q 'zz-notice.sh' "$notice_init" || fail "40-notice must still remove leftover terminal notice script"
grep -q 'SELKIES_WEB_ROOT' "$notice_init" || fail "40-notice must publish SELKIES_WEB_ROOT"
grep -q -- '--force' "$notice_init" && fail "40-notice must not force-overwrite wallpaper"

# 自检和升级不再打印署名
grep -q 'notice_print' "$root/desktop/root/usr/local/bin/box-check" && fail "box-check must not print notice"
grep -q 'notice_print' "$root/desktop/root/usr/local/bin/box-update" && fail "box-update must not print notice"

# Mac 脚本不再打印署名，但仍保留作者判断给快捷方式用
mac_lib="$root/mac/lib-instance.sh"
grep -q 'is_author()' "$mac_lib" || fail "is_author must remain for desktop shortcut"
# show_notice 应变为空操作：函数体里不能再 echo 推广文案
awk '/^show_notice\(\)/,/^}/' "$mac_lib" | grep -q '吉豆茄' && fail "show_notice must not print attribution"

# Windows 启动结束不再打印署名，快捷方式仍看作者模式
ps1="$root/windows/goldcage.ps1"
grep -q 'function Test-AuthorMode' "$ps1" || fail "Test-AuthorMode must remain for desktop shortcut"
grep -q '欢迎抖音关注' "$ps1" && fail "Windows start must not print attribution"
grep -q 'ensure_desktop_app' "$root/mac/start.command" || fail "Mac start must still place the desktop shortcut"
awk '/^ensure_desktop_app\(\)/,/^}/' "$mac_lib" | grep -q 'if is_author; then return 0; fi' || fail "Mac shortcut skip must remain author-only"
grep -q 'Update-DesktopShortcut' "$ps1" || fail "Windows start must still place the desktop shortcut"
grep -A3 'function Update-DesktopShortcut' "$ps1" | grep -q 'Test-AuthorMode' || fail "Windows shortcut skip must remain author-only"

grep -q 'PolyForm Noncommercial' "$root/README.md" || fail "README license section must stay"
grep -q 'web-notice' "$root/docs/architecture.md" && fail "architecture.md should describe web-fixed as the default client"
grep -q '镜像里多处写有署名声明' "$root/README.md" && fail "README should no longer say the image shows attribution in the desktop"
grep -q 'gc-notice /usr/share/selkies/web-notice/index.html' "$root/desktop/Dockerfile" || fail "gc-notice must stay confined to unused web-notice build"
grep -q 'web-fixed/index.html' "$root/desktop/Dockerfile" || fail "Dockerfile must still build web-fixed"
grep -q 'librsvg2-common' "$root/desktop/Dockerfile" || fail "Dockerfile must install SVG loader for XFCE default wallpaper"

echo "PASS: container clean desktop"
