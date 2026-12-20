# HTYF 原地优化检查清单

用户授权在当前目录优化。复用现有 game 项目、应用身份与 SDK，不重新初始化模板。源项目声明 4.5，本机引擎 4.7.2；本轮开始文件指纹见 `.htyf-migration/optimization-start.json`，不是已验收迁移基线。

- [x] 对齐 Godot 4.7 配置并导入检查。
- [x] 安全区只消费 SDK 转换结果，清除旧推算和无效数据。
- [x] 保留局部避让、场景满屏及现有控件尺寸。
- [x] 触控取消、失焦、暂停和卸载时释放输入。
- [x] 回归选角、战斗、升级、商店、结算、暂停和存档测试。
- [x] PCK 导出验证。
- [ ] 红糖云服 4.7 真机验收：多点触控、旋转、胶囊、切后台。

现有功能路径：`scenes/arena` 负责一局流程；`scenes/unit`、`resources`、`effects` 和 `shaders` 负责战斗；`scenes/ui` 负责选角、升级、商店、暂停和触控；`autoloads` 负责状态、音频和安全区；`assets` 保留全部美术音频。SDK 与 godot_ai 含用户既有未提交修改，本轮保留。插件兼容性及真机结果另见差距记录。


## 已验证结果

- 引擎：`4.7.2.stable.official.ed1daf0bf`；项目导入退出码 0。
- `--script res://tests/run_migration_checks.gd`：14 套、84 项通过，0 失败。
- `--script res://tests/run_capsule_alignment.gd`：坐标、宿主推送、重复刷新、留黑边、未就绪清空全部 PASS。
- `--export-pack Android /tmp/brotato-migration.pck`：退出码 0；导出排除测试、文档、旧 `godot/` 缓存和迁移记录。
- `--headless --path /tmp --main-pack /tmp/brotato-migration.pck --quit-after 60`：桌面引擎启动检查，不能替代手机宿主验收。
- `git diff --check`：通过。

有意差异：4.5 声明升级至 4.7；自定义类改名避免原生 `VirtualJoystick` 冲突；删除仅旧测试使用的 CSS 推算入口；取消或失焦后不延续移动及待消费冲刺。SDK、应用身份、素材与原有用户修改保留，未引入第三方摇杆或原生模块。此次为原地增量优化，不声称完成全量迁移，也不建立已通过真机验收的 source-state 基线。
