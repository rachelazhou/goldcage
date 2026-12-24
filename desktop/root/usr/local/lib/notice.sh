# 桌面署名默认关闭。notice_print 仍可读 notice.txt，默认路径不再调用。
# LICENSE_KEY 不再控制桌面署名；宿主机快捷方式仍单独使用它。
notice_hidden() {
  return 0
}
notice_print() { echo; cat /usr/local/share/notice/notice.txt; }
