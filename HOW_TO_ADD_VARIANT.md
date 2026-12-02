# 从参考图增加变体

1. 确认参考图所属家族，阅读该家族的 README。记下输入变量、统计量、坐标方向、分组、色标、印刷宽高和需要复现的文字。参考图只给出显著性标记时，请取得原始 p 值后再计算星号。
2. 在 `recipes/<family>/variants/` 新建下一个序号的 R 文件。沿用同家族配方的数据契约，给变体唯一名称，保留原家族默认项。下面是可直接修改的散点图示例。

   ```r
   register_recipe("scatter", "04_points", "Observed scores", 85, 75,
     "2_colors/04_rose_cyan", draw = function(data, width_mm) {
       ggplot2::ggplot(data, ggplot2::aes(x, y)) +
         ggplot2::geom_point(colour = load_palette("2_colors/04_rose_cyan")[2]) +
         theme_yuhdua(width_mm)
     })
   ```

3. 加载入口文件后，用 `render_recipe("scatter", "04_points", out_path = "figures/points")` 查看单图，再用 `compare_variants("scatter", variants = c("01_correlation_classic", "04_points"))` 检查同一数据在两种图中的位置和统计含义。注册器会附加 `rpk_meta`。使用 base 图形时返回 `as_rpk_draw_fn(function() { ... })`，并在函数退出时恢复图形状态。
4. 更新家族 README 的数据说明、根 README 的变体数和测试中的版本清单数量。注册器与画廊按目录自动发现变体。全量测试会逐图核对导出。
5. 从项目根目录执行 `Rscript tests/run_tests.R` 和 `Rscript scripts/build_gallery.R`。打开 `gallery/index.html` 检查新增卡片、复制按钮、整图查看和 JSON 元数据。按目标印刷宽度检查标签与线宽。
