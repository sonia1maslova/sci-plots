as_rpk_draw_fn <- function(fn) {
  stopifnot(is.function(fn))
  structure(fn, class = c("rpk_draw_fn", "function"))
}
read_png_dims <- function(path) {
  con <- file(path, "rb")
  on.exit(close(con))
  header <- readBin(con, "raw", 24)
  magic <- as.raw(c(137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82))
  if (length(header) != 24 || !identical(header[1:16], magic)) stop("Invalid PNG IHDR: ", path)
  dims <- readBin(header[17:24], integer(), n = 2, size = 4, endian = "big")
  if (any(dims <= 0)) stop("Invalid PNG dimensions.")
  setNames(dims, c("width", "height"))
}
.draw_object <- function(plot) {
  if (inherits(plot, "rpk_draw_fn")) plot()
  else if (inherits(plot, "ggplot") || inherits(plot, "patchwork")) print(plot)
  else if (grid::is.grob(plot)) { grid::grid.newpage(); grid::grid.draw(plot) }
  else stop("Expected ggplot, patchwork, grob/gtable or rpk_draw_fn.")
}
save_pub_plot <- function(plot, path, width_mm = 85, height_mm = 75, dpi = 300, formats = "png",
                          palette_ref = NULL, recipe_meta = NULL, bg = "#FFFFFF", ...) {
  stopifnot(is.character(path), length(path) == 1L, nzchar(path),
            all(is.finite(c(width_mm, height_mm, dpi))), min(width_mm, height_mm, dpi) > 0)
  formats <- unique(tolower(formats))
  if (!length(formats) || !all(formats %in% c("png","pdf","svg"))) stop("Use png, pdf or svg.")
  stem <- sub("\\.(png|svg|pdf)$", "", path, ignore.case = TRUE)
  folder <- dirname(stem)
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create ", folder)
  stage <- tempfile(".rpk-export-", tmpdir = folder)
  if (!dir.create(stage)) stop("Cannot stage export.")
  on.exit(unlink(stage, recursive = TRUE), add = TRUE)
  recipe_meta <- if (is.null(recipe_meta)) attr(plot, "rpk_meta") else recipe_meta
  if (is.null(palette_ref)) palette_ref <- recipe_meta$palette_ref
  family <- resolve_font_family()
  inch <- c(width_mm, height_mm) / 25.4
  pixels <- as.integer(round(inch * dpi))
  dims <- c(NA_integer_, NA_integer_)
  files <- paste0(basename(stem), ".", formats)
  devices <- character()
  for (i in seq_along(formats)) {
    format <- formats[i]
    target <- file.path(stage, files[i])
    cairo <- capabilities("cairo")
    devices[i] <- switch(format, png = if (cairo) "png(cairo)" else "png",
                         pdf = if (cairo) "cairo_pdf" else "pdf", svg = "svg")
    if (format == "png") {
      if (cairo) grDevices::png(target, pixels[1], pixels[2], res = dpi, bg = bg, type = "cairo", ...)
      else grDevices::png(target, pixels[1], pixels[2], res = dpi, bg = bg, ...)
    } else if (format == "pdf") {
      if (cairo) grDevices::cairo_pdf(target, inch[1], inch[2], family = family, bg = bg, ...)
      else grDevices::pdf(target, inch[1], inch[2], family = "Helvetica", bg = bg, ...)
    } else grDevices::svg(target, inch[1], inch[2], family = family, bg = bg, ...)
    device <- grDevices::dev.cur()
    tryCatch({
      # Pango can request a Fontconfig pattern before its asynchronous font
      # inventory is ready. Initialize the backend linked by this Cairo
      # device. FcInit is idempotent and takes no arguments.
      if (cairo && is.loaded("FcInit", PACKAGE = "cairo"))
        invisible(.C("FcInit", PACKAGE = "cairo"))
      graphics::par(family = family, font = 2)
      .draw_object(plot)
    },
             finally = grDevices::dev.off(device))
    if (format == "png") dims <- read_png_dims(target)
  }
  meta <- list(generated_at = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    r_version = as.character(getRversion()), device = if (length(devices) == 1) devices else as.list(setNames(devices, formats)),
    font_family = family, width_mm = width_mm, height_mm = height_mm, dpi = dpi,
    pixel_width = unname(dims[1]), pixel_height = unname(dims[2]), formats = I(formats),
    palette_ref = palette_ref, recipe_meta = recipe_meta, files = I(files))
  meta_name <- paste0(basename(stem), ".meta.json")
  jsonlite::write_json(meta, file.path(stage, meta_name), auto_unbox = TRUE, pretty = TRUE, null = "null", na = "null")
  for (name in c(files, meta_name)) {
    if (!file.rename(file.path(stage, name), file.path(folder, name))) stop("Cannot publish ", name)
  }
  invisible(meta)
}
