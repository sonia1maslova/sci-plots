MPL_PiYG 颜色映射

类型：发散型，即从一端颜色经过浅色中心，变化到另一端颜色。
来源：NCL 的 MPL_PiYG，属于 Matplotlib / ColorBrewer PiYG 系列。
色阶数量：128，保留官方原表的全部行及原始顺序。
方向：深粉红 → 接近白色 → 深绿色。

一、文件

colors.txt
    三列 R G B，0–255 整数，每行一个色阶；# 开头的是说明。
    第一行对应数值范围的低端，最后一行对应高端。
preview.png
    128 色的渐变预览。0–1 刻度表示颜色表中的相对位置，不是数据范围。
README.txt
    来源、数据转换方法和读取说明。

二、数据与来源

NCL 官方介绍：
https://www.ncl.ucar.edu/Document/Graphics/ColorTables/MPL_PiYG.shtml

NCL 官方 RGB 原表：
https://www.ncl.ucar.edu/Document/Graphics/ColorTables/Files/MPL_PiYG.rgb

本次取得原始数据的地址（NCAR 官方 GitHub 仓库）：
https://raw.githubusercontent.com/NCAR/ncl/develop/ni/src/db/colormaps/MPL_PiYG.rgb

原始文件 SHA256：
ded5246775a23d7fddb592fa694b033718fc2921521c73f3a82fc2b976f780c9

原表使用 0–1 浮点 RGB。本文件将每个分量乘以 255 后四舍五入成整数。
首色：144 2 84，HEX #900254。
末色：39 100 25，HEX #276419。
中间接近白色；原始 128 色中没有纯白色。

此处保留的是名为 MPL_PiYG 的 NCL 原表，未替换成其他采样数量的同名近似色表。
颜色表中的中间位置对应哪个实际数值，需在绘图时设置。

三、R 读取示例

    path <- "assets/colors/colormaps/MPL_PiYG/colors.txt"
    tab <- read.table(path, header = FALSE, comment.char = "#")
    cols <- rgb(tab[[1]], tab[[2]], tab[[3]], maxColorValue = 255)

cols 包含按原始顺序排列的 128 种颜色，可以传给接受颜色向量的绘图函数。
需要反向使用时，可以使用 rev(cols)。
如果绘图需要其他色阶数量，可在读取后按需插值；colors.txt 保留原始 128 色。
手工修改 RGB 后，应同步更新 preview.png；自己的改版可另用新名称保存。

四、出处与许可说明

NCL / UCAR 提供此表；其设计来自 Matplotlib / ColorBrewer PiYG。
ColorBrewer 设计归属 Cynthia Brewer、Mark Harrower、Pennsylvania State University。
NCAR 当前仓库许可说明：
https://github.com/NCAR/ncl/blob/develop/LICENSE
ColorBrewer 许可文本：
https://github.com/matplotlib/matplotlib/blob/main/LICENSE/LICENSE_COLORBREWER
