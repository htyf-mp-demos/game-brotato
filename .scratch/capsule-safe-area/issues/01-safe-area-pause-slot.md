# 01: SafeArea 与暂停让开胶囊

**What to build:** 新增 Autoload，持有换算后的胶囊矩形（CSS → 视口），测试可注入。`arena` 调现有 `call_get_menu_button_bounding_client_rect` 把结果喂进去，不要改 `_HTYF_SDK` 源码。`GameUI` 加右上槽位，把暂停放进去。与胶囊重叠（外加约 8～12px）则往左/往下让。矩形为 0 时不偏移。暂停仍 96×96、不改透明。不要缩地图，不要整条顶/右边内缩，不要改 stretch。

**Blocked by:** None (can start immediately)

**Status:** done

- [x] Autoload 持有视口坐标下的胶囊矩形，测试可注入全 0 与非 0
- [x] 矩形为 0 时暂停仍在现有右上位置
- [x] 非 0 且重叠时暂停往左/往下让，仍 96×96、透明度未改
- [x] `arena` 把 SDK 回调结果喂进 Autoload；`_HTYF_SDK/htyf_sdk.gd` 未改
- [x] `project.godot` 的 `stretch/mode` 和 `stretch/aspect` 未改
