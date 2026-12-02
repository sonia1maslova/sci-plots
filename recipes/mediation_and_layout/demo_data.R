.demo_mediation_and_layout <- function(variant=NULL) .seeded(204,function() {
  n <- 180
  x <- rnorm(n)
  sc <- .53*x+rnorm(n,sd=.8)
  fc <- .41*x+rnorm(n,sd=.85)
  y <- .17*x+.38*sc+.29*fc+rnorm(n,sd=.7)
  outcome <- stats::coef(stats::lm(y~x+sc+fc))
  list(a=unname(c(stats::coef(stats::lm(sc~x))[2],stats::coef(stats::lm(fc~x))[2])),
       b=unname(outcome[c("sc","fc")]),direct=unname(outcome["x"]),
       total=unname(stats::coef(stats::lm(y~x))[2]),nodes=c("Exposure","SC","FC","Outcome"),
       # Illustrative p values supplied for the gallery typography example.
       p_a1=.0002,p_b1=.0001,p_a2=.0003,p_b2=.002,p_cprime=.032,p_c=.0001,
       panels=list(heatmap=.demo_heatmap(),scatter=.demo_scatter(),
                   distribution=.demo_distribution(),forest=.demo_forest()))
})
