register_recipe("mediation_and_layout","01_parallel_mediation","Parallel mediation",180,93,.rose_cyan,
  default=TRUE,draw=function(data,width_mm,show_stars=TRUE) {
    a <- data$a; b <- data$b; direct <- data$direct; total <- data$total
    if(length(a)!=2 || length(b)!=2 || length(direct)!=1 || length(total)!=1 ||
       any(!is.finite(c(a,b,direct,total)))) stop("Supply a and b (two each), direct and total (one each).")
    nodes <- if(is.null(data$nodes)) c("Exposure","SC","FC","Outcome") else data$nodes
    stopifnot(length(nodes)==4)
    t <- compute_typo_tokens(width_mm)
    arrow <- grid::arrow(type="closed",length=grid::unit(2,"mm"))
    seg <- data.frame(x=c(.220,.602,.220,.602,.224),y=c(.600,.796,.490,.286,.548),
                      xend=c(.398,.780,.398,.780,.776),yend=c(.796,.600,.286,.490,.548))
    p <- ggplot() + geom_segment(data=seg,aes(x,y,xend=xend,yend=yend),linewidth=.52,
                                 lineend="round",arrow=arrow) +
      coord_cartesian(xlim=c(0,1),ylim=c(0,1),expand=FALSE) + labs(x=NULL,y=NULL) +
      theme_yuhdua(width_mm,axis.line=element_blank(),axis.ticks=element_blank(),axis.text=element_blank())
    centres <- data.frame(x=c(.12,.50,.50,.88),y=c(.548,.84,.245,.548),
                          colour=c("black","#D6437E","#45AECF","black"))
    for(i in seq_along(nodes)) {
      x <- centres$x[i]; y <- centres$y[i]
      node <- grid::roundrectGrob(r=grid::unit(2,"mm"),
        gp=grid::gpar(fill="white",col=centres$colour[i],lwd=1.55))
      p <- p + annotation_custom(node,xmin=x-.090,xmax=x+.090,ymin=y-.060,ymax=y+.060) +
        annotate("text",x=x,y=y,label=nodes[i],family=resolve_font_family(),fontface="bold",
                 size=pt_to_gg_text(t$axis_title_pt))
    }
    effects <- list(fmt_path_expr("a",a[1],1,p=data[["p_a1"]],show_stars=show_stars),fmt_path_expr("b",b[1],1,p=data[["p_b1"]],show_stars=show_stars),
                    fmt_path_expr("a",a[2],2,p=data[["p_a2"]],show_stars=show_stars),fmt_path_expr("b",b[2],2,p=data[["p_b2"]],show_stars=show_stars),
                    fmt_path_expr("c",direct,prime=TRUE,p=data[["p_cprime"]],show_stars=show_stars),fmt_path_expr("c",total,p=data[["p_c"]],show_stars=show_stars))
    labels <- data.frame(x=c(.285,.715,.285,.715,.50,.50),y=c(.771,.771,.327,.327,.605,.478),
                         label=vapply(effects,.math_text,character(1)))
    indirect <- a*b
    mediated <- if(total==0) "undefined" else sprintf("%.1f%%",100*sum(indirect)/total)
    summary <- sprintf("Indirect %s  %.2f      Indirect %s  %.2f      Total Indirect  %.2f      %% Mediated  %s",
                       nodes[2],indirect[1],nodes[3],indirect[2],sum(indirect),mediated)
    p + geom_text(data=labels,aes(x,y,label=label),parse=TRUE,fontface="bold",family=resolve_font_family(),
                  size=t$annot_mm) +
      annotate("segment",x=.035,xend=.965,y=.122,yend=.122,linewidth=.3) +
      annotate("text",x=.5,y=.052,label=summary,fontface="bold",family=resolve_font_family(),
               size=pt_to_gg_text(min(t$annot_pt,width_mm/17.5)))
  })
