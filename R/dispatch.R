.recipes <- new.env(parent = emptyenv())
.rose_cyan <- "2_colors/04_rose_cyan"
.domains_key <- "6_colors/01_behavior_domains"
.domains <- c("Cognition", "Alertness", "Motor", "Personality", "Emotion", "Sensory")
.seeded <- function(seed, fn) {
  had_seed <- exists(".Random.seed", .GlobalEnv, inherits = FALSE)
  if (had_seed) old_seed <- .GlobalEnv$.Random.seed
  on.exit(if (had_seed) assign(".Random.seed", old_seed, .GlobalEnv)
          else if (exists(".Random.seed", .GlobalEnv, inherits = FALSE)) rm(".Random.seed", envir = .GlobalEnv))
  set.seed(seed)
  fn()
}
register_recipe <- function(family, variant, title, width_mm, height_mm, palette_ref, draw, default = FALSE) {
  key <- paste(family, variant, sep = "/")
  if (exists(key, .recipes, inherits = FALSE)) stop("Duplicate recipe: ", key)
  meta <- list(family = family, variant = variant, title = title, width_mm = width_mm,
               height_mm = height_mm, palette_ref = palette_ref, default = default)
  record <- c(meta, list(draw = function(data, width_mm = meta$width_mm, ...) {
    p <- draw(data, width_mm = width_mm, ...)
    attr(p, "rpk_meta") <- utils::modifyList(meta, list(width_mm = width_mm))
    p
  }))
  assign(key, record, .recipes)
  invisible(record)
}
list_recipes <- function(family = NULL) {
  records <- as.list(.recipes, all.names = TRUE, sorted = TRUE)
  df <- do.call(rbind, lapply(records, function(r) as.data.frame(r[names(r) != "draw"])))
  rownames(df) <- NULL
  if (is.null(family)) df else df[df$family == family, , drop = FALSE]
}
get_recipe <- function(family, variant = NULL) {
  if (is.null(variant)) {
    choices <- list_recipes(family)
    variant <- choices$variant[choices$default]
  }
  key <- paste(family, variant, sep = "/")
  if (length(key) != 1 || !exists(key, .recipes, inherits = FALSE)) stop("Unknown recipe: ", paste(key, collapse = ", "))
  get(key, .recipes, inherits = FALSE)
}
load_demo_data <- function(family, variant = NULL) {
  get_recipe(family, variant)
  get(paste0(".demo_",family), envir = environment(load_demo_data))(variant)
}
render_recipe <- function(family, variant = NULL, data = NULL, width_mm = NULL, height_mm = NULL,
                          out_path = NULL, dpi = 300, formats = "png", ...) {
  r <- get_recipe(family, variant)
  if (is.null(width_mm)) width_mm <- r$width_mm
  if (is.null(height_mm)) height_mm <- r$height_mm
  if (is.null(data)) data <- load_demo_data(family, r$variant)
  plot <- r$draw(data, width_mm, ...)
  attr(plot, "rpk_meta")$height_mm <- height_mm
  if (!is.null(out_path)) save_pub_plot(plot, out_path, width_mm, height_mm, dpi, formats)
  plot
}
# Wrap a nested patchwork as a single panel so its title/tag stays with it.
.as_panel <- function(p) if (inherits(p, "patchwork")) patchwork::wrap_elements(full = p) else p
.mixed_panels <- function(plots, labels, ncol, width_mm) as_rpk_draw_fn(function() {
  settings <- graphics::par(no.readonly = TRUE)
  on.exit(graphics::par(settings))
  graphics::par(mar = rep(0,4))
  graphics::plot.new()
  grid::grid.rect(gp = grid::gpar(fill = "#FFFFFF", col = NA))
  nr <- ceiling(length(plots) / ncol)
  head <- min(0.24/nr, 6 / (grDevices::dev.size("in")[2] * 25.4))
  for (i in seq_along(plots)) {
    col <- (i-1) %% ncol
    row <- (i-1) %/% ncol
    x0 <- col/ncol; x1 <- (col+1)/ncol
    y1 <- 1-row/nr; y0 <- 1-(row+1)/nr
    p <- plots[[i]]
    upper <- y1-head
    if (inherits(p, "rpk_draw_fn")) {
      graphics::par(fig = c(x0,x1,y0,upper), mar = rep(0,4), new = TRUE)
      p()
    } else {
      vp <- grid::viewport(x = (x0+x1)/2, y = (y0+upper)/2,
                           width = x1-x0, height = upper-y0, clip = "on")
      print(p, vp = vp)
    }
  }
  # Base graphics leaves its last figure's clip region on the device. Push
  # an explicit page-sized clip before painting the common header layer.
  grid::pushViewport(grid::viewport(clip = "on"))
  on.exit(grid::popViewport(), add = TRUE)
  positions <- seq_along(plots)-1L
  grid::grid.text(labels, x = (positions %% ncol)/ncol + .012,
    y = 1-(positions %/% ncol)/nr-head/2, just = "left",
    gp = grid::gpar(fontfamily = resolve_font_family(), fontface = "bold", col = "#000000",
                    fontsize = compute_typo_tokens(width_mm/ncol)$title_pt))
})
compare_variants <- function(family, data = NULL, variants = "all", ncol = 2, width_mm = 180,
                             height_mm = NULL, out_path = NULL, dpi = 300, formats = "png", ...) {
  choices <- list_recipes(family)
  if (identical(variants, "all")) variants <- choices$variant
  stopifnot(length(variants) > 0L, all(variants %in% choices$variant),
            length(ncol) == 1L, is.finite(ncol), ncol >= 1, ncol == floor(ncol))
  ncol <- min(ncol, length(variants))
  if (is.null(data)) data <- load_demo_data(family)
  if (is.null(height_mm)) height_mm <- ceiling(length(variants)/ncol) * (width_mm/ncol * .92 + 6)
  panels <- lapply(variants, function(v) render_recipe(family, v, data, width_mm/ncol, ...))
  labels <- paste0(LETTERS[seq_along(variants)], "  ", variants,
                   ifelse(variants %in% choices$variant[choices$default], " \u2605", ""))
  if (any(vapply(panels, inherits, logical(1), "rpk_draw_fn"))) {
    plot <- .mixed_panels(panels, labels, ncol, width_mm)
  } else {
    items <- Map(function(p, label) .as_panel(p) + labs(title = label) +
        theme(plot.title = element_text(family = resolve_font_family(), face = "bold", colour = "#000000",
                                        size = compute_typo_tokens(width_mm/ncol)$title_pt)), panels, labels)
    plot <- patchwork::wrap_plots(items, ncol = ncol)
  }
  attr(plot, "rpk_meta") <- list(family = family, variants = I(variants), shared_input = TRUE,
                                 width_mm = width_mm, height_mm = height_mm,
                                 palette_ref = unique(choices$palette_ref[match(variants, choices$variant)]))
  if (!is.null(out_path)) save_pub_plot(plot, out_path, width_mm, height_mm, dpi, formats)
  plot
}
