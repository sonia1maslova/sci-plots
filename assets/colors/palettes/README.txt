离散配色方案

按颜色数量分类，每套方案单独保存：

2_colors/01_pink_blue/colors.txt
2_colors/01_pink_blue/preview.png
2_colors/02_green_purple/colors.txt
2_colors/02_green_purple/preview.png
2_colors/02_green_purple/variants/README.txt
2_colors/02_green_purple/variants/comparison.png
2_colors/03_slate_blue_sage/colors.txt
2_colors/03_slate_blue_sage/preview.png
2_colors/04_rose_cyan/colors.txt
2_colors/04_rose_cyan/preview.png
3_colors/
4_colors/
5_colors/
6_colors/01_behavior_domains/colors.txt
6_colors/01_behavior_domains/preview.png

2_colors 对应两色方案，3_colors 对应三色方案，以此类推。
每个数量目录下可收藏多套独立方案，目录名使用 01_名称、02_名称等。

每套方案包含：
colors.txt：RGB 数值，每行一种颜色，三列 R G B，整数范围 0–255。
preview.png：按 TXT 行顺序排列的等宽色块，下方标注 RGB 和 HEX。

TXT 保存为 UTF-8，用空格或 Tab 分隔。# 后面可写名称与备注。
以 colors.txt 为颜色数据来源；修改 RGB 或顺序后，需要同步重新生成 preview.png。
读取方案时，指向对应方案目录下的 colors.txt。
新增配色方案时，在相应颜色数量目录下建立新的方案文件夹。
