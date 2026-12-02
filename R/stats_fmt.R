# Thresholds are applied before conversion to printable decimal strings.
.p_threshold <- function(p) {
  if (!is.numeric(p) || any(!is.na(p) & (!is.finite(p) | p < 0 | p > 1))) stop("p must be in [0, 1] or NA.")
  ifelse(p < .001, 3L, ifelse(p < .01, 2L, ifelse(p < .05, 1L, 0L)))
}
p_to_stars <- function(p) c("", "*", "**", "***")[.p_threshold(p) + 1L]
fmt_p_text <- function(p) {
  level <- .p_threshold(p)
  ifelse(is.na(level), NA_character_, ifelse(level == 0, sprintf("p = %.3f", p),
         paste("p <", c("0.05","0.01","0.001")[pmax(1L,level)])))
}
.p_call <- function(p) {
  stopifnot(length(p) == 1)
  level <- .p_threshold(p)
  if (is.na(level)) return(quote(bolditalic(p) == bold("NA")))
  number <- if (level) c("0.05","0.01","0.001")[level] else sprintf("%.3f", p)
  call(if (level) "<" else "==", quote(bolditalic(p)), bquote(bold(.(number))))
}
fmt_p_expr <- function(p) as.expression(list(.p_call(p)))
.r_call <- function(r, digits) bquote(bolditalic(r) == bold(.(sprintf("%.*f", digits, r))))
fmt_r_expr <- function(r, digits = 2) as.expression(list(.r_call(r, digits)))
fmt_rp_expr <- function(r, p, digits = 2) as.expression(list(bquote(atop(.(.r_call(r, digits)), .(.p_call(p))))))
fmt_path_expr <- function(path = "c", value = NULL, index = NULL, prime = FALSE, digits = 2,
                          p = NULL, show_stars = TRUE) {
  stopifnot(length(path) == 1L, path %in% c("a","b","c"))
  symbol <- bquote(bolditalic(.(as.name(path))))
  if (!is.null(index)) symbol <- bquote(.(symbol)[bold(.(as.character(index)))])
  if (prime) symbol <- bquote(.(symbol) * bold("\u2032"))
  if (!is.null(value)) {
    number <- sprintf("%.*f", digits, value)
    if (show_stars && !is.null(p)) {
      stopifnot(length(p) == 1L)
      stars <- p_to_stars(p)
      if (!is.na(stars)) number <- paste0(number, stars)
    }
    symbol <- bquote(.(symbol) == bold(.(number)))
  }
  as.expression(list(symbol))
}
fmt_beta_ci <- function(beta, lower, upper, p = NULL, digits = 2) {
  fmt <- function(x) sprintf("%.*f", digits, x)
  result <- paste0(fmt(beta), " [", fmt(lower), ", ", fmt(upper), "]")
  if (is.null(p)) result else paste0(result, p_to_stars(p))
}
.math_text <- function(expr) paste(deparse(expr[[1]], width.cutoff = 500L), collapse = "")
