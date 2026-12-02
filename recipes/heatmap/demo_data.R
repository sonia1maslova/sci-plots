.demo_heatmap <- function(variant = NULL) .seeded(112, function() {
  if (identical(variant, "02_circular_sectors")) {
    sector <- rep(c("TY7","TY17","AS400Y17","MG360J12","EG17"), c(7,17,17,12,17))
    items <- unlist(lapply(table(factor(sector, levels = unique(sector))), function(n) sprintf("N%02d",seq_len(n))), use.names = FALSE)
    ring <- seq_len(11)
    peaks <- sample(ring, 70, replace = TRUE)
    mat <- .08 + .57 * exp(-outer(ring, peaks, "-")^2 / 5) + matrix(runif(770,0,.13),11)
    dimnames(mat) <- list(paste("Cluster",ring), items)
    p <- matrix(runif(770),11) * (1 - mat)^4
    dimnames(p) <- dimnames(mat)
    return(list(matrix = mat, p = p, group = sector, limits = c(0,.8), metric = "Dice"))
  }
  modules <- c("VIS","SM","DAN","DMN")
  group <- rep(modules, each = 4)
  shared <- matrix(rnorm(96*4),96)
  shared[,4] <- -.45*shared[,1] + .88*shared[,4]
  signals <- shared[,rep(1:4, each = 4)] + matrix(rnorm(96*16,sd = .72),96)
  colnames(signals) <- paste0(rep(c("V","S","A","D"),each = 4),1:4)
  mat <- stats::cor(signals)
  p <- 2 * stats::pt(-abs(mat)*sqrt(94/pmax(1-mat^2,1e-12)),94)
  diag(p) <- NA_real_
  list(matrix = mat, p = p, group = group, limits = c(-1,1), metric = "r")
})
.hm_input <- function(data, square = TRUE) {
  if (is.matrix(data)) data <- list(matrix = data)
  m <- data$matrix
  if (!is.matrix(m) || !is.numeric(m) || !all(is.finite(m)) || any(dim(m)<1)) stop("matrix must be a finite numeric matrix.")
  if (is.null(rownames(m))) rownames(m) <- paste0("R",seq_len(nrow(m)))
  if (is.null(colnames(m))) colnames(m) <- if (ncol(m) == nrow(m)) rownames(m) else paste0("N",seq_len(ncol(m)))
  if (square && (ncol(m) != nrow(m) || !identical(rownames(m), colnames(m)))) stop("Use a square matrix with matching row and column labels.")
  p <- data$p
  if (is.null(p)) p <- matrix(NA_real_, nrow(m), ncol(m))
  if (!is.matrix(p) || !identical(dim(m),dim(p))) stop("p and matrix must have the same dimensions.")
  if ((!is.null(rownames(p)) && !identical(rownames(p),rownames(m))) ||
      (!is.null(colnames(p)) && !identical(colnames(p),colnames(m)))) stop("p labels must match matrix labels in order.")
  .p_threshold(as.numeric(p))
  group <- data$group
  if (is.null(group)) group <- rep("Network",ncol(m))
  if (length(group) != ncol(m) || anyNA(group)) stop("Supply one nonmissing group per matrix column.")
  group <- factor(group, levels = unique(as.character(group)))
  idx <- order(group)
  rows <- if (nrow(m) == ncol(m) && identical(rownames(m), colnames(m))) idx else seq_len(nrow(m))
  limits <- data$limits
  if (is.null(limits)) limits <- if (square || min(m)<0) c(-1,1)*max(1,abs(m)) else c(0,max(1,m))
  if (length(limits)!=2 || any(!is.finite(limits)) || diff(limits)<=0 || any(m<limits[1] | m>limits[2])) stop("Invalid colour limits.")
  list(matrix = m[rows,idx,drop=FALSE], p = p[rows,idx,drop=FALSE], group = group[idx],
       limits = limits, metric = if (is.null(data$metric)) "Effect" else data$metric)
}
.hm_cells <- function(d) {
  nr <- nrow(d$matrix)
  transform(expand.grid(row = seq_len(nr), x = seq_len(ncol(d$matrix))),
            y = nr-row+1L, value = as.vector(d$matrix), p = as.vector(d$p))
}
.hm_axes <- function(d, width_mm, clip = "on") {
  n <- nrow(d$matrix)
  list(scale_x_continuous(breaks = seq_len(n), labels = colnames(d$matrix), expand = c(0,0)),
       scale_y_continuous(breaks = seq_len(n), labels = rev(rownames(d$matrix)), expand = c(0,0)),
       coord_fixed(xlim = c(.5,n+.5), ylim = c(.5,n+.5), expand = FALSE, clip = clip),
       labs(x = NULL,y = NULL), theme_yuhdua(width_mm),
       theme(axis.text.x = element_text(angle = 45,hjust = 1), axis.ticks = element_blank(),
             legend.margin = margin(0,0,0,1,unit="mm"), legend.box.spacing = grid::unit(1,"mm")))
}
.hm_scale <- function(d, width_mm) {
  lim <- max(abs(d$limits))
  title <- if (identical(d$metric, "r")) expression(bolditalic(r)) else d$metric
  scale_fill_colormap_yuhdua(limits = c(-lim,lim), breaks = c(-lim,0,lim),
                             guide = guide_colorbar_yuhdua(title, width_mm))
}
