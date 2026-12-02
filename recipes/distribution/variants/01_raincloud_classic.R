register_recipe("distribution","01_raincloud_classic","Behavioral score distributions",120,82,.domains_key,
  default=TRUE,draw=function(data,width_mm,xlab="Behavioral score") {
    d <- .dist_rows(data)
    d$pos <- nlevels(d$group)+1L-as.integer(d$group)
    clouds <- do.call(rbind,lapply(split(d,d$group),function(g) {
      den <- stats::density(g$value,from=min(g$value),to=max(g$value),n=160)
      base <- g$pos[1]+.065
      data.frame(x=c(den$x,rev(den$x)),y=c(base+.33*den$y/max(den$y),rep(base,length(den$x))),group=g$group[1])
    }))
    d$strip <- d$pos - .seeded(123,function() runif(nrow(d),.13,.32))
    ggplot(d,aes(fill=group)) +
      geom_polygon(data=clouds,aes(x,y,group=group),colour="black",linewidth=.24,alpha=.8) +
      geom_boxplot(aes(x=value,y=pos,group=group),orientation="y",width=.10,
                   linewidth=.34,outlier.shape=NA,colour="black") +
      geom_point(aes(value,strip),shape=21,size=1.25,stroke=.18,alpha=.78) +
      scale_fill_manual(values=.dist_pal(levels(d$group)),guide="none") +
      scale_y_continuous(breaks=seq_len(nlevels(d$group)),labels=rev(levels(d$group)),
                         expand=expansion(add=.5)) +
      labs(x=xlab,y=NULL) + theme_yuhdua(width_mm)
  })
