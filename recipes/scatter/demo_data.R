.demo_scatter <- function(variant=NULL) .seeded(268,function() {
  group <- factor(rep(c("SC","FC"),each=54),levels=c("SC","FC"))
  x <- .47 + .13*stats::rnorm(108)
  y <- .33 + ifelse(group=="SC",.32,.64)*(x-.47) + ifelse(group=="SC",0,.09) + stats::rnorm(108,sd=.071)
  data.frame(x=x,y=y,group=group)
})
.scatter_rows <- function(data) {
  if (!all(c("x","y") %in% names(data))) stop("Supply numeric columns x and y.")
  if (!is.numeric(data$x) || !is.numeric(data$y)) stop("x and y must be numeric.")
  d <- data[is.finite(data$x) & is.finite(data$y),,drop=FALSE]
  if (nrow(d)<3 || !stats::sd(d$x) || !stats::sd(d$y)) stop("Need three complete, nonconstant observations.")
  d
}
.scatter_stats <- function(d,p_value=NULL) {
  test <- stats::cor.test(d$x,d$y,method="pearson")
  p <- if (is.null(p_value)) test$p.value else p_value
  .math_text(fmt_rp_expr(unname(test$estimate),p))
}
.scatter_base <- function(d,width_mm,p_value=NULL,xlab="Participation coefficient",ylab="Task selectivity") {
  xr <- scales::expand_range(range(d$x),mul=.045)
  yr <- range(d$y)
  # Reserve a statistics band below the observations and confidence ribbon.
  fit <- stats::lm(y~x,d)
  conf <- stats::predict(fit,newdata=data.frame(x=range(d$x)),interval="confidence")
  yr <- range(yr,conf)
  span <- diff(yr)
  yr <- yr+c(-.35,.06)*span
  p <- ggplot(d,aes(x,y)) +
    geom_smooth(method="lm",formula=y~x,colour="black",fill="#B7B7B7",alpha=.40,linewidth=.58) +
    geom_point(colour="#45AECF",alpha=.88,size=1.65,stroke=0) +
    annotate("text",x=xr[2]-.025*diff(xr),y=yr[1]+.025*diff(yr),
             label=.scatter_stats(d,p_value),parse=TRUE,hjust=1,vjust=0,
             family=resolve_font_family(),fontface="bold",size=compute_typo_tokens(width_mm)$annot_mm) +
    coord_cartesian(xlim=xr,ylim=yr,expand=FALSE) + labs(x=xlab,y=ylab) + theme_yuhdua(width_mm)
  list(plot=p,x=xr,y=yr)
}
