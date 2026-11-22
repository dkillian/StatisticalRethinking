# Statistical Rethinking
# Chapter 13
# Multilevel tadpoles

# prep ---- 

data(reedfrogs)
str(reedfrogs)

d <- reedfrogs %>%
  mutate(tank=1:nrow(reedfrogs),
         pred=factor(pred), # ifelse(pred=="yes", 1,0),
         large=ifelse(size=="big", 1,0)) %>%
  select(tank, density, pred, large, 
         surv, propsurv)

rm(reedfrogs)

str(d)
levels(d$size)
frq(d$density)
frq(d$size)
frq(d$large)

# DESCRIPTIVES ---- 

lapply(d[,2:4], frq)

otL <- lapply(d, class)
otL

otS <- d %>%
  sapply(class)

otS

otM <- d %>%
  map_chr(., class)

otM

# univariate ---- 

names(d)

univar <- tibble(
  Variable=names(d),
  Type=map_chr(d, class),
  Label = c(
    "Tank",
    "Initial density",
    "Predator presence",
    "Initial larvae size",
    "Survivors",
    "Survival proportion"),
  Description = c(
    "Experimental unit (tank ID)",
    "Number of tadpoles added at start",
    "Predator added to tank",
    "Small or large larvae size",
    "Number of tadpoles surviving",
    "Survivors divided by initial density"),
  Summary = c(
    paste0("48 tanks"),
    paste("16 tanks each of 10, 25, and 35 tadpoles"),
    paste0(
      sum(d$pred == "no"), " tanks without predator, ",
      sum(d$pred == "pred"), " tanks with predator"
    ),
    paste("24 tanks with small tadpoles, 24 tanks with large tadpoles"),
    paste0(
      "Min: ", min(d$surv),
      ", Mean: ", round(mean(d$surv), 1),
      ", Max: ", max(d$surv)
    ),
    paste0(
      "Min: ", round(min(d$propsurv), 2),
      ", Mean: ", round(mean(d$propsurv), 2),
      ", Max: ", round(max(d$propsurv), 2)
    )
    #paste0(
    #  "Mean: ", round(mean(d$large), 2),
    #  ", Mean_sd: ", round(std.error(d$large), 3)
    #)
    #paste0(
    #  sum(d$size == "small"), " small survivors; ",
    #  sum(d$size == "big"), " big survivors"
    #)
  )
)

univar

write.csv(univar, "tables/reedfrogs univariate summary.csv",
          row.names=F)

univar <- read_csv("tables/reedfrogs univariate summary.csv")

# multivariate ---- 

mvar <- d %>%
  group_by(density, pred, large) %>%
  summarise(tanks=n(),
            survived = mean(surv),
            surv_se = std.error(surv),
            prop_survived = mean(propsurv),
            se_prop = std.error(propsurv))
            #big = mean(large),
            #big_se = std.error(large))

mvar

write.csv(mvar, "tables/reedfrogs multivariate summary.csv",
          row.names=F)

mvar <- read_csv("tables/reedfrogs multivariate summary.csv")

ggplot(mvar, aes(density, prop_survived, color=as.factor(large))) + 
  geom_point() + 
  facet_wrap(~density) + 
  scale_x_continuous(limits=c(8, 40),
                     breaks=c(10,25,35)) + 
  faceted

# Diagram ---- 

library(DiagrammeR)

grViz("
digraph reedfrogs_dag {
  
  # Graph settings
  graph [rankdir=LR, bgcolor=transparent]
  
  # Node definitions
  node [shape=plaintext, fontsize=14]
  
  Density [label='Density']
  Pred [label='Predators']
  Size [label='Size']
  Surv [label='Survival']
  Tank [label='Tank\n(unobserved)', style=dashed]
  
  # Edges (causal relationships)
  Density -> Surv
  Pred -> Surv
  Size -> Surv
  Tank -> Surv
  
  # Styling
  edge [color=gray40, penwidth=1.5]
}
")

# raw outcomes as diagram ---- 

grViz("
digraph experimental_tree {
  
  graph [rankdir=LR bgcolor=transparent, splines=ortho]
  
  node [shape=box, fontsize=11, style='filled,rounded']
  
  # Root
  root [label='Reedfrogs\nExperiment', fillcolor='lightblue', fontsize=12]
  
  # Density levels
  d10 [label='Density = 10', fillcolor='lightyellow']
  d25 [label='Density = 25', fillcolor='lightyellow']
  d35 [label='Density = 35', fillcolor='lightyellow']
  
  # Size levels (for each density)
  d10_small [label='Small', fillcolor='lightcyan']
  d10_large [label='Large', fillcolor='lightcyan']
  d25_small [label='Small', fillcolor='lightcyan']
  d25_large [label='Large', fillcolor='lightcyan']
  d35_small [label='Small', fillcolor='lightcyan']
  d35_large [label='Large', fillcolor='lightcyan']
  
  # Predator levels and outcomes
  d10_small_no [label='No pred\nSurv = 0.925', fillcolor='aliceblue', shape=box]
  d10_small_pred [label='Predators\nSurv = 0.750', fillcolor='lightpink', shape=box]
  d10_large_no [label='No pred\nSurv = 0.900', fillcolor='aliceblue', shape=box]
  d10_large_pred [label='Predators\nSurv = 0.650', fillcolor='lightpink', shape=box]
  
  d25_small_no [label='No pred\nSurv = 0.900', fillcolor='aliceblue', shape=box]
  d25_small_pred [label='Predators\nSurv = 0.510', fillcolor='lightpink', shape=box]
  d25_large_no [label='No pred\nSurv = 0.940', fillcolor='aliceblue', shape=box]
  d25_large_pred [label='Predators\nSurv = 0.320', fillcolor='lightpink', shape=box]
  
  d35_small_no [label='No pred\nSurv = 0.936', fillcolor='aliceblue', shape=box]
  d35_small_pred [label='Predators\nSurv = 0.586', fillcolor='lightpink', shape=box]
  d35_large_no [label='No pred\nSurv = 0.936', fillcolor='aliceblue', shape=box]
  d35_large_pred [label='Predators\nSurv = 0.307', fillcolor='lightpink', shape=box]
  
  # Edges - First level
  root -> {d10 d25 d35}
  
  # Second level - size
  d10 -> {d10_small d10_large}
  d25 -> {d25_small d25_large}
  d35 -> {d35_small d35_large}
  
  # Third level - predators and outcomes
  d10_small -> {d10_small_no d10_small_pred}
  d10_large -> {d10_large_no d10_large_pred}
  d25_small -> {d25_small_no d25_small_pred}
  d25_large -> {d25_large_no d25_large_pred}
  d35_small -> {d35_small_no d35_small_pred}
  d35_large -> {d35_large_no d35_large_pred}
  
  edge [color=gray40]
}
")

# MODELS ---- 



dat <- list(
  S = d$surv,
  N = d$density,
  tank = d$tank )

# approximate posterior
m13.1 <- ulam(
  alist(
    S ~ dbinom( N , p ) ,
    logit(p) <- a[tank] ,
    a[tank] ~ dnorm( 0 , 1.5 )
  ), data=dat , chains=4 , log_lik=TRUE )

## R code 13.3
m13.2 <- ulam(
  alist(
    S ~ dbinom( N , p ) ,
    logit(p) <- a[tank] ,
    a[tank] ~ dnorm( a_bar , sigma ) ,
    a_bar ~ dnorm( 0 , 1.5 ) ,
    sigma ~ dexp( 1 )
  ), data=dat , chains=4 , log_lik=TRUE )

## R code 13.4
compare( m13.1 , m13.2 )

precis(m13.1, depth=2)

## R code 13.5
# extract Stan samples
post <- extract.samples(m13.2)

# compute mean intercept for each tank
# also transform to probability with logistic
d$propsurv.est <- logistic( apply( post$a , 2 , mean ) )

# display raw proportions surviving in each tank
plot( d$propsurv , ylim=c(0,1) , pch=16 , xaxt="n" ,
      xlab="tank" , ylab="proportion survival" , col=rangi2 )
axis( 1 , at=c(1,16,32,48) , labels=c(1,16,32,48) )

# overlay posterior means
points( d$propsurv.est )

# mark posterior mean probability across tanks
abline( h=mean(inv_logit(post$a_bar)) , lty=2 )

# draw vertical dividers between tank densities
abline( v=16.5 , lwd=0.5 )
abline( v=32.5 , lwd=0.5 )
text( 8 , 0 , "small tanks" )
text( 16+8 , 0 , "medium tanks" )
text( 32+8 , 0 , "large tanks" )

## R code 13.6
# show first 100 populations in the posterior
plot( NULL , xlim=c(-3,4) , ylim=c(0,0.35) ,
      xlab="log-odds survive" , ylab="Density" )
for ( i in 1:100 )
  curve( dnorm(x,post$a_bar[i],post$sigma[i]) , add=TRUE ,
         col=col.alpha("black",0.2) )

# sample 8000 imaginary tanks from the posterior distribution
sim_tanks <- rnorm( 8000 , post$a_bar , post$sigma )

# transform to probability and visualize
dens( inv_logit(sim_tanks) , lwd=2 , adj=0.1 )


# misc ---- 

If we assign the same baseline level of survival to all tanks (a single intercept in a regression model), we may miss important variation in baseline levels of survival across tank. The statistical term for this is underfitting the data. 

If we treat each tank as a separate estimate of baseline survival (an intercept for each tank, or a fixed effects model), we are not allowing the similarities across tanks to contribute the estimate of the overall baseline level of survival. We are at risk of overfitting the data.

We will proceed with the simplest version of a multilevel model, the varying intercepts model.

$S_i \sim Binomial(N_i,p)$
  
  $logit(p_i)=\alpha_{TANK[i]}$
  
  $\alpha_j\sim Normal(0,1.5)$
  
  If survival is modeled as a binomial distribution with probability N and chance of survival p, then we model this with the logistic equation where $p_i$ is the log-odds of survival for each tank. We also have an intercept for each tank, $\alpha_j$, which is adaptively learned from the data.




