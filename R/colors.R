# Asset keys always refer to the names returned by the catalogue.
.asset_names <- function(kind, root = NULL) {
  root <- if (is.null(root)) .rpk_root else root
  paths <- list.files(file.path(root, "assets", "colors", kind), "^colors\\.txt$", recursive = TRUE)
  sort(dirname(paths))
}
list_palettes <- function(root = NULL) .asset_names("palettes", root)
list_colormaps <- function(root = NULL) .asset_names("colormaps", root)

read_rgb_txt <- function(path) {
  lines <- trimws(sub("#.*$", "", readLines(path, warn = FALSE, encoding = "UTF-8")))
  lines <- lines[nzchar(lines)]
  if (!length(lines)) return(character())
  rgb <- utils::read.table(text = lines, header = FALSE)
  if (ncol(rgb) != 3L || !all(vapply(rgb, is.numeric, logical(1))) ||
      anyNA(rgb) || any(rgb < 0 | rgb > 255 | rgb != floor(as.matrix(rgb)))) stop("Invalid RGB triplet in ", path)
  grDevices::rgb(rgb[[1]], rgb[[2]], rgb[[3]], maxColorValue = 255)
}
.asset_colors <- function(kind, name, n, reverse, root) {
  choices <- .asset_names(kind, root)
  if (length(name) != 1L || !name %in% choices) stop("Unknown ", kind, " key: ", name)
  root <- if (is.null(root)) .rpk_root else root
  cols <- read_rgb_txt(file.path(root, "assets", "colors", kind, name, "colors.txt"))
  if (!is.null(n)) {
    if (length(n) != 1 || !is.finite(n) || n < 1 || n != floor(n)) stop("n must be a positive integer.")
    if (kind == "palettes" && n <= length(cols)) cols <- head(cols, n)
    else if (n != length(cols)) cols <- grDevices::colorRampPalette(cols)(n)
  }
  if (reverse) rev(cols) else cols
}
load_palette <- function(name, n = NULL, reverse = FALSE, root = NULL)
  .asset_colors("palettes", name, n, reverse, root)
load_colormap <- function(name = "MPL_PiYG", n = 256, reverse = FALSE, root = NULL)
  .asset_colors("colormaps", name, n, reverse, root)
scale_color_yuhdua <- function(palette = "2_colors/04_rose_cyan", ..., reverse = FALSE)
  ggplot2::scale_colour_manual(..., values = load_palette(palette, reverse = reverse))
scale_fill_yuhdua <- function(palette = "2_colors/04_rose_cyan", ..., reverse = FALSE)
  ggplot2::scale_fill_manual(..., values = load_palette(palette, reverse = reverse))
scale_fill_colormap_yuhdua <- function(colormap = "MPL_PiYG", ..., reverse = FALSE)
  ggplot2::scale_fill_gradientn(..., colours = load_colormap(colormap, reverse = reverse))
scale_color_colormap_yuhdua <- function(colormap = "MPL_PiYG", ..., reverse = FALSE)
  ggplot2::scale_colour_gradientn(..., colours = load_colormap(colormap, reverse = reverse))
is_dark_hex <- function(hex) {
  srgb <- grDevices::col2rgb(hex) / 255
  lin <- ifelse(srgb <= 0.04045, srgb / 12.92, ((srgb + 0.055) / 1.055)^2.4)
  drop(c(0.2126, 0.7152, 0.0722) %*% lin) < 0.19
}
