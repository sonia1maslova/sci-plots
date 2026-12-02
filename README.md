# sci-plots

个人科研绘图风格、配色与多变体配方库。六个图形家族提供 16 个配方，可先用模拟数据查看效果，再替换为自己的数据。当前优先推荐 R（ggplot2、patchwork、circlize），因为这些工具容易做出版式清晰、风格一致的图。项目对实现语言开放。如果 Python 或其他工具更适合数据、更能说明研究问题，欢迎使用。现有配方提供质量基准，也欢迎改进。

A sourceable R library for neuroscience figures. Each recipe accepts a documented data contract and returns a ggplot, patchwork, or a drawing function for base graphics. Reuse the same observations across a family's variants to compare encodings. The gallery works offline. The example datasets are deterministic simulations.

[在线画廊](https://sonia1maslova.github.io/sci-plots/) · [离线画廊](gallery/index.html) · [绘图风格与使用指南](docs/PLOTTING_GUIDELINES.md) · [添加变体](HOW_TO_ADD_VARIANT.md)

## 快速开始 / Quickstart

```r
source("r_plotting_kit.R", encoding = "UTF-8")
list_recipes()
data <- load_demo_data("scatter")
p <- render_recipe("scatter", data = data)
save_pub_plot(p, "figures/correlation", width_mm = 85, height_mm = 75)
```

请从仓库根目录运行上例。绘图风格与使用指南可供研究者和 AI 编程助手独立使用。

## 配方 / Recipe families

| 家族 | 变体 | 输入约定 |
|---|---:|---|
| [Heatmap](recipes/heatmap/README.md) | 4 | 数值矩阵、p 值矩阵、列分组 |
| [Scatter](recipes/scatter/README.md) | 3 | 连续变量 x、y，可选 SC/FC 组 |
| [Distribution](recipes/distribution/README.md) | 3 | 组别、测量值，配对分析另需受试者和条件 |
| [Forest](recipes/forest/README.md) | 2 | 效应值、置信区间、p 值、领域 |
| [Circular](recipes/circular/README.md) | 2 | 相位角，或两组的六领域指标 |
| [Mediation & layout](recipes/mediation_and_layout/README.md) | 2 | 中介路径系数，或四个子图的数据 |

## 配色、版式与导出 / API

```r
list_palettes()
load_palette("2_colors/04_rose_cyan")
load_palette("2_colors/02_green_purple/variants/02_soft_30")
load_colormap("MPL_PiYG", n = NULL)  # 128 native HEX values
load_colormap("MPL_PiYG")            # 256 interpolated HEX values

p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
  ggplot2::geom_point(colour = "#45AECF") + theme_yuhdua(width_mm = 85)
save_pub_plot(p, "figures/mpg")      # PNG and JSON sidecar

shared <- load_demo_data("heatmap")
compare_variants("heatmap", data = shared, ncol = 2, width_mm = 180,
                 height_mm = 172, out_path = "figures/tryon")
render_recipe("heatmap", "02_circular_sectors", out_path = "figures/sectors")
p <- render_recipe("mediation_and_layout", "02_multipanel_showcase")
save_pub_plot(p, "figures/showcase", 180, 150, formats = c("png", "pdf"))
```

`render_recipe()` 省略变体名时采用该家族的默认变体。独立配方默认采用注册时指定的物理尺寸。`compare_variants()` 把同一输入对象传给各变体。对于 circular 和 mediation_and_layout，两类图呈现不同测量，比较时请传入家族说明中的组合输入。

`theme_yuhdua()` 按成图宽度选择字号，三档界线为 95 mm 和 145 mm。文字为粗体，统计符号用 plotmath 绘制。单栏图在最终印刷尺寸查看。给单张图换尺寸时，将相同宽度传给配方和导出函数。自定义文字图层应显式设置 `fontface = "bold"` 和 `family = resolve_font_family()`。

`save_pub_plot()` 默认输出 300 DPI PNG 和同名 `.meta.json`。JSON 记录实际 PNG 头中的像素尺寸、字体、设备、配方、配色及文件名。只请求矢量格式时，像素尺寸为 null。可用 `formats = "pdf"` 请求 Cairo PDF，或在支持 Cairo SVG 的平台显式请求 SVG。原始 PNG 尺寸可用 `read_png_dims()` 复核。环形图和混合比较图返回可调用的绘制函数，交互预览可执行 `p()`。

## 测试与生成画廊

在仓库根目录执行以下命令。

```sh
Rscript tests/run_tests.R
Rscript scripts/build_gallery.R
```

`assets/colors/` 是原始色卡文本的逐字节镜像。九套离散色板包括四个柔化变体。连续色图保留 128 个原始颜色。原始 `favorites.txt` 只有使用说明，未列出颜色。画廊使用随库提供的 PNG、HTML 和 JSON，无需安装 R 即可浏览。
