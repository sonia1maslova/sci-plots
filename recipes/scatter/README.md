# Scatter · 相关与回归

输入数据框包含数值列 x、y。分组图还需要含 SC、FC 的 group。默认按完整且有限的 x、y 配对计算 Pearson 相关与双侧 p。黑色或分组色实线为普通最小二乘拟合，阴影为均值响应的 95% 置信区间。

- `01_correlation_classic` ★ 右下角显示 r 与 p。底部预留统计标注区。
- `02_scatter_marginal` 顶部和右侧为平滑密度曲线，与主图共享对应坐标范围。
- `03_grouped_scatter` 按 SC、FC 分别计算 r、p、回归线和区间。标注颜色与图例对应。

所有变体接受 xlab、ylab。外部置换检验可通过 `p_value = 0.0272` 传入已有 p 值；分组图使用带 SC、FC 名称的数值向量。请在图注写明 p 值的检验来源。
