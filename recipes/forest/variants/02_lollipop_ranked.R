register_recipe("forest","02_lollipop_ranked","Ranked behavioral effects",120,84,.domains_key,
  draw=function(data,width_mm,xlab="Standardized effect") {
    d <- data
    if(!all(c("beta","label","domain") %in% names(d)) || !all(d$domain %in% .domains) ||
       any(!is.finite(d$beta))) stop("Supply beta, label and one of the six domain names.")
    d <- d[order(d$beta),,drop=FALSE]
    d$y <- seq_len(nrow(d))
    limits <- range(0,d$beta); span <- max(diff(limits),.1)
    pad <- .08*span
    d$label_x <- d$beta + ifelse(d$beta < 0,-pad,pad)
    d$label_hjust <- ifelse(d$beta < 0,1,0)
    ggplot(d,aes(beta,y)) + geom_vline(xintercept=0,colour="black",linewidth=.4) +
      geom_segment(aes(x=0,xend=beta,yend=y,colour=domain),linewidth=1.0) +
      geom_point(aes(fill=domain),shape=21,stroke=.36,size=3.1) +
      geom_label(aes(x=label_x,hjust=label_hjust,label=sprintf("%.2f",beta)),
                fill="white",linewidth=0,label.padding=grid::unit(.14,"mm"),label.r=grid::unit(0,"mm"),
                family=resolve_font_family(),fontface="bold",size=compute_typo_tokens(width_mm)$annot_mm) +
      scale_colour_manual(values=setNames(load_palette(.domains_key),.domains),guide="none") +
      scale_fill_manual(values=setNames(load_palette(.domains_key),.domains),guide="none") +
      scale_y_continuous(breaks=d$y,labels=d$label,expand=expansion(add=.6)) +
      coord_cartesian(xlim=limits+c(-.32,.30)*span) + labs(x=xlab,y=NULL) + theme_yuhdua(width_mm)
  })
