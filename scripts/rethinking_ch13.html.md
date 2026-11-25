---
title: "Statistical Rethinking"
subtitle: "Chapter 13 - Multilevel models"
author: "Dan Killian"
date: 1-1-2026
toc: true
toc-depth: 3
number-sections: true
format:
  html:
    code-fold: true
    page-layout: full
execute: 
  keep-md: true
project: 
  execute-dir: project
editor: visual
reference-location: margin
---



# Introduction

Multilevel models incorporate information from natural clustering in the data. Multilevel models assume that this clustering in the data represents a broader population of those clusters, and the data at hand is a draw from that population. Inferences of interest may be estimated across all clusters, but also for each cluster. 

We will explore multilevel models in the context of experimental data on the life cycles of tadpoles. The tadpoles live across a set of tanks, and we might suppose that these tanks impose some conditions on the inferences of interest. We therefore want to account for the influence of tanks in generating our inferences of interest. 

# Data

Data are taken from Bolker (2009), which examines the life cycle of tadpoles under different experimental conditions of tank density, tank size, and larvae size. 


::: {.cell}

```{.r .cell-code}
data(reedfrogs)

d <- reedfrogs %>%
  mutate(tank=1:nrow(reedfrogs),
         pred=factor(pred), # ifelse(pred=="yes", 1,0),
         large=ifelse(size=="big", 1,0)) %>%
  select(tank, density, pred, large, 
         surv, propsurv)

rm(reedfrogs)
```
:::



::: {.cell}

```{.r .cell-code}
head(d) %>%
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-1957e9ec{table-layout:auto;}.cl-194e09d6{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-195266ac{margin:0;text-align:right;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-195266b6{margin:0;text-align:left;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1952a928{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1952a932{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1952a933{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1952a934{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1952a93c{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1952a93d{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-1957e9ec'><thead><tr style="overflow-wrap:break-word;"><th class="cl-1952a928"><p class="cl-195266ac"><span class="cl-194e09d6">tank</span></p></th><th class="cl-1952a928"><p class="cl-195266ac"><span class="cl-194e09d6">density</span></p></th><th class="cl-1952a932"><p class="cl-195266b6"><span class="cl-194e09d6">pred</span></p></th><th class="cl-1952a928"><p class="cl-195266ac"><span class="cl-194e09d6">large</span></p></th><th class="cl-1952a928"><p class="cl-195266ac"><span class="cl-194e09d6">surv</span></p></th><th class="cl-1952a928"><p class="cl-195266ac"><span class="cl-194e09d6">propsurv</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">1</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">10</span></p></td><td class="cl-1952a934"><p class="cl-195266b6"><span class="cl-194e09d6">no</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">1</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">9</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">0.9</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">2</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">10</span></p></td><td class="cl-1952a934"><p class="cl-195266b6"><span class="cl-194e09d6">no</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">1</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">10</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">1.0</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">3</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">10</span></p></td><td class="cl-1952a934"><p class="cl-195266b6"><span class="cl-194e09d6">no</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">1</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">7</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">0.7</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">4</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">10</span></p></td><td class="cl-1952a934"><p class="cl-195266b6"><span class="cl-194e09d6">no</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">1</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">10</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">1.0</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">5</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">10</span></p></td><td class="cl-1952a934"><p class="cl-195266b6"><span class="cl-194e09d6">no</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">0</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">9</span></p></td><td class="cl-1952a933"><p class="cl-195266ac"><span class="cl-194e09d6">0.9</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1952a93c"><p class="cl-195266ac"><span class="cl-194e09d6">6</span></p></td><td class="cl-1952a93c"><p class="cl-195266ac"><span class="cl-194e09d6">10</span></p></td><td class="cl-1952a93d"><p class="cl-195266b6"><span class="cl-194e09d6">no</span></p></td><td class="cl-1952a93c"><p class="cl-195266ac"><span class="cl-194e09d6">0</span></p></td><td class="cl-1952a93c"><p class="cl-195266ac"><span class="cl-194e09d6">9</span></p></td><td class="cl-1952a93c"><p class="cl-195266ac"><span class="cl-194e09d6">0.9</span></p></td></tr></tbody></table></div>
```

:::
:::


Each row is a tank. We have two treatments: number of fish in the tank (density), and the introduction of predators in the tank. The outcome is survival, expressed both as a count and a proportion. The final variable is whether the larvae at birth were big or small, which we will ignore in this analysis.  


::: {.cell}

```{.r .cell-code}
univar <- read_csv("../tables/reedfrogs univariate summary.csv",
                   show_col_types = F)

univar %>% 
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-19919278{table-layout:auto;}.cl-198948f2{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-198ca790{margin:0;text-align:left;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-198cd62a{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-198cd634{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-198cd63e{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-19919278'><thead><tr style="overflow-wrap:break-word;"><th class="cl-198cd62a"><p class="cl-198ca790"><span class="cl-198948f2">Variable</span></p></th><th class="cl-198cd62a"><p class="cl-198ca790"><span class="cl-198948f2">Type</span></p></th><th class="cl-198cd62a"><p class="cl-198ca790"><span class="cl-198948f2">Label</span></p></th><th class="cl-198cd62a"><p class="cl-198ca790"><span class="cl-198948f2">Description</span></p></th><th class="cl-198cd62a"><p class="cl-198ca790"><span class="cl-198948f2">Summary</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">tank</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">integer</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Tank</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Experimental unit (tank ID)</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">48 tanks</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">density</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">integer</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Initial density</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Number of tadpoles added at start</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">16 tanks each of 10, 25, and 35 tadpoles</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">pred</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">factor</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Predator presence</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Predator added to tank</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">24 tanks without predator, 24 tanks with predator</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">large</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">numeric</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Initial larvae size</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Small or large larvae size</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">24 tanks with small tadpoles, 24 tanks with large tadpoles</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">surv</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">integer</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Survivors</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Number of tadpoles surviving</span></p></td><td class="cl-198cd634"><p class="cl-198ca790"><span class="cl-198948f2">Min: 4, Mean: 16.3, Max: 35</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-198cd63e"><p class="cl-198ca790"><span class="cl-198948f2">propsurv</span></p></td><td class="cl-198cd63e"><p class="cl-198ca790"><span class="cl-198948f2">numeric</span></p></td><td class="cl-198cd63e"><p class="cl-198ca790"><span class="cl-198948f2">Survival proportion</span></p></td><td class="cl-198cd63e"><p class="cl-198ca790"><span class="cl-198948f2">Survivors divided by initial density</span></p></td><td class="cl-198cd63e"><p class="cl-198ca790"><span class="cl-198948f2">Min: 0.11, Mean: 0.72, Max: 1</span></p></td></tr></tbody></table></div>
```

:::
:::



::: {.cell}

```{.r .cell-code}
mvar <- read_csv("../tables/reedfrogs multivariate summary.csv",
                 show_col_types = F)

mvar %>%
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-19b6e37a{table-layout:auto;}.cl-19aead72{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-19b22934{margin:0;text-align:right;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-19b22984{margin:0;text-align:left;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-19b24d60{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-19b24d6a{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-19b24d6b{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-19b24d74{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-19b24d75{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-19b24d7e{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-19b6e37a'><thead><tr style="overflow-wrap:break-word;"><th class="cl-19b24d60"><p class="cl-19b22934"><span class="cl-19aead72">density</span></p></th><th class="cl-19b24d6a"><p class="cl-19b22984"><span class="cl-19aead72">pred</span></p></th><th class="cl-19b24d60"><p class="cl-19b22934"><span class="cl-19aead72">large</span></p></th><th class="cl-19b24d60"><p class="cl-19b22934"><span class="cl-19aead72">tanks</span></p></th><th class="cl-19b24d60"><p class="cl-19b22934"><span class="cl-19aead72">survived</span></p></th><th class="cl-19b24d60"><p class="cl-19b22934"><span class="cl-19aead72">surv_se</span></p></th><th class="cl-19b24d60"><p class="cl-19b22934"><span class="cl-19aead72">prop_survived</span></p></th><th class="cl-19b24d60"><p class="cl-19b22934"><span class="cl-19aead72">se_prop</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">10</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">no</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">9.25</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.250</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.925</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.0250</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">10</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">no</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">1</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">9.00</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.707</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.900</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.0707</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">10</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">pred</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">7.50</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.957</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.750</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.0957</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">10</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">pred</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">1</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">6.50</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">1.041</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.650</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.1041</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">25</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">no</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">22.50</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.500</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.900</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.0200</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">25</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">no</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">1</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">23.50</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.645</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.940</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.0258</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">25</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">pred</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">12.75</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">2.626</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.510</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.1050</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">25</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">pred</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">1</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">8.00</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">1.958</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.320</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.0783</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">35</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">no</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">32.75</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.854</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.936</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.0244</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">35</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">no</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">1</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">32.75</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.629</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.936</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.0180</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">35</span></p></td><td class="cl-19b24d74"><p class="cl-19b22984"><span class="cl-19aead72">pred</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">20.50</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">4.052</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.586</span></p></td><td class="cl-19b24d6b"><p class="cl-19b22934"><span class="cl-19aead72">0.1158</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-19b24d75"><p class="cl-19b22934"><span class="cl-19aead72">35</span></p></td><td class="cl-19b24d7e"><p class="cl-19b22984"><span class="cl-19aead72">pred</span></p></td><td class="cl-19b24d75"><p class="cl-19b22934"><span class="cl-19aead72">1</span></p></td><td class="cl-19b24d75"><p class="cl-19b22934"><span class="cl-19aead72">4</span></p></td><td class="cl-19b24d75"><p class="cl-19b22934"><span class="cl-19aead72">10.75</span></p></td><td class="cl-19b24d75"><p class="cl-19b22934"><span class="cl-19aead72">2.287</span></p></td><td class="cl-19b24d75"><p class="cl-19b22934"><span class="cl-19aead72">0.307</span></p></td><td class="cl-19b24d75"><p class="cl-19b22934"><span class="cl-19aead72">0.0653</span></p></td></tr></tbody></table></div>
```

:::
:::


And a full enumeration of the outcome across experimental conditions is as follows: 


::: {.cell}

```{.r .cell-code}
library(DiagrammeR)
```

::: {.cell-output .cell-output-stderr}

```

Attaching package: 'DiagrammeR'
```


:::

::: {.cell-output .cell-output-stderr}

```
The following object is masked from 'package:ggraph':

    get_edges
```


:::

::: {.cell-output .cell-output-stderr}

```
The following objects are masked from 'package:igraph':

    count_automorphisms, get_edge_ids
```


:::

```{.r .cell-code}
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
```

::: {.cell-output-display}

```{=html}
<div class="grViz html-widget html-fill-item" id="htmlwidget-66d43bde2aa0a32645bd" style="width:100%;height:464px;"></div>
<script type="application/json" data-for="htmlwidget-66d43bde2aa0a32645bd">{"x":{"diagram":"\ndigraph experimental_tree {\n  \n  graph [rankdir=LR bgcolor=transparent, splines=ortho]\n  \n  node [shape=box, fontsize=11, style=\"filled,rounded\"]\n  \n  # Root\n  root [label=\"Reedfrogs\nExperiment\", fillcolor=\"lightblue\", fontsize=12]\n  \n  # Density levels\n  d10 [label=\"Density = 10\", fillcolor=\"lightyellow\"]\n  d25 [label=\"Density = 25\", fillcolor=\"lightyellow\"]\n  d35 [label=\"Density = 35\", fillcolor=\"lightyellow\"]\n  \n  # Size levels (for each density)\n  d10_small [label=\"Small\", fillcolor=\"lightcyan\"]\n  d10_large [label=\"Large\", fillcolor=\"lightcyan\"]\n  d25_small [label=\"Small\", fillcolor=\"lightcyan\"]\n  d25_large [label=\"Large\", fillcolor=\"lightcyan\"]\n  d35_small [label=\"Small\", fillcolor=\"lightcyan\"]\n  d35_large [label=\"Large\", fillcolor=\"lightcyan\"]\n  \n  # Predator levels and outcomes\n  d10_small_no [label=\"No pred\nSurv = 0.925\", fillcolor=\"aliceblue\", shape=box]\n  d10_small_pred [label=\"Predators\nSurv = 0.750\", fillcolor=\"lightpink\", shape=box]\n  d10_large_no [label=\"No pred\nSurv = 0.900\", fillcolor=\"aliceblue\", shape=box]\n  d10_large_pred [label=\"Predators\nSurv = 0.650\", fillcolor=\"lightpink\", shape=box]\n  \n  d25_small_no [label=\"No pred\nSurv = 0.900\", fillcolor=\"aliceblue\", shape=box]\n  d25_small_pred [label=\"Predators\nSurv = 0.510\", fillcolor=\"lightpink\", shape=box]\n  d25_large_no [label=\"No pred\nSurv = 0.940\", fillcolor=\"aliceblue\", shape=box]\n  d25_large_pred [label=\"Predators\nSurv = 0.320\", fillcolor=\"lightpink\", shape=box]\n  \n  d35_small_no [label=\"No pred\nSurv = 0.936\", fillcolor=\"aliceblue\", shape=box]\n  d35_small_pred [label=\"Predators\nSurv = 0.586\", fillcolor=\"lightpink\", shape=box]\n  d35_large_no [label=\"No pred\nSurv = 0.936\", fillcolor=\"aliceblue\", shape=box]\n  d35_large_pred [label=\"Predators\nSurv = 0.307\", fillcolor=\"lightpink\", shape=box]\n  \n  # Edges - First level\n  root -> {d10 d25 d35}\n  \n  # Second level - size\n  d10 -> {d10_small d10_large}\n  d25 -> {d25_small d25_large}\n  d35 -> {d35_small d35_large}\n  \n  # Third level - predators and outcomes\n  d10_small -> {d10_small_no d10_small_pred}\n  d10_large -> {d10_large_no d10_large_pred}\n  d25_small -> {d25_small_no d25_small_pred}\n  d25_large -> {d25_large_no d25_large_pred}\n  d35_small -> {d35_small_no d35_small_pred}\n  d35_large -> {d35_large_no d35_large_pred}\n  \n  edge [color=gray40]\n}\n","config":{"engine":"dot","options":null}},"evals":[],"jsHooks":[]}</script>
```

:::
:::

Our final descriptive review will be to look at the distribution of survival in the raw data. 


::: {.cell}

```{.r .cell-code}
ggplot(d, aes(propsurv)) + 
  geom_density(color="dodgerblue2",
               fill="dodgerblue2",
               alpha=.4) +
  scale_x_continuous(limits=c(0,1),
                     labels=percent) +
  density_style() +
  labs(x="",
       title="Survival across tanks",
       caption="raw data")
```

::: {.cell-output-display}
![](rethinking_ch13_files/figure-html/unnamed-chunk-6-1.png){width=672}
:::
:::


Similarly, here is a replication of the raw data summary from the lecture slides: 


::: {.cell}

```{.r .cell-code}
mean(d$propsurv)
```

::: {.cell-output .cell-output-stdout}

```
[1] 0.722
```


:::

```{.r .cell-code}
ot <- d %>%
  group_by(density) %>%
  summarise(mn=mean(propsurv))

ggplot(d, aes(tank, propsurv)) +
  geom_hline(yintercept=mean(d$propsurv),
             color="indianred",
             alpha=.4,
             size=1) +
  geom_point(color="dodgerblue2",
             alpha=.5) +
  scale_x_continuous(breaks=c(1,16,32,48)) +
  scale_y_continuous(labels=percent, 
                     sec.axis=dup_axis()) +
  annotate("text", x=8, y=.03, label="Small tanks", color=viridis(1)) +
  annotate("text", x=24, y=.03, label="Medium tanks", color=viridis(2)) +
  annotate("text", x=40, y=.03, label="Large tanks", color=viridis(3)) +
  annotate("segment", x=1, xend=16, y=ot$mn[1], color=viridis(1), alpha=.5, size=1) +
  annotate("segment", x=17, xend=32, y=ot$mn[2], color=viridis(2), alpha=.5, size=1) +
  annotate("segment", x=32, xend=48, y=ot$mn[3], color=viridis(3), alpha=.5, size=1) +
  labs(x="",
       y="",
       title="Survival across tanks",
       caption="raw data")
```

::: {.cell-output .cell-output-stderr}

```
Warning: Using `size` aesthetic for lines was deprecated in ggplot2 3.4.0.
ℹ Please use `linewidth` instead.
```


:::

::: {.cell-output-display}
![](rethinking_ch13_files/figure-html/unnamed-chunk-7-1.png){width=672}
:::
:::



# Data model

Before we undertake a data analysis, we want to outline a generative model of the data generating process. These are best done as Directed Acyclic Graphs (DAGs). DAGs outline the causal links of the subject under study, and under certain assumptions and conditions can identify an estimable causal model. 

A directed acyclic graph (DAG) of our data could be:


::: {.cell}

```{.r .cell-code}
library(DiagrammeR)
grViz("
digraph reedfrogs_dag {
  
  # Graph settings
  graph [rankdir=LR, bgcolor=transparent]
  
  # Node definitions
  node [shape = box, style=filled, fillcolor=aliceblue, fontname = Helvetica]
#  node [shape=plaintext, fontsize=14]
  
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
```

::: {.cell-output-display}

```{=html}
<div class="grViz html-widget html-fill-item" id="htmlwidget-e3ac02efba8afe730b3a" style="width:100%;height:464px;"></div>
<script type="application/json" data-for="htmlwidget-e3ac02efba8afe730b3a">{"x":{"diagram":"\ndigraph reedfrogs_dag {\n  \n  # Graph settings\n  graph [rankdir=LR, bgcolor=transparent]\n  \n  # Node definitions\n  node [shape = box, style=filled, fillcolor=aliceblue, fontname = Helvetica]\n#  node [shape=plaintext, fontsize=14]\n  \n  Density [label=\"Density\"]\n  Pred [label=\"Predators\"]\n  Size [label=\"Size\"]\n  Surv [label=\"Survival\"]\n  Tank [label=\"Tank\n(unobserved)\", style=dashed]\n  \n  # Edges (causal relationships)\n  Density -> Surv\n  Pred -> Surv\n  Size -> Surv\n  Tank -> Surv\n  \n  # Styling\n  edge [color=gray40, penwidth=1.5]\n}\n","config":{"engine":"dot","options":null}},"evals":[],"jsHooks":[]}</script>
```

:::
:::


# Estimation models

Now that we have examined the data descriptively, let's build a model to provide inferences. We will progress incrementally across a few statistical estimation models fit to the data. We start with varying intercepts with a regularizing prior, then multilevel intercepts with partial pooling, then apply the multilevel estimates to simulated data. 

## Varying intercepts

We will start by fitting a varying intercepts model, in which the statistical model considers the tanks to be a draw from a broader population of tanks. We consider that tadpole survival is governed by the binomial distribution with an underlying probability *p* of survival across a number *N* of trials. 

$$S_i\sim Binomial(N_i, p_i) $$
$$logit(p_i)=\alpha_{tank[i]}$$
$$\alpha_j\sim Normal(0, 1.5)$$
We constrain the sample of tanks to be centered at mean zero, with a standard deviation of 1.5. What does that look like? 


::: {.cell}

```{.r .cell-code}
set.seed(324)
m1_p <- tibble(prior_tanks=rnorm(48, 0, 1.5)) %>%
  mutate(p=logistic(prior_tanks))

ggplot(m1_p, aes(p)) +
  geom_density(color="indianred",
               fill="indianred",
               alpha=.4) +
  scale_x_continuous(limits=c(0,1),
                     breaks=seq(0,1,.25),
                     labels=percent) +
  density_style() +
  labs(x="",
       y="",
       title="Prior distribution of tanks")
```

::: {.cell-output-display}
![](rethinking_ch13_files/figure-html/unnamed-chunk-9-1.png){width=672}
:::
:::

Our first model will impose a regularizing prior on the survival probabilities across each tank.  By estimating a survival probability for each tank, and ignoring any overall effect across tanks, this is considered a no pooling model. This treats the data from each tank only for estimating survival for that tank. Any similarities or patterns of survival across tanks are ignored.  

### rethinking


::: {.cell}

```{.r .cell-code}
dat <- list(
  S = d$surv,
  N = d$density,
  tank = d$tank )

# approximate posterior
# dir.create("../models/cmdstan", recursive = TRUE, showWarnings = FALSE)
# 
# m13.1 <- ulam(
#   alist(
#     S ~ dbinom( N , p ) ,
#     logit(p) <- a[tank] ,
#     a[tank] ~ dnorm( 0 , 1.5 )
#   ),
#   data = dat,
#   chains = 4,
#   cores = 4,
#   cmdstan = TRUE,
#   output_dir = "../models/cmdstan",
#   log_lik = TRUE
# )
# 
# m13.1post <- extract.samples(m13.1)
# 
# saveRDS(m13.1, "../models/m13_1.rds")
# saveRDS(m13.1post, file="../models/m13_1post.rds")

m13.1 <- readRDS("../models/m13_1.rds")
m13.1post <- readRDS("../models/m13_1post.rds")
```
:::



::: {.cell}

```{.r .cell-code}
m13.1re <- precis(m13.1,
       depth=2) 

m13.1re$tank <- 1:48

m13.1re$p <- logistic(m13.1re$mean)

m13.1re %>%
  head(5) %>%
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-1b0135f0{table-layout:auto;}.cl-1af9b1cc{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-1afccad8{margin:0;text-align:right;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1afcf882{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1afcf88c{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1afcf896{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-1b0135f0'><thead><tr style="overflow-wrap:break-word;"><th class="cl-1afcf882"><p class="cl-1afccad8"><span class="cl-1af9b1cc">mean</span></p></th><th class="cl-1afcf882"><p class="cl-1afccad8"><span class="cl-1af9b1cc">sd</span></p></th><th class="cl-1afcf882"><p class="cl-1afccad8"><span class="cl-1af9b1cc">5.5%</span></p></th><th class="cl-1afcf882"><p class="cl-1afccad8"><span class="cl-1af9b1cc">94.5%</span></p></th><th class="cl-1afcf882"><p class="cl-1afccad8"><span class="cl-1af9b1cc">rhat</span></p></th><th class="cl-1afcf882"><p class="cl-1afccad8"><span class="cl-1af9b1cc">ess_bulk</span></p></th><th class="cl-1afcf882"><p class="cl-1afccad8"><span class="cl-1af9b1cc">tank</span></p></th><th class="cl-1afcf882"><p class="cl-1afccad8"><span class="cl-1af9b1cc">p</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1.716</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.761</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.568</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">3.03</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1.003</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">3,668</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.848</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">2.412</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.932</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1.049</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">4.02</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1.002</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">4,033</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">2</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.918</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.763</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.641</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">-0.228</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1.79</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1.006</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">4,551</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">3</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.682</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">2.401</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.858</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1.173</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">3.88</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.999</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">3,567</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">4</span></p></td><td class="cl-1afcf88c"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.917</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1afcf896"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1.708</span></p></td><td class="cl-1afcf896"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.772</span></p></td><td class="cl-1afcf896"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.559</span></p></td><td class="cl-1afcf896"><p class="cl-1afccad8"><span class="cl-1af9b1cc">2.97</span></p></td><td class="cl-1afcf896"><p class="cl-1afccad8"><span class="cl-1af9b1cc">1.000</span></p></td><td class="cl-1afcf896"><p class="cl-1afccad8"><span class="cl-1af9b1cc">4,093</span></p></td><td class="cl-1afcf896"><p class="cl-1afccad8"><span class="cl-1af9b1cc">5</span></p></td><td class="cl-1afcf896"><p class="cl-1afccad8"><span class="cl-1af9b1cc">0.847</span></p></td></tr></tbody></table></div>
```

:::
:::


::: {.cell}

```{.r .cell-code}
ggplot(m13.1re, aes(p)) +
  geom_density(color="indianred",
               fill="indianred",
               alpha=.4) +
  scale_x_continuous(limits=c(0,1),
                     labels=scales::percent) +
  labs(x="",
       y="",
       title="Survival probabilities of tanks",
       caption="model 13.1") +
  theme(axis.text.y=element_blank(),
        axis.ticks.y=element_blank())
```

::: {.cell-output-display}
![](rethinking_ch13_files/figure-html/unnamed-chunk-12-1.png){width=672}
:::
:::





## Multilevel intercepts

The multilevel model will not only estimate an intercept (survival probability) for each tank, but it will also look at similarities and patterns across tanks to estimate a mean and standard deviation of the presumed population of tanks. Here is the revised model: 

::: {.grid}

::: {.g-col-5}
$$S_i\sim Binomial(N_i, p_i)$$
:::

::: {.g-col-7}
Survivors in tank $i$ are binomially distributed out of $N_i$ tadpoles, each with survival probability $p_i$.
:::

::: {.g-col-5}
$$logit(p)=\alpha_{tank[i]}$$
:::

::: {.g-col-7}
The log-odds of survival equals the intercept for the tank that observation $i$ belongs to.
:::

::: {.g-col-5}
$$\alpha_j\sim Normal(\bar\alpha, \sigma)$$
:::

::: {.g-col-7}
Each tank's intercept is drawn from a shared population distribution with mean $\bar\alpha$ and standard deviation $\sigma$. This shared distribution is what produces partial pooling.
:::

::: {.g-col-5}
$$\bar\alpha\sim Normal(0, 1.5)$$
:::

::: {.g-col-7}
Prior for the population mean log-odds of survival across tanks.
:::

::: {.g-col-5}
$$\sigma\sim Exponential(1)$$
:::

::: {.g-col-7}
Prior for the standard deviation of tank intercepts; the exponential keeps it positive.
:::

:::

The previous model had a single prior for each tank. This model generates a prior for each tank using the hyperparameters of a presumed mean across the population of tanks, and the standard deviation of that mean. This is partial pooling because it can use data from one tank to help it decide on the proper estimate for another tank. 

Here is the model in code: 


::: {.cell}

```{.r .cell-code}
# dir.create("../models/cmdstan", recursive = TRUE, showWarnings = FALSE)
# 
# m13.2 <- ulam(
#   alist(
#     S ~ dbinom( N , p ) ,
#     logit(p) <- a[tank] ,
#     a[tank] ~ dnorm(a_bar, sigma),
#     a_bar ~ dnorm(0,1.5),
#     sigma ~ dexp(1)
#   ),
#   data = dat,
#   chains = 4,
#   cores = 4,
#   cmdstan = TRUE,
#   log_lik = T,
#   output_dir = "../models/cmdstan"
# )
# 
# m13.2post <- extract.samples(m13.2)
# 
# saveRDS(m13.2, "../models/m13_2.rds")
# saveRDS(m13.2post, file="../models/m13_2post.rds")

m13.2 <- readRDS("../models/m13_2.rds")
m13.2post <- readRDS("../models/m13_2post.rds")
```
:::


We've already seen the prior distribution of tanks, just note that in this model this prior applies not to each tank, but to the estimated mean of the presumed population of tanks.  

The prior on the standard deviation of tank survival is from the exponential distribution to make sure it can only be possible. What is it's distribution? 


::: {.cell}

```{.r .cell-code}
set.seed(32)
ex <- tibble(x = rexp(100, 1))

ggplot(ex, aes(x)) +
  geom_vline(xintercept=mean(ex$x),
             color="grey60",
             alpha=.6,
             size=1) +
  geom_density(color="dodgerblue2",
               fill="dodgerblue2",
               alpha=.4) +
  density_style() +
  scale_x_continuous(breaks=0:6)
```

::: {.cell-output-display}
![](rethinking_ch13_files/figure-html/unnamed-chunk-14-1.png){width=672}
:::
:::

The prior estimates of the standard deviation of survival across tanks is zero to two, but could be as high as six to seven. 

After running the code above: 


::: {.cell}

```{.r .cell-code}
m13.2re <- precis(m13.2,
       depth=2) 
```

::: {.cell-output .cell-output-stderr}

```
Warning: The ESS has been capped to avoid unstable estimates.
Warning: The ESS has been capped to avoid unstable estimates.
```


:::

```{.r .cell-code}
m13.2re$tank <- c(1:48, "alpha_bar", "sigma")

m13.2re$p <- logistic(m13.2re$mean)

m13.2re %>%
  head(5) %>%
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-1bc16870{table-layout:auto;}.cl-1bb9982a{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-1bbcc72a{margin:0;text-align:right;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1bbcc734{margin:0;text-align:left;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1bbcf268{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1bbcf269{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1bbcf272{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1bbcf273{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1bbcf27c{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1bbcf27d{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-1bc16870'><thead><tr style="overflow-wrap:break-word;"><th class="cl-1bbcf268"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">mean</span></p></th><th class="cl-1bbcf268"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">sd</span></p></th><th class="cl-1bbcf268"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">5.5%</span></p></th><th class="cl-1bbcf268"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">94.5%</span></p></th><th class="cl-1bbcf268"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">rhat</span></p></th><th class="cl-1bbcf268"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">ess_bulk</span></p></th><th class="cl-1bbcf269"><p class="cl-1bbcc734"><span class="cl-1bb9982a">tank</span></p></th><th class="cl-1bbcf268"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">p</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">2.13</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.829</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.88372</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">3.55</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">1.002</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">4,586</span></p></td><td class="cl-1bbcf273"><p class="cl-1bbcc734"><span class="cl-1bb9982a">1</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.894</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">3.09</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">1.157</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">1.43830</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">5.09</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">1.007</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">3,953</span></p></td><td class="cl-1bbcf273"><p class="cl-1bbcc734"><span class="cl-1bb9982a">2</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.956</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">1.00</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.663</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.00441</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">2.07</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">1.000</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">4,139</span></p></td><td class="cl-1bbcf273"><p class="cl-1bbcc734"><span class="cl-1bb9982a">3</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.732</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">3.09</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">1.149</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">1.42821</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">5.11</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">1.005</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">3,133</span></p></td><td class="cl-1bbcf273"><p class="cl-1bbcc734"><span class="cl-1bb9982a">4</span></p></td><td class="cl-1bbcf272"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.957</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bbcf27c"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">2.14</span></p></td><td class="cl-1bbcf27c"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.855</span></p></td><td class="cl-1bbcf27c"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.83186</span></p></td><td class="cl-1bbcf27c"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">3.60</span></p></td><td class="cl-1bbcf27c"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.999</span></p></td><td class="cl-1bbcf27c"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">4,625</span></p></td><td class="cl-1bbcf27d"><p class="cl-1bbcc734"><span class="cl-1bb9982a">5</span></p></td><td class="cl-1bbcf27c"><p class="cl-1bbcc72a"><span class="cl-1bb9982a">0.894</span></p></td></tr></tbody></table></div>
```

:::
:::


How do the models compare? Let's look at their predictions. 


::: {.cell}

```{.r .cell-code}
m_cp <- tibble(tank=1:48,
               vi = m13.1re$p,
               mi = m13.2re$p[1:48]) %>%
  mutate(diff=round(vi - mi, 3))

m_cp %>%
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-1bdc62a6{table-layout:auto;}.cl-1bd49a9e{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-1bd7ab44{margin:0;text-align:right;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1bd7c78c{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1bd7c796{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1bd7c797{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-1bdc62a6'><thead><tr style="overflow-wrap:break-word;"><th class="cl-1bd7c78c"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">tank</span></p></th><th class="cl-1bd7c78c"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">vi</span></p></th><th class="cl-1bd7c78c"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">mi</span></p></th><th class="cl-1bd7c78c"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">diff</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">1</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.848</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.894</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.046</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">2</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.918</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.956</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.039</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">3</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.682</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.732</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.050</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">4</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.917</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.957</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.040</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">5</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.847</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.894</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.048</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">6</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.846</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.893</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.046</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">7</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.917</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.955</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.039</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">8</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.848</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.894</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.047</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">9</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.408</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.456</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.048</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">10</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.846</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.895</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.049</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">11</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.684</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.731</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.047</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">12</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.588</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.642</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.054</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">13</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.683</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.728</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.046</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">14</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.500</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.548</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.048</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">15</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.846</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.893</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.047</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">16</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.848</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.894</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.047</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">17</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.927</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.949</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.022</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">18</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.895</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.916</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.021</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">19</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.861</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.882</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.021</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">20</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.957</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.975</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.019</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">21</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.893</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.915</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.022</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">22</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.895</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.917</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.022</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">23</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.894</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.916</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.022</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">24</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.825</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.847</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.022</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">25</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.250</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.271</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.021</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">26</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.519</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.538</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.020</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">27</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.179</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.193</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.015</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">28</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.366</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.385</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.019</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">29</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.518</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.542</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.023</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">30</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.787</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.808</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.021</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">31</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.324</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.347</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.023</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">32</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.403</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.424</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.020</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">33</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.946</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.960</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.014</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">34</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.922</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.937</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.015</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">35</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.922</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.938</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.017</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">36</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.870</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.887</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.017</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">37</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.871</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.887</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.016</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">38</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.967</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.981</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.014</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">39</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.921</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.938</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.017</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">40</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.897</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.913</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.017</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">41</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.129</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.140</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.011</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">42</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.347</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.359</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.012</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">43</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.375</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.388</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.013</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">44</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.400</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.419</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.019</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">45</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.625</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.642</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.016</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">46</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.347</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.361</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.014</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">47</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.871</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.888</span></p></td><td class="cl-1bd7c796"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.016</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1bd7c797"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">48</span></p></td><td class="cl-1bd7c797"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.485</span></p></td><td class="cl-1bd7c797"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">0.501</span></p></td><td class="cl-1bd7c797"><p class="cl-1bd7ab44"><span class="cl-1bd49a9e">-0.016</span></p></td></tr></tbody></table></div>
```

:::

```{.r .cell-code}
mean(m_cp$diff)
```

::: {.cell-output .cell-output-stdout}

```
[1] -0.0275
```


:::
:::

The multilevel intercepts model consistently produces higher survival rates, by about 2.7%. This is odd.


::: {.cell}

```{.r .cell-code}
mean(d$propsurv)
```

::: {.cell-output .cell-output-stdout}

```
[1] 0.722
```


:::

```{.r .cell-code}
ot <- d %>%
  group_by(density) %>%
  summarise(mn=mean(propsurv))

ggplot(d, aes(tank, propsurv)) +
  geom_hline(yintercept=mean(d$propsurv),
             color="dodgerblue2",
             alpha=.4,
             size=1) +
  geom_point(color="dodgerblue2",
             alpha=.5) +
  geom_hline(yintercept=mean(m13.2re$p[1:48]),
             color="indianred",
             alpha=.5,
             size=1) +
  geom_point(color="dodgerblue2",
             alpha=.5) +
  geom_point(data=m13.2re[1:48,], aes(as.numeric(tank), p),
             color="indianred",
             alpha=.4) +
  scale_x_continuous(breaks=c(1,16,32,48)) +
  scale_y_continuous(labels=percent, 
                     sec.axis=dup_axis()) +
  annotate("text", x=8, y=.03, label="Small tanks", color=viridis(1)) +
  annotate("text", x=24, y=.03, label="Medium tanks", color=viridis(2)) +
  annotate("text", x=40, y=.03, label="Large tanks", color=viridis(3)) +
  # annotate("segment", x=1, xend=16, y=ot$mn[1], color=viridis(1), alpha=.5, size=1) +
  # annotate("segment", x=17, xend=32, y=ot$mn[2], color=viridis(2), alpha=.5, size=1) +
  # annotate("segment", x=32, xend=48, y=ot$mn[3], color=viridis(3), alpha=.5, size=1) +
  labs(x="",
       y="",
       title="Survival across tanks",
       caption="raw data")
```

::: {.cell-output-display}
![](rethinking_ch13_files/figure-html/unnamed-chunk-17-1.png){width=672}
:::
:::

All estimates in the partial pooling model are pulled slightly toward the grand mean, relative to the raw tank estimates


::: {.cell}

```{.r .cell-code}
compare(m13.1, m13.2) %>%
  as.data.frame() %>%
  rownames_to_column("model") %>%
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-1c2b72ec{table-layout:auto;}.cl-1c231c14{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-1c26335e{margin:0;text-align:left;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1c263372{margin:0;text-align:right;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1c26587a{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1c265884{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1c26588e{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1c265898{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1c2658a2{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1c2658a3{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-1c2b72ec'><thead><tr style="overflow-wrap:break-word;"><th class="cl-1c26587a"><p class="cl-1c26335e"><span class="cl-1c231c14">model</span></p></th><th class="cl-1c265884"><p class="cl-1c263372"><span class="cl-1c231c14">WAIC</span></p></th><th class="cl-1c265884"><p class="cl-1c263372"><span class="cl-1c231c14">SE</span></p></th><th class="cl-1c265884"><p class="cl-1c263372"><span class="cl-1c231c14">dWAIC</span></p></th><th class="cl-1c265884"><p class="cl-1c263372"><span class="cl-1c231c14">dSE</span></p></th><th class="cl-1c265884"><p class="cl-1c263372"><span class="cl-1c231c14">pWAIC</span></p></th><th class="cl-1c265884"><p class="cl-1c263372"><span class="cl-1c231c14">weight</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-1c26588e"><p class="cl-1c26335e"><span class="cl-1c231c14">m13.2</span></p></td><td class="cl-1c265898"><p class="cl-1c263372"><span class="cl-1c231c14">199</span></p></td><td class="cl-1c265898"><p class="cl-1c263372"><span class="cl-1c231c14">7.27</span></p></td><td class="cl-1c265898"><p class="cl-1c263372"><span class="cl-1c231c14">0</span></p></td><td class="cl-1c265898"><p class="cl-1c263372"><span class="cl-1c231c14"></span></p></td><td class="cl-1c265898"><p class="cl-1c263372"><span class="cl-1c231c14">20.6</span></p></td><td class="cl-1c265898"><p class="cl-1c263372"><span class="cl-1c231c14">0.999662</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1c2658a2"><p class="cl-1c26335e"><span class="cl-1c231c14">m13.1</span></p></td><td class="cl-1c2658a3"><p class="cl-1c263372"><span class="cl-1c231c14">215</span></p></td><td class="cl-1c2658a3"><p class="cl-1c263372"><span class="cl-1c231c14">4.71</span></p></td><td class="cl-1c2658a3"><p class="cl-1c263372"><span class="cl-1c231c14">16</span></p></td><td class="cl-1c2658a3"><p class="cl-1c263372"><span class="cl-1c231c14">3.75</span></p></td><td class="cl-1c2658a3"><p class="cl-1c263372"><span class="cl-1c231c14">25.7</span></p></td><td class="cl-1c2658a3"><p class="cl-1c263372"><span class="cl-1c231c14">0.000338</span></p></td></tr></tbody></table></div>
```

:::
:::


::: {.cell}

```{.r .cell-code}
ab_draws <- tibble(a_bar = m13.2post$a_bar, sigma = m13.2post$sigma)

set.seed(6204)
pop <- ab_draws |>
  slice_sample(n = 8000, replace = TRUE) |>
  mutate(tank_p = plogis(rnorm(n(), a_bar, sigma)))

quantile2(pop$tank_p, probs = c(0.055, 0.945))
```

::: {.cell-output .cell-output-stdout}

```
 q5.5 q94.5 
0.221 0.983 
```


:::

```{.r .cell-code}
ggplot(pop, aes(tank_p)) +
  geom_hline(yintercept=0, 
             color="grey60",
             alpha=.5,
             linewidth=1) +
  geom_vline(xintercept=1, 
             color="grey60",
             alpha=.5,
             linewidth=1) +
  stat_halfeye(fill="dodgerblue2",
               alpha=.4,
               color="dodgerblue") +
  scale_x_continuous(labels=percent) +
  theme(axis.text.y=element_blank()) +
  labs(x="",
       y="",
       title="Overall survival probability",
       caption="Multilevel intercepts")
```

::: {.cell-output-display}
![](rethinking_ch13_files/figure-html/unnamed-chunk-19-1.png){width=672}
:::
:::




# Annex: Models in brms and rstan

## Varying intercepts

### brms


::: {.cell}

```{.r .cell-code}
# m13.1_brms <- brm(
#   surv | trials(density) ~ 0 + factor(tank),
#   data = d,
#   family = binomial(link = "logit"),
#   prior = prior(normal(0, 1.5), class = b),
#   backend="rstan", #cmstanr
#   chains = 4,
#   cores = 4,
#   iter = 2000,
#   warmup = 1000,
#   seed = 7281
# )
# 
# saveRDS(m13.1_brms, file="../models/m13.1_brms.rds")
m13.1_brms <- readRDS("../models/m13.1_brms.rds")

summary(m13.1_brms)
```

::: {.cell-output .cell-output-stdout}

```
 Family: binomial 
  Links: mu = logit 
Formula: surv | trials(density) ~ 0 + factor(tank) 
   Data: d (Number of observations: 48) 
  Draws: 4 chains, each with iter = 2000; warmup = 1000; thin = 1;
         total post-warmup draws = 4000

Regression Coefficients:
             Estimate Est.Error l-95% CI u-95% CI Rhat Bulk_ESS Tail_ESS
factortank1      1.75      0.79     0.33     3.42 1.00     4674     2348
factortank2      2.39      0.91     0.76     4.36 1.00     5012     2696
factortank3      0.75      0.65    -0.48     2.08 1.00     5376     2552
factortank4      2.40      0.91     0.79     4.30 1.00     5498     2683
factortank5      1.70      0.77     0.33     3.33 1.00     5410     2710
factortank6      1.72      0.76     0.37     3.35 1.00     5581     2623
factortank7      2.40      0.90     0.83     4.28 1.00     5071     2780
factortank8      1.72      0.77     0.34     3.37 1.00     5405     3163
factortank9     -0.38      0.61    -1.58     0.82 1.00     3987     2496
factortank10     1.70      0.75     0.34     3.30 1.00     6411     3000
factortank11     0.75      0.61    -0.42     1.96 1.00     5695     3028
factortank12     0.35      0.61    -0.84     1.59 1.00     5382     2967
factortank13     0.77      0.66    -0.49     2.13 1.00     5723     2923
factortank14    -0.00      0.61    -1.19     1.19 1.00     5979     2684
factortank15     1.72      0.78     0.33     3.34 1.00     5331     2374
factortank16     1.72      0.79     0.28     3.34 1.00     5127     2679
factortank17     2.56      0.68     1.40     4.00 1.00     4893     2600
factortank18     2.15      0.59     1.09     3.39 1.00     5668     2920
factortank19     1.80      0.53     0.84     2.91 1.00     5573     3181
factortank20     3.11      0.79     1.76     4.85 1.00     5490     2521
factortank21     2.14      0.61     1.07     3.43 1.00     4243     2607
factortank22     2.14      0.60     1.05     3.38 1.00     6283     3226
factortank23     2.14      0.61     1.05     3.46 1.00     5911     2858
factortank24     1.54      0.51     0.61     2.60 1.00     4560     2724
factortank25    -1.10      0.45    -2.01    -0.25 1.00     4597     2850
factortank26     0.08      0.40    -0.69     0.86 1.00     6068     3127
factortank27    -1.54      0.50    -2.58    -0.62 1.00     5111     2746
factortank28    -0.56      0.40    -1.39     0.23 1.00     5085     2876
factortank29     0.09      0.40    -0.69     0.86 1.00     5769     3389
factortank30     1.31      0.48     0.43     2.32 1.00     5779     2851
factortank31    -0.72      0.41    -1.54     0.06 1.00     6700     2768
factortank32    -0.40      0.40    -1.19     0.38 1.00     4946     3278
factortank33     2.85      0.66     1.68     4.25 1.00     4970     2235
factortank34     2.47      0.59     1.42     3.71 1.00     4616     2735
factortank35     2.46      0.58     1.42     3.70 1.00     5775     3115
factortank36     1.91      0.49     1.04     2.93 1.00     5281     3363
factortank37     1.91      0.48     1.04     2.91 1.00     5013     3034
factortank38     3.34      0.76     2.03     5.02 1.00     5140     2916
factortank39     2.46      0.59     1.42     3.72 1.00     5481     2753
factortank40     2.16      0.52     1.23     3.30 1.00     5462     2685
factortank41    -1.91      0.50    -2.97    -1.02 1.00     5607     2709
factortank42    -0.63      0.34    -1.32     0.04 1.00     5014     2982
factortank43    -0.51      0.35    -1.21     0.15 1.00     6365     3142
factortank44    -0.39      0.34    -1.04     0.26 1.00     7030     3384
factortank45     0.51      0.35    -0.18     1.18 1.00     6036     3305
factortank46    -0.63      0.35    -1.32     0.03 1.00     4518     2718
factortank47     1.91      0.47     1.06     2.91 1.00     5528     3014
factortank48    -0.05      0.33    -0.70     0.59 1.00     5119     2778

Draws were sampled using sampling(NUTS). For each parameter, Bulk_ESS
and Tail_ESS are effective sample size measures, and Rhat is the potential
scale reduction factor on split chains (at convergence, Rhat = 1).
```


:::

```{.r .cell-code}
# Tank intercepts on the log-odds scale, then transformed per draw
b <- as_draws_matrix(m13.1_brms)
b <- b[, grep("^b_", colnames(b))]

tank_prob_brms <- tibble(
  tank = seq_len(ncol(b)),
  mean = colMeans(plogis(b)),
  lower = apply(plogis(b), 2, quantile, 0.055),
  upper = apply(plogis(b), 2, quantile, 0.945)
)

tank_prob_brms %>%
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-1d5a935a{table-layout:auto;}.cl-1d522d6e{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-1d554986{margin:0;text-align:right;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1d55869e{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1d5586a8{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1d5586b2{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-1d5a935a'><thead><tr style="overflow-wrap:break-word;"><th class="cl-1d55869e"><p class="cl-1d554986"><span class="cl-1d522d6e">tank</span></p></th><th class="cl-1d55869e"><p class="cl-1d554986"><span class="cl-1d522d6e">mean</span></p></th><th class="cl-1d55869e"><p class="cl-1d554986"><span class="cl-1d522d6e">lower</span></p></th><th class="cl-1d55869e"><p class="cl-1d554986"><span class="cl-1d522d6e">upper</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">1</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.827</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.6358</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.955</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">2</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.892</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7388</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.981</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">3</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.665</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.4354</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.861</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">4</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.892</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7392</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.981</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">5</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.821</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.6307</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.951</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">6</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.825</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.6423</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.952</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">7</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.893</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7444</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.980</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">8</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.824</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.6374</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.953</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">9</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.415</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.2059</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.643</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">10</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.823</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.6344</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.951</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">11</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.666</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.4441</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.852</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">12</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.580</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.3485</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.791</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">13</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.668</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.4421</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.864</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">14</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.499</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.2726</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.724</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">15</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.824</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.6360</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.953</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">16</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.822</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.6284</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.955</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">17</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.916</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.8263</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.976</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">18</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.883</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7813</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.959</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">19</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.847</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7312</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.934</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">20</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.946</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.8749</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.989</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">21</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.882</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7766</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.960</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">22</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.882</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7746</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.958</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">23</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.881</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7769</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.960</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">24</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.812</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.6839</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.916</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">25</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.259</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.1363</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.404</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">26</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.519</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.3684</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.671</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">27</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.188</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.0865</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.315</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">28</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.368</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.2283</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.522</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">29</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.522</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.3671</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.671</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">30</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.777</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.6441</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.893</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">31</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.334</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.2016</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.479</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">32</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.406</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.2591</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.558</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">33</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.936</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.8670</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.981</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">34</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.912</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.8312</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.970</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">35</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.912</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.8310</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.969</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">36</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.861</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7640</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.939</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">37</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.862</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7662</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.937</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">38</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.957</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.9030</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.991</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">39</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.911</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.8305</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.970</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">40</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.887</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7978</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.955</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">41</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.139</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.0592</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.237</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">42</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.351</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.2354</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.477</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">43</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.378</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.2544</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.508</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">44</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.406</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.2839</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.537</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">45</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.621</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.4886</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.740</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">46</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.352</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.2347</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.478</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">47</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.862</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.7678</span></p></td><td class="cl-1d5586a8"><p class="cl-1d554986"><span class="cl-1d522d6e">0.936</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d5586b2"><p class="cl-1d554986"><span class="cl-1d522d6e">48</span></p></td><td class="cl-1d5586b2"><p class="cl-1d554986"><span class="cl-1d522d6e">0.487</span></p></td><td class="cl-1d5586b2"><p class="cl-1d554986"><span class="cl-1d522d6e">0.3604</span></p></td><td class="cl-1d5586b2"><p class="cl-1d554986"><span class="cl-1d522d6e">0.616</span></p></td></tr></tbody></table></div>
```

:::
:::



### rstan


::: {.cell}

```{.r .cell-code}
# m13.1_rstanarm <- stan_glm(
#   cbind(surv, density - surv) ~ 0 + factor(tank),
#   family = binomial(link = "logit"),
#   data = d,
#   prior = rstanarm::normal(0, 1.5, autoscale=F),
#   chains = 4,
#   cores = 4,
#   iter = 2000,
#   warmup = 1000,
#   seed = 4417,
# )
# 
# saveRDS(m13.1_rstanarm, file="../models/m13.1_rstan.rds")
m13.1_rstan <- readRDS("../models/m13.1_rstan.rds")

summary(m13.1_rstan)
```

::: {.cell-output .cell-output-stdout}

```

Model Info:
 function:     stan_glm
 family:       binomial [logit]
 formula:      cbind(surv, density - surv) ~ 0 + factor(tank)
 algorithm:    sampling
 sample:       4000 (posterior sample size)
 priors:       see help('prior_summary')
 observations: 48
 predictors:   48

Estimates:
                 mean   sd   10%   50%   90%
factor(tank)1   1.7    0.8  0.8   1.7   2.7 
factor(tank)2   2.4    0.9  1.3   2.3   3.6 
factor(tank)3   0.8    0.6  0.0   0.8   1.6 
factor(tank)4   2.4    0.9  1.3   2.3   3.5 
factor(tank)5   1.7    0.8  0.8   1.7   2.7 
factor(tank)6   1.7    0.7  0.8   1.7   2.7 
factor(tank)7   2.4    0.9  1.4   2.3   3.5 
factor(tank)8   1.7    0.8  0.7   1.7   2.7 
factor(tank)9  -0.4    0.6 -1.2  -0.3   0.4 
factor(tank)10  1.7    0.8  0.8   1.7   2.7 
factor(tank)11  0.8    0.6 -0.1   0.7   1.6 
factor(tank)12  0.4    0.6 -0.4   0.4   1.1 
factor(tank)13  0.8    0.6 -0.1   0.7   1.6 
factor(tank)14  0.0    0.6 -0.8   0.0   0.8 
factor(tank)15  1.7    0.8  0.7   1.7   2.7 
factor(tank)16  1.7    0.8  0.8   1.7   2.7 
factor(tank)17  2.6    0.7  1.7   2.5   3.5 
factor(tank)18  2.1    0.6  1.4   2.1   2.9 
factor(tank)19  1.8    0.5  1.1   1.8   2.5 
factor(tank)20  3.1    0.8  2.1   3.0   4.2 
factor(tank)21  2.1    0.6  1.4   2.1   2.9 
factor(tank)22  2.1    0.6  1.4   2.1   3.0 
factor(tank)23  2.1    0.6  1.4   2.1   3.0 
factor(tank)24  1.5    0.5  0.9   1.5   2.2 
factor(tank)25 -1.1    0.4 -1.7  -1.1  -0.5 
factor(tank)26  0.1    0.4 -0.4   0.1   0.6 
factor(tank)27 -1.6    0.5 -2.2  -1.5  -0.9 
factor(tank)28 -0.6    0.4 -1.1  -0.6   0.0 
factor(tank)29  0.1    0.4 -0.4   0.1   0.6 
factor(tank)30  1.3    0.5  0.7   1.3   1.9 
factor(tank)31 -0.7    0.4 -1.3  -0.7  -0.2 
factor(tank)32 -0.4    0.4 -0.9  -0.4   0.1 
factor(tank)33  2.9    0.7  2.0   2.8   3.8 
factor(tank)34  2.5    0.6  1.7   2.4   3.2 
factor(tank)35  2.5    0.6  1.8   2.4   3.2 
factor(tank)36  1.9    0.5  1.3   1.9   2.5 
factor(tank)37  1.9    0.5  1.3   1.9   2.5 
factor(tank)38  3.4    0.8  2.4   3.3   4.4 
factor(tank)39  2.5    0.6  1.7   2.4   3.3 
factor(tank)40  2.2    0.5  1.5   2.1   2.8 
factor(tank)41 -1.9    0.5 -2.6  -1.9  -1.3 
factor(tank)42 -0.6    0.4 -1.1  -0.6  -0.2 
factor(tank)43 -0.5    0.3 -1.0  -0.5  -0.1 
factor(tank)44 -0.4    0.3 -0.8  -0.4   0.0 
factor(tank)45  0.5    0.3  0.1   0.5   1.0 
factor(tank)46 -0.6    0.3 -1.1  -0.6  -0.2 
factor(tank)47  1.9    0.5  1.3   1.9   2.5 
factor(tank)48 -0.1    0.3 -0.5  -0.1   0.4 

Fit Diagnostics:
           mean   sd   10%   50%   90%
mean_PPD 15.8    0.4 15.3  15.8  16.3 

The mean_ppd is the sample average posterior predictive distribution of the outcome variable (for details see help('summary.stanreg')).

MCMC diagnostics
               mcse Rhat n_eff
factor(tank)1  0.0  1.0   7193
factor(tank)2  0.0  1.0   8481
factor(tank)3  0.0  1.0   8749
factor(tank)4  0.0  1.0   8034
factor(tank)5  0.0  1.0   8361
factor(tank)6  0.0  1.0   8685
factor(tank)7  0.0  1.0   8758
factor(tank)8  0.0  1.0   7548
factor(tank)9  0.0  1.0  10797
factor(tank)10 0.0  1.0   9170
factor(tank)11 0.0  1.0  13047
factor(tank)12 0.0  1.0   8084
factor(tank)13 0.0  1.0  10430
factor(tank)14 0.0  1.0   8546
factor(tank)15 0.0  1.0   8889
factor(tank)16 0.0  1.0   7329
factor(tank)17 0.0  1.0   6630
factor(tank)18 0.0  1.0   7087
factor(tank)19 0.0  1.0   8826
factor(tank)20 0.0  1.0   7631
factor(tank)21 0.0  1.0   9251
factor(tank)22 0.0  1.0   7996
factor(tank)23 0.0  1.0   8798
factor(tank)24 0.0  1.0   9349
factor(tank)25 0.0  1.0   9922
factor(tank)26 0.0  1.0  10573
factor(tank)27 0.0  1.0   7320
factor(tank)28 0.0  1.0   9880
factor(tank)29 0.0  1.0  10842
factor(tank)30 0.0  1.0  10757
factor(tank)31 0.0  1.0  10144
factor(tank)32 0.0  1.0   9605
factor(tank)33 0.0  1.0   8074
factor(tank)34 0.0  1.0   7950
factor(tank)35 0.0  1.0   8027
factor(tank)36 0.0  1.0   9845
factor(tank)37 0.0  1.0   8055
factor(tank)38 0.0  1.0   7602
factor(tank)39 0.0  1.0   7802
factor(tank)40 0.0  1.0   8322
factor(tank)41 0.0  1.0  10216
factor(tank)42 0.0  1.0   9492
factor(tank)43 0.0  1.0   8436
factor(tank)44 0.0  1.0  10091
factor(tank)45 0.0  1.0  10686
factor(tank)46 0.0  1.0  11131
factor(tank)47 0.0  1.0  10947
factor(tank)48 0.0  1.0  11190
mean_PPD       0.0  1.0   6089
log-posterior  0.1  1.0   1277

For each parameter, mcse is Monte Carlo standard error, n_eff is a crude measure of effective sample size, and Rhat is the potential scale reduction factor on split chains (at convergence Rhat=1).
```


:::
:::





::: {.cell}

```{.r .cell-code}
# Tank intercepts on the log-odds scale, then transformed per draw
draws <- as.matrix(m13.1_rstan)
draws <- draws[, grep("^factor\\(tank\\)", colnames(draws))]

tank_prob_rstan <- tibble(
  tank = seq_len(ncol(draws)),
  mean = colMeans(plogis(draws)),
  lower = apply(plogis(draws), 2, quantile, 0.055),
  upper = apply(plogis(draws), 2, quantile, 0.945)
)
tank_prob_rstan %>%
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-1da1ec50{table-layout:auto;}.cl-1d99dfd8{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-1d9d465a{margin:0;text-align:right;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1d9d6d10{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1d9d6d1a{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1d9d6d24{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-1da1ec50'><thead><tr style="overflow-wrap:break-word;"><th class="cl-1d9d6d10"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">tank</span></p></th><th class="cl-1d9d6d10"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">mean</span></p></th><th class="cl-1d9d6d10"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">lower</span></p></th><th class="cl-1d9d6d10"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">upper</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">1</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.824</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.6423</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.951</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">2</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.891</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7432</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.981</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">3</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.669</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.4413</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.860</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">4</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.893</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7469</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.979</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">5</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.824</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.6421</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.952</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">6</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.824</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.6434</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.952</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">7</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.894</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7520</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.978</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">8</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.822</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.6352</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.954</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">9</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.416</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.2007</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.650</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">10</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.825</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.6379</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.952</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">11</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.666</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.4389</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.857</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">12</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.583</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.3506</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.794</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">13</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.665</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.4348</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.861</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">14</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.500</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.2795</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.723</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">15</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.824</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.6366</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.952</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">16</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.823</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.6360</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.953</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">17</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.915</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.8197</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.976</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">18</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.882</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7787</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.958</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">19</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.847</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7279</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.937</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">20</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.944</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.8655</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.989</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">21</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.882</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7756</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.958</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">22</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.882</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7727</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.961</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">23</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.882</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7711</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.960</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">24</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.813</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.6873</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.915</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">25</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.258</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.1380</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.399</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">26</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.519</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.3689</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.672</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">27</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.187</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.0829</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.313</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">28</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.369</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.2296</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.520</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">29</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.518</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.3706</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.668</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">30</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.777</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.6429</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.888</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">31</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.333</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.1940</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.483</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">32</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.406</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.2578</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.563</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">33</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.935</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.8629</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.982</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">34</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.911</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.8304</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.970</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">35</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.912</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.8331</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.969</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">36</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.862</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7711</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.937</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">37</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.861</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7619</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.938</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">38</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.957</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.9005</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.991</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">39</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.912</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.8281</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.970</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">40</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.888</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7986</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.956</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">41</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.140</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.0601</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.239</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">42</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.351</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.2331</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.481</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">43</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.380</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.2564</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.510</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">44</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.405</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.2810</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.534</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">45</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.621</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.4890</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.745</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">46</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.349</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.2304</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.475</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">47</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.859</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.7626</span></p></td><td class="cl-1d9d6d1a"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.936</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1d9d6d24"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">48</span></p></td><td class="cl-1d9d6d24"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.486</span></p></td><td class="cl-1d9d6d24"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.3546</span></p></td><td class="cl-1d9d6d24"><p class="cl-1d9d465a"><span class="cl-1d99dfd8">0.619</span></p></td></tr></tbody></table></div>
```

:::
:::



::: {.cell}

```{.r .cell-code}
ggplot(tank_prob_rstan, aes(mean)) +
  geom_density(color="indianred",
               fill="indianred",
               alpha=.4) +
  scale_x_continuous(limits=c(0,1),
                     labels=scales::percent) +
  labs(x="",
       y="",
       title="Survival probabilities of tanks",
       caption="rstan 13.1") +
  theme(axis.text.y=element_blank(),
        axis.ticks.y=element_blank())
```

::: {.cell-output-display}
![](rethinking_ch13_files/figure-html/unnamed-chunk-23-1.png){width=672}
:::
:::

Compare estimates across the different package estimations of the same model


::: {.cell}

```{.r .cell-code}
m13.1cp <- tibble(tank=1:48,
                  ulam=m13.1re$p,
                  brms=tank_prob_brms$mean,
                  rstan=tank_prob_rstan$mean) %>%
  mutate(range = round(pmax(ulam, brms, rstan) - pmin(ulam, brms, rstan),3))

m13.1cp %>%
  flextable()
```

::: {.cell-output-display}

```{=html}
<div class="tabwid"><style>.cl-1ddf3a24{table-layout:auto;}.cl-1dd4c512{font-family:'Gill Sans MT';font-size:10pt;font-weight:normal;font-style:normal;text-decoration:none;color:rgba(0, 0, 0, 1.00);background-color:transparent;}.cl-1dd8cedc{margin:0;text-align:right;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);padding-bottom:5pt;padding-top:5pt;padding-left:5pt;padding-right:5pt;line-height: 1;background-color:transparent;}.cl-1dd8fe66{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 1.5pt solid rgba(102, 102, 102, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1dd8fe7a{background-color:transparent;vertical-align: middle;border-bottom: 0 solid rgba(0, 0, 0, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}.cl-1dd8fe7b{background-color:transparent;vertical-align: middle;border-bottom: 1.5pt solid rgba(102, 102, 102, 1.00);border-top: 0 solid rgba(0, 0, 0, 1.00);border-left: 0 solid rgba(0, 0, 0, 1.00);border-right: 0 solid rgba(0, 0, 0, 1.00);margin-bottom:0;margin-top:0;margin-left:0;margin-right:0;}</style><table data-quarto-disable-processing='true' class='cl-1ddf3a24'><thead><tr style="overflow-wrap:break-word;"><th class="cl-1dd8fe66"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">tank</span></p></th><th class="cl-1dd8fe66"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">ulam</span></p></th><th class="cl-1dd8fe66"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">brms</span></p></th><th class="cl-1dd8fe66"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">rstan</span></p></th><th class="cl-1dd8fe66"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">range</span></p></th></tr></thead><tbody><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">1</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.848</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.827</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.824</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.024</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">2</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.918</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.892</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.891</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.026</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">3</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.682</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.665</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.669</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.017</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">4</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.917</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.892</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.893</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.025</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">5</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.847</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.821</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.824</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.025</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">6</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.846</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.825</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.824</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.022</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">7</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.917</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.893</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.894</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.024</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">8</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.848</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.824</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.822</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.025</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">9</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.408</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.415</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.416</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.008</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">10</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.846</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.823</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.825</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.023</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">11</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.684</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.666</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.666</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.018</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">12</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.588</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.580</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.583</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.008</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">13</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.683</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.668</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.665</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.018</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">14</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.500</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.499</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.500</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.001</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">15</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.846</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.824</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.824</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.023</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">16</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.848</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.822</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.823</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.026</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">17</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.927</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.916</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.915</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.012</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">18</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.895</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.883</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.882</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.013</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">19</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.861</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.847</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.847</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.015</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">20</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.957</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.946</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.944</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.012</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">21</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.893</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.882</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.882</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.011</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">22</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.895</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.882</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.882</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.013</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">23</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.894</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.881</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.882</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.013</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">24</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.825</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.812</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.813</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.014</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">25</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.250</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.259</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.258</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.009</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">26</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.519</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.519</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.519</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.001</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">27</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.179</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.188</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.187</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.009</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">28</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.366</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.368</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.369</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.003</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">29</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.518</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.522</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.518</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.004</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">30</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.787</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.777</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.777</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.010</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">31</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.324</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.334</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.333</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.010</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">32</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.403</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.406</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.406</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.003</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">33</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.946</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.936</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.935</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.011</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">34</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.922</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.912</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.911</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.010</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">35</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.922</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.912</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.912</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.010</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">36</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.870</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.861</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.862</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.009</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">37</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.871</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.862</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.861</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.010</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">38</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.967</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.957</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.957</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.010</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">39</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.921</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.911</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.912</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.010</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">40</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.897</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.887</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.888</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.009</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">41</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.129</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.139</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.140</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.011</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">42</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.347</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.351</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.351</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.004</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">43</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.375</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.378</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.380</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.005</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">44</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.400</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.406</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.405</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.006</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">45</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.625</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.621</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.621</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.005</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">46</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.347</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.352</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.349</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.005</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">47</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.871</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.862</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.859</span></p></td><td class="cl-1dd8fe7a"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.012</span></p></td></tr><tr style="overflow-wrap:break-word;"><td class="cl-1dd8fe7b"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">48</span></p></td><td class="cl-1dd8fe7b"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.485</span></p></td><td class="cl-1dd8fe7b"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.487</span></p></td><td class="cl-1dd8fe7b"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.486</span></p></td><td class="cl-1dd8fe7b"><p class="cl-1dd8cedc"><span class="cl-1dd4c512">0.001</span></p></td></tr></tbody></table></div>
```

:::
:::


## Multilevel intercepts

### brms


::: {.cell}

```{.r .cell-code}
# m13.2_brms <- brm(
#   data = dat,
#   family = binomial,
#   S | trials(N) ~ 1 + (1 | tank),
#   prior = c(
#     prior(normal(0, 1.5), class = Intercept),
#     prior(exponential(1), class = sd)
#   ),
#   chains = 4,
#   cores = 4,
#   seed = 5721,
#   backend = "rstan",
#   file = "../models/m13_2_brms"
# )
# 
# m13.2_brms_post <- as_draws_df(m13.2_brms)
# 
# saveRDS(m13.2_brms, "../models/m13_2 brm.rds")
# saveRDS(m13.2_brms_post, file="../models/m13_2_brms_post.rds")

m13.2_brms <- readRDS("../models/m13_2 brm.rds")
m13.2_brms_post <- readRDS("../models/m13_2_brms_post.rds")
```
:::


### rstanarm



::: {.cell}

```{.r .cell-code}
options(mc.cores = parallel::detectCores())

dat_df <- data.frame(
  S = dat$S,
  N = dat$N,
  tank = factor(dat$tank)
)

m13.2_rstanarm <- stan_glmer(
  cbind(surv, density - surv) ~ 1 + (1 | tank),
  data = d,
  family = binomial(link = "logit"),
  prior_intercept = rstanarm::normal(0, 1.5, autoscale = FALSE),
  prior_covariance = decov(),
  chains = 4,
  cores = 4,
  seed = 2859,
  iter = 2000
)
```

::: {.cell-output .cell-output-stderr}

```
Found more than one class "stanfit" in cache; using the first, from namespace 'rstan'
```


:::

::: {.cell-output .cell-output-stderr}

```
Also defined by 'rethinking'
```


:::

::: {.cell-output .cell-output-stderr}

```
Found more than one class "stanfit" in cache; using the first, from namespace 'rstan'
```


:::

::: {.cell-output .cell-output-stderr}

```
Also defined by 'rethinking'
```


:::

::: {.cell-output .cell-output-stderr}

```
Found more than one class "stanfit" in cache; using the first, from namespace 'rstan'
```


:::

::: {.cell-output .cell-output-stderr}

```
Also defined by 'rethinking'
```


:::

::: {.cell-output .cell-output-stderr}

```
Found more than one class "stanfit" in cache; using the first, from namespace 'rstan'
```


:::

::: {.cell-output .cell-output-stderr}

```
Also defined by 'rethinking'
```


:::

::: {.cell-output .cell-output-stderr}

```
Found more than one class "stanfit" in cache; using the first, from namespace 'rstan'
```


:::

::: {.cell-output .cell-output-stderr}

```
Also defined by 'rethinking'
```


:::

```{.r .cell-code}
m13.2_rstanarm_post <- as.data.frame(m13.2_rstanarm)

saveRDS(m13.2_rstanarm, "../models/m13_2_rstanarm.rds")
saveRDS(m13.2_rstanarm_post, "../models/m13_2_rstanarm_post.rds")

m13.2_rstan <- readRDS("../models/m13_2_rstanarm.rds")
m13.2_brms_post <- readRDS("../models/m13_2_rstanarm_post.rds")
```
:::


