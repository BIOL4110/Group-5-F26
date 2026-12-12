# Group-5-F26

## Investigating the relationship between avian body mass and host competence in West Nile virus. 

Blurb: Project investigates the relationship between bird body mass and West Nile Virus (WNV) using competence dose (pfu/ml) and prevalence (%). Combined bird body mass data from [AVONET](https://figshare.com/s/b990722d72a26b5bfead) with [WNV host competence and prevalence datasets](https://zenodo.org/records/20024101).

## PROJECT DESCRIPTION

  This study investigated the existence of a relationship between bird body mass (g) and host competence in relation to West Nile virus, measured through viral load (PFU/mL) and prevalence (%). The project’s aim was to narrow the current knowledge gap between avian life-history traits and host competence, the organism’s ability to sustain and transmit a pathogen, focusing on a single morphological trait. Data utilized in this study was drawn from AVONET and prior literature examining viral load and prevalence, and the bird dataset was contained to the taxa most associated with the spread of WNV. Our central hypothesis predicted that if a greater body mass (g) offers a more suitable host for the pathogen and breeds greater appeal for mosquito vectors due to the larger associated surface area, then avian hosts with relatively greater body mass will see higher viral load and prevalence than those with smaller body masses. Alternatively, our two competing hypotheses predicted that smaller birds and medium-sized birds, respectively, would offer a more suitable host and thus be associated with greater viral load and prevalence.  

##### Used R to clean and merge datasets, create scatterplots and boxplots, and perform one-way ANOVA and linear regression for statistical analyses, as well as perform diagnostic models to see modelfit.

## DATA SOURCES, CITATION, LICENCE
#### 1. WNV Host Competence and Prevalence
Richter-Boix, A., Rodríguez Grabalosa, J., Bogdanović, N., Cerecedo-Iglesias, C., Wint, W., Olyzadeh, R., Hartung, T., Koopmans, M., Marini, G., Re, D., Sikkema, R., & Bartumeus, F. (2026). WNV host competence and host prevalence [Dataset]. Zenodo. https://doi.org/10.5281/zenodo.20024101

[WNV Host Competence](https://zenodo.org/records/20024101/files/WNV_Host_Competence.xlsx?download=1)
and
[WNV Host Prevalence](https://zenodo.org/records/20024101/files/WNV_Host_Prevalence.xlsx?download=1)


License: Creative Commons Attribution 4.0 International

#### 2. AVONET Bird Morphology Trait Dataset
Tobias, J.A., Sheard, C., Pigot, A.L., Devenish, A.J.M., Yang, J., Sayol, F., et al. (2022) AVONET: morphological, ecological and geographical data for all birds. Ecology Letters, 25, 581–597. https://doi.org/10.1111/ele.13898

[AVONET Body Mass](https://figshare.com/ndownloader/files/34480856?private_link=b990722d72a26b5bfead)

License: Creative Commons Attribution 4.0 International

## R SCRIPTS
Only one script, but heavily annotated with steps, in order as well: ["Group-5-F26-code.R"](https://github.com/BIOL4110/Group-5-F26/blob/main/Group-5-F26-code.R)
- Note: first 17-20-ish steps of the R-code script was done in one session since most of it was repetitive steps (one night!), so the first/initial R script commit/upload was big

## REQUIRED R PACKAGES
- dplyr: install.packages("dplyr"); for data cleaning, filtering, summarizing, and joining datasets
- ggplot2: install.packages("ggplot2"); for creating scatterplots, boxplots
- performance: install.packages("performance"); to evaluate if chosen models fit the data and see the quality of modelfit
    - see: install.packages("see"); to generate visuals for diagnostic plots following performance function
- effectsize: install.packages("effectsize"); to calculate for effect size (Eta2) for ANOVA analysis
- viridisLite: install.packages("viridisLite"); for manually choosing colourblind-friendly colors for the graphs
- broom: install.packages("broom"); checking for confidence intervals and standard errors for linear regression
    
## DATA DICTIONARY
Link to [Data Dictionary](https://github.com/BIOL4110/Group-5-F26/blob/main/worddocs/Group5_DataDictionary.docx)

## Final Paper

[Final Paper](https://github.com/BIOL4110/Group-5-F26/blob/main/worddocs/BIOL4110_Group-5_Final-Paper.pdf)

###### Taylor Florence, Mackenzie Hodgins, Georgia Jones, Antoinette Livingston, & Grace Raymond 
    