resolve_font_family <- local({
  cache <- new.env(parent = emptyenv())
  function(family = "Arial") {
    if (is.null(family) || !capabilities("cairo")) return("sans")
    if (family %in% c("sans", "serif", "mono")) return(family)
    if (!exists(family, cache, inherits = FALSE)) {
      match_font <- Sys.which("fc-match")
      available <- if (nzchar(match_font)) {
        found <- system2(match_font, c("-f", shQuote("%{family}"), shQuote(family)), stdout = TRUE)
        tolower(family) %in% trimws(strsplit(tolower(paste(found, collapse = "")), ",")[[1]])
      } else if (.Platform$OS.type == "windows") {
        family == "Arial" && file.exists(file.path(Sys.getenv("WINDIR"), "Fonts", "arial.ttf"))
      } else FALSE
      assign(family, if (available) family else "sans", cache)
    }
    get(family, cache, inherits = FALSE)
  }
})
pt_to_gg_text <- function(pt) pt / ggplot2::.pt
# R graphics line width units are 1/96 inch, whereas points are 1/72 inch.
pt_to_gg_lwd <- function(pt) pt * (96 / 72) / ggplot2::.pt
compute_typo_tokens <- function(width_mm = 85, scale = 1.0) {
  stopifnot(length(width_mm) == 1, is.finite(width_mm), width_mm > 0,
            length(scale) == 1, is.finite(scale), scale > 0)
  values <- if (width_mm <= 95) c(9.5,8.5,7.5,8,7.2,7.8,11,.85,.75,1.4)
    else if (width_mm <= 145) c(10.5,9.5,8.2,8.8,7.8,8.5,12,.95,.85,1.6)
    else c(11.5,10.5,9,9.5,8.5,9,13,1.05,.90,1.8)
  names(values) <- c("title_pt","axis_title_pt","axis_text_pt","legend_title_pt","legend_text_pt",
                     "annot_pt","tag_pt","axis_lwd_pt","tick_lwd_pt","tick_len_mm")
  t <- as.list(values * scale)
  t$axis_lwd <- pt_to_gg_lwd(t$axis_lwd_pt)
  t$tick_lwd <- pt_to_gg_lwd(t$tick_lwd_pt)
  t$annot_mm <- pt_to_gg_text(t$annot_pt)
  t
}
theme_yuhdua <- function(width_mm = 85, scale = 1, family = "Arial", ...) {
  t <- compute_typo_tokens(width_mm, scale)
  face <- function(pt, ...) element_text(size = pt, face = "bold", colour = "#000000", ...)
  white <- element_rect(fill = "#FFFFFF", colour = NA)
  base <- theme_classic(base_size = t$axis_text_pt, base_family = resolve_font_family(family)) +
    theme(text = face(t$axis_text_pt, family = resolve_font_family(family)),
          title = face(t$title_pt), plot.title = face(t$title_pt, hjust = 0),
          plot.subtitle = face(t$annot_pt), plot.caption = face(t$legend_text_pt),
          plot.tag = face(t$tag_pt), strip.text = face(t$axis_text_pt),
          axis.title = face(t$axis_title_pt), axis.text = face(t$axis_text_pt),
          legend.title = face(t$legend_title_pt), legend.text = face(t$legend_text_pt),
          panel.border = element_blank(), panel.grid = element_blank(),
          axis.line = element_line(colour = "#000000", linewidth = t$axis_lwd),
          axis.ticks = element_line(colour = "#000000", linewidth = t$tick_lwd),
          axis.ticks.length = grid::unit(t$tick_len_mm, "mm"),
          panel.background = white, plot.background = white, legend.key = white,
          legend.background = white, legend.box.background = white,
          plot.margin = margin(3, 3, 3, 3, unit = "mm"))
  base + theme(...)
}
guide_colorbar_yuhdua <- function(title = NULL, width_mm = 85, direction = "vertical", ...) {
  t <- compute_typo_tokens(width_mm)
  vertical <- match.arg(direction, c("vertical","horizontal")) == "vertical"
  line <- element_line(colour = "#000000", linewidth = t$tick_lwd)
  guide_colourbar(title = title, direction = direction, ...,
    theme = theme(legend.key.width = grid::unit(if (vertical) 2.5 else 22, "mm"),
                  legend.key.height = grid::unit(if (vertical) 22 else 2.5, "mm"),
                  legend.frame = element_rect(colour = "#000000", fill = NA, linewidth = t$tick_lwd),
                  legend.ticks = line, legend.ticks.length = grid::unit(0.65,"mm"),
                  legend.title = element_text(face = "bold", size = t$legend_title_pt, colour = "#000000"),
                  legend.text = element_text(face = "bold", size = t$legend_text_pt, colour = "#000000")))
}
