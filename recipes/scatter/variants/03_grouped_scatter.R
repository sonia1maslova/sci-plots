register_recipe("scatter","03_grouped_scatter","Structural and functional connectivity",120,98,.rose_cyan,
  draw=function(data,width_mm,p_value=NULL,xlab="Participation coefficient",ylab="Task selectivity") {
    d <- .scatter_rows(data)
    if (!"group" %in% names(d) || anyNA(d$group) || !setequal(unique(as.character(d$group)),c("SC","FC"))) stop("group must contain SC and FC.")
    d$group <- factor(d$group,levels=c("SC","FC"))
    if (!is.null(p_value) && !all(levels(d$group) %in% names(p_value))) stop("Name external p-values SC and FC.")
    groups <- split(d,d$group)
    xr <- range(d$x); yr <- range(d$y)
    ann <- data.frame(group=names(groups),x=xr[1]+diff(xr)*c(.04,.58),y=yr[1]-.30*diff(yr),
      label=vapply(names(groups),function(g) .scatter_stats(.scatter_rows(groups[[g]]),p_value[[g]]),character(1)))
    ggplot(d,aes(x,y,colour=group,fill=group)) +
      geom_smooth(method="lm",formula=y~x,alpha=.17,linewidth=.65) + geom_point(size=1.6,alpha=.82) +
      geom_text(data=ann,aes(label=label),parse=TRUE,fontface="bold",family=resolve_font_family(),
                size=compute_typo_tokens(width_mm)$annot_mm,hjust=0,vjust=0,show.legend=FALSE) +
      scale_color_yuhdua() + scale_fill_yuhdua() + labs(x=xlab,y=ylab,colour=NULL,fill=NULL) +
      theme_yuhdua(width_mm,legend.position="top")
  })
