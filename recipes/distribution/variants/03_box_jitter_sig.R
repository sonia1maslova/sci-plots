register_recipe("distribution","03_box_jitter_sig","Domain contrasts",120,95,.domains_key,
  draw=function(data,width_mm,ylab="Behavioral score",comparisons=NULL) {
    d <- .dist_rows(data)
    groups <- levels(d$group)
    if(is.null(comparisons)) comparisons <- if(length(groups)>1) list(groups[c(1,length(groups))]) else list()
    yr <- range(d$value); span <- max(diff(yr),.01)
    p <- ggplot(d,aes(as.integer(group),value,fill=group)) +
      geom_boxplot(aes(group=group),width=.47,linewidth=.42,outlier.shape=NA,alpha=.65) +
      geom_point(shape=21,size=1.4,stroke=.22,alpha=.8,position=position_jitter(width=.13,height=0,seed=67)) +
      scale_fill_manual(values=.dist_pal(groups),guide="none") +
      scale_x_continuous(breaks=seq_along(groups),labels=groups,expand=expansion(add=.5)) +
      labs(x=NULL,y=ylab) + theme_yuhdua(width_mm)
    for(i in seq_along(comparisons)) {
      pair <- comparisons[[i]]
      if(length(pair)!=2 || !all(pair %in% groups) || pair[1]==pair[2]) stop("Invalid comparison.")
      test <- stats::t.test(d$value[d$group==pair[1]],d$value[d$group==pair[2]])
      p <- p + .bracket(match(pair[1],groups),match(pair[2],groups),yr[2]+(.08+.17*(i-1))*span,
                        .025*span,test$p.value,width_mm)
    }
    p + coord_cartesian(ylim=c(yr[1]-.05*span,yr[2]+(.08+.17*length(comparisons))*span))
  })
