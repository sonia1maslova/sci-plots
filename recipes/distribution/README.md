# Distribution · 分布与配对差异

演示数据为长格式，每行一次测量，列为 id、group、condition、value。同一受试者有 Left、Right 两项测量。雨云图和箱线图先按组别和 id 求平均，每名受试者贡献一个独立观测。独立样本可直接提供 group、value 两列。

- `01_raincloud_classic` ★ 上部半小提琴由核密度生成，中部为窄箱线图，下部为固定种子的原始点。
- `02_paired_slope` 需要两种条件和受试者 id，保留两种条件均有观测的受试者。重复 id–条件会报错。线连接同一人。黑色菱形与误差条表示各条件均值及其 t 分布 95% 区间。括号使用双侧配对 t 检验。
- `03_box_jitter_sig` 各组显示原始点和箱线图。默认比较第一组与最后一组。可传入 `comparisons = list(c("Cognition", "Motor"))`。括号使用双侧 Welch t 检验的原始 p 值，多项比较时请说明此口径。
