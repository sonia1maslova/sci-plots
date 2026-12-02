register_recipe("circular","01_phase_rose","Preferred phase and mean resultant",100,98,.rose_cyan,
  default=TRUE,draw=function(data,width_mm,bins=24) {
    theta <- if(is.numeric(data)) data else data$phase
    theta <- theta[is.finite(theta)] %% (2*pi)
    n <- length(theta)
    if(n<5 || bins<4 || bins!=as.integer(bins)) stop("Need at least 5 phases in radians and 4 bins.")
    counts <- tabulate(pmin(bins,1+floor(theta/(2*pi)*bins)),nbins=bins)
    hist <- data.frame(x=((seq_len(bins)-.5)/bins)*360,y=counts)
    v <- mean(exp(1i*theta)); mrl <- Mod(v); z <- n*mrl^2
    # Rayleigh asymptotic series with finite-sample correction (unweighted angles).
    p <- exp(-z)*(1+(2*z-z^2)/(4*n)-(24*z-132*z^2+76*z^3-9*z^4)/(288*n^2))
    p <- max(0,min(1,p))
    label <- bquote(bolditalic(MRL) == bold(.(sprintf("%.2f",mrl))) * bold(",") ~ .(.p_call(p)))
    ymax <- max(counts)
    ggplot(hist,aes(x,y)) + geom_col(width=360/bins,fill="#45AECF",colour="white",linewidth=.28) +
      geom_hline(yintercept=pretty(c(0,ymax),3),colour="#E2E8F0",linewidth=.25) +
      annotate("segment",x=Arg(v)%%(2*pi)*180/pi,xend=Arg(v)%%(2*pi)*180/pi,
               y=0,yend=mrl*ymax,colour="#D6437E",linewidth=1.05,
               arrow=grid::arrow(type="closed",length=grid::unit(2.1,"mm"))) +
      scale_x_continuous(limits=c(0,360),breaks=c(0,90,180,270),labels=paste0(c(0,90,180,270),"°"),
                         expand=c(0,0)) +
      scale_y_continuous(limits=c(0,ymax*1.07),expand=c(0,0),oob=scales::squish) +
      coord_polar(start=0) + labs(x=NULL,y=NULL,caption=as.expression(list(label))) +
      theme_yuhdua(width_mm,axis.line=element_blank(),axis.ticks=element_blank(),axis.text.y=element_blank(),
                   plot.caption=element_text(hjust=.5,face="bold"))
  })
