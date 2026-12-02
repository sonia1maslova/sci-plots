# Forest · 效应大小

`01_classic_forest` ★ 接受数据框 label、beta、lower、upper、p，可另给 group。lower 和 upper 是输入的 95% 置信区间，必须包含 beta。白点与实心点分别表示 p ≥ 0.05 和 p < 0.05。右列逐行显示数值区间和星号。绘图函数直接使用提供的区间和检验结果。

`02_lollipop_ranked` 需要 label、beta、domain。按 beta 排序，颜色来自六领域色板。domain 可取 Cognition、Alertness、Motor、Personality、Emotion、Sensory。演示中六个领域各占一行。

`load_demo_data("forest")` 生成同时满足两个变体的示例。
