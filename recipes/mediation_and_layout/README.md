# Mediation & layout · 路径与组合图

`01_parallel_mediation` ★ 使用两个平行中介的系数。输入列表提供 a（两条 X → 中介路径）、b（两条控制 X 和另一中介的中介 → Y 路径）、direct（c′）和 total（c）。可用 nodes 给出 X、中介一、中介二、Y 的四个短标签。间接效应逐项为 a × b，总间接效应为两项之和，比例为总间接效应除以 total。total 为零时比例显示 undefined。可选字段 `p_a1`、`p_b1`、`p_a2`、`p_b2`、`p_cprime`、`p_c` 接受各路径检验的原始 p 值。缺失的 p 值不显示星号，`show_stars=FALSE` 可关闭全部星号。演示图的六个 p 值为指定的排版示例值。演示系数来自同一批模拟观测的线性回归，路径图本身不能确立因果关系。

`02_multipanel_showcase` 使用 `list(panels = list(heatmap=..., scatter=..., distribution=..., forest=...))`，也可直接传入含这四个名称的列表。各子表遵守对应家族契约。默认 180 × 150 mm，子图字号按半幅宽度计算，A–D 标签统一使用双栏标签字号。
