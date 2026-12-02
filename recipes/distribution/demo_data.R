.demo_distribution <- function(variant=NULL) .seeded(719,function() {
  n <- 96
  g <- rep(.domains[1:4],each=n/4)
  baseline <- rnorm(n,rep(c(.30,.43,.56,.38),each=n/4),.09)
  data.frame(id=rep(seq_len(n),2),group=factor(rep(g,2),levels=.domains[1:4]),
    condition=factor(rep(c("Left","Right"),each=n),levels=c("Left","Right")),
    value=c(baseline,baseline+rnorm(n,.027,.064)))
})
.dist_rows <- function(data) {
  if (!all(c("group","value") %in% names(data)) || !is.numeric(data$value)) stop("Supply group and numeric value.")
  d <- data[is.finite(data$value) & !is.na(data$group),,drop=FALSE]
  if (all(c("id","condition") %in% names(d))) d <- stats::aggregate(value~group+id,d,mean)
  d$group <- if (is.factor(d$group)) droplevels(d$group) else factor(d$group,levels=unique(d$group))
  if (nlevels(d$group)>6 || any(table(d$group)<2)) stop("Use 1-6 groups with at least two observations each.")
  d
}
.dist_pal <- function(groups) {
  if (all(groups %in% .domains)) return(setNames(load_palette(.domains_key),.domains)[groups])
  setNames(load_palette(if(length(groups)==2) .rose_cyan else .domains_key,n=length(groups)),groups)
}
.bracket <- function(left,right,y,tip,p,width_mm) {
  stars <- p_to_stars(p)
  label <- if (nzchar(stars)) bquote(bold(.(stars)) ~ .(.p_call(p))) else .p_call(p)
  list(annotate("segment",x=c(left,left,right),xend=c(left,right,right),
                y=c(y-tip,y,y),yend=c(y,y,y-tip),linewidth=.35),
       annotate("text",x=(left+right)/2,y=y+tip*.48,label=.math_text(as.expression(list(label))),
                parse=TRUE,vjust=0,family=resolve_font_family(),fontface="bold",
                size=compute_typo_tokens(width_mm)$annot_mm))
}
