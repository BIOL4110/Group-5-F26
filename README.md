# Group-5-F26
Group 5 

Bird Body Mass & West Nile Virus Transmission

Project investigates the relationship between bird body mass and West Nile Virus (WNV) using competence dose (pfu/ml) and prevalence. Combined bird body mass data from [AVONET](https://figshare.com/s/b990722d72a26b5bfead) with [WNV host competence and prevalence datasets](https://zenodo.org/records/20024101).

Used R to clean and merge datasets, create scatterplots, and boxplots, and perform one-way ANOVA and linear regression for statistical analyses.

DATA SOURCES, CITATION, LICENCE
1. WNV Host Competence and Prevalence
Richter-Boix, A., Rodríguez Grabalosa, J., Bogdanović, N., Cerecedo-Iglesias, C., Wint, W., Olyzadeh, R., Hartung, T., Koopmans, M., Marini, G., Re, D., Sikkema, R., & Bartumeus, F. (2026). WNV host competence and host prevalence [Dataset]. Zenodo. https://doi.org/10.5281/zenodo.20024101

[WNV Host Competence](https://zenodo.org/records/20024101/files/WNV_Host_Competence.xlsx?download=1)
and
[WNV Host Prevalence](https://zenodo.org/records/20024101/files/WNV_Host_Prevalence.xlsx?download=1)


License: Creative Commons Attribution 4.0 International

2. AVONET Bird Morphology Trait Dataset
Tobias, J.A., Sheard, C., Pigot, A.L., Devenish, A.J.M., Yang, J., Sayol, F., et al. (2022) AVONET: morphological, ecological and geographical data for all birds. Ecology Letters, 25, 581–597. https://doi.org/10.1111/ele.13898

[AVONET Body Mass](https://figshare.com/ndownloader/files/34480856?private_link=b990722d72a26b5bfead)

License: Creative Commons Attribution 4.0 International

R SCRIPTS
Only one script, but heavily annotated with steps, in order as well: ["Group-5-F26-code.R"](https://github.com/BIOL4110/Group-5-F26/blob/main/Group-5-F26-code.R)

REQUIRED R PACKAGES
- dplyr: for data cleaning, filtering, summarizing, and joining datasets
- ggplot2: for creating scatterplots, boxplots