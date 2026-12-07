## 0. install.packages
install.packages("performance")
install.packages("see")
install.packages("effectsize") ## from https://www.rdocumentation.org/packages/effectsize/versions/1.0.0/topics/effectsize-package

## 1.loading datasets
competence <- read.csv("data/raw/WNV_Host_Competence.csv")
prevalence <- read.csv("data/raw/WNV_Host_Prevalence.csv")
avonet <- read.csv("data/raw/AVONET_mass.csv")
head(avonet)
head(competence)
head(prevalence)
str(competence)
str(avonet)
str(prevalence)

library(dplyr)

## 2.cleaning up avonet dataset by renaming species, family, order headers
avonet <- avonet |> 
  rename(species=Species3,
         mass=Mass,
         family=Family3,
         order=Order3)

head(avonet)

## 3. cleaning up by selecting specific variables (order, family, species, body mass) from avonet dataset 
avonet_clean <- avonet |> 
  select(order,family,species,mass)

head(avonet_clean)

## 4. saving cleaned file to data/clean
write.csv(avonet_clean, "data/clean/avonet_clean.csv", row.names = FALSE)

## 5. cleaning up competence dataset and calculating averages for pfu_dose per species
competence_clean <- competence |> 
  group_by(species) |> 
  summarise(pfu_dose = mean(pfu_dose, na.rm = TRUE))

## 6. saving cleaned file to data/clean
write.csv(competence_clean, "data/clean/competence_clean.csv", row.names = FALSE)

## 7. renaming species_name to species to prepare for joining, and cleaning up prevalence dataset by selecting for variables (species, positive_individuals, total_tested)
prevalence <- prevalence |> 
  rename(species=species_name)

prevalence_clean <- prevalence |> 
  select(species,positive_individuals,total_tested)

## 8. saving cleaned file to data/clean
write.csv(prevalence_clean,"data/clean/prevalence_clean.csv", row.names = FALSE)

## 9.a) preparing prevalence table for joining by filtering out and ignoring NA values, solving for prevalence % from positive_individuals / total_tested
prevalence_clean <- prevalence_clean |> 
  group_by(species) |> 
  summarise(positive_individuals=sum(positive_individuals, na.rm = TRUE),
            total_tested=sum(total_tested, na.rm = TRUE)) |> 
  mutate(prevperc=positive_individuals/total_tested *100)

## 9.b) updating and saving file to data/clean
write.csv(prevalence_clean,"data/clean/prevalence_clean.csv", row.names = FALSE)

## 10. joining tables by "species" from avonet and competence datasets
avonet_competence <- competence_clean |> 
  inner_join(avonet_clean, by="species")

head(avonet_competence)

## 11.a) because columns are not in order --> organizing joined table so that the columns are in order of: order, family, species, mass, pfu_dose
avonet_competence <- avonet_competence |> 
  select(order,family,species,mass,pfu_dose)

head(avonet_competence)

## 11.b) saving the organized joined table to outputs/tables 
write.csv(avonet_competence,"outputs/tables/avonet_competence.csv", row.names = FALSE)
  
## 12. run ggplot2, sample figure for bodymass vs competence using avonet_competence table
library(ggplot2)

mass_pfu <- ggplot(avonet_competence,
       aes(mass,pfu_dose))+
  geom_point()+
  xlab("Body mass(g)")+
  ylab("Mean PFU Dose (PFU/ml)")+
  theme_classic()
mass_pfu

## 13.a) because of the outliers, graph looks wonky, so now, trying log transformed figure to fix this issue. adding columns for log mass and log pfu_dose. using log10 to make numbers easier and more consistent and for avoiding skewness
avonet_competence <- avonet_competence |> 
  mutate(mass_log =log10(mass),
         pfu_dose_log=log10(pfu_dose))
head(avonet_competence)

## 13.b) save updated table with log to outputs/tables
write.csv(avonet_competence,"outputs/tables/avonet_competence.csv", row.names = FALSE)

## 13.c) non-categorized graph of log pfu_dose and log body mass
mass_pfu_log<-ggplot(avonet_competence,
                aes(mass_log,pfu_dose_log))+
  geom_point()+
  geom_smooth(method=lm, color="red", alpha=0.5)+
  xlab("Log10 body mass")+
  ylab("Log10 mean PFU dose")+
  theme_classic(base_size = 15) ## base_size for font size
mass_pfu_log

## 13.d) save graph
ggsave("outputs/figures/mass_pfu_log.png", plot = mass_pfu_log, width = 8, height = 6, dpi = 300)

## 14. continuing to prevalence data now, joining prevalence and avonet to create a table for bodymass vs prevalence %
avonet_prevalence <- avonet_clean |> 
  inner_join(prevalence_clean, by="species")

str(avonet_prevalence)

## 15. saving table to outputs tables
write.csv(avonet_prevalence, "outputs/tables/avonet_prevalence.csv", row.names = FALSE)

## 16. sample figure for bodymass vs prev
mass_prev <- ggplot(avonet_prevalence,
               aes(mass,prevperc))+
  geom_point()+
  xlab("Body mass(g)")+
  ylab("Prevalence (%)")+
  theme_classic()
mass_prev

## 17.a) similarly, due to outliers, log table for bodymass vs prev
avonet_prevalence <- avonet_prevalence |> 
  mutate(amass_log =log10(mass),
         prevperc_log=log10(prevperc))

## 17. b) update and save table to its own file
write.csv(avonet_prevalence, "outputs/tables/avonet_prevalence.csv", row.names = FALSE)

## 17. c) filter out the 0-values
avonet_prevalence_filtered <- avonet_prevalence |> 
  filter(prevperc>0)

str(avonet_prevalence_filtered)

## 17. d) save table to its own file
write.csv(avonet_prevalence_filtered, "outputs/tables/avonet_prevalence_filtered.csv",row.names = FALSE)

## 18.a) now, log figure for bodymass vs prevalence%
mass_prev_log<-ggplot(avonet_prevalence_filtered,
                aes(amass_log,prevperc_log))+
  geom_point()+
  geom_smooth(method=lm, color="blue", alpha=0.5)+
  xlab("Log10 body mass")+
  ylab("Log10 prevalence")+
  theme_classic(base_size = 15)

mass_prev_log

## 18.b) save graph
ggsave("outputs/figures/mass_prev_log.png", plot = mass_prev_log, width = 8, height = 6, dpi = 300)

## 19.a) now, categorizing mass by small, medium, large for avonet_competence, I looked at the dataset manually and divided the groups as equally as possible so that there are approx. equal number of data for each category, large = 23, medium = 23, small = 24
avonet_competence <- avonet_competence |> 
  mutate(mass_category = case_when(mass<=77.1 ~ "Small", mass <=312 ~ "Medium", mass >312 ~ "Large" ))

str(avonet_competence)

## 19.b) re-saving file to update for mass_category
write.csv(avonet_competence,"outputs/tables/avonet_competence.csv", row.names = FALSE)

## 20.a) then, categorizing mass by small, medium, large for avonet_prevalence so that each category has approx. equal number of data, large = 9, medium = 8, small = 9
avonet_prevalence_filtered <- avonet_prevalence_filtered |> 
  mutate(amass_category = case_when(mass<=220.8 ~ "Small", mass <=843.4 ~ "Medium", mass >843.3 ~ "Large" ))

str(avonet_prevalence_filtered)

## 20.b) re-saving file to update for amass_category
write.csv(avonet_prevalence_filtered, "outputs/tables/avonet_prevalence_filtered.csv",row.names = FALSE)

## note: running library(viridisLite) to manually choose color palettes, choosing specific colours but still color-blind friendly
library(viridisLite)
viridis(10)
plasma(10)

## 21.a) graphing categorical bodymass vs competence
mass_pfu_cat<-ggplot(avonet_competence,
                     aes(mass_log,pfu_dose_log))+
  geom_point(aes(color = mass_category, shape = mass_category))+
  geom_smooth(method="lm", color="red", alpha=0.3)+
  scale_color_viridis_d(option="turbo")+ ## using a different color scheme but still colourblind friendly by using option="__"
  scale_color_manual(values = c("Large" = "#47039FFF","Medium"="#9C179EFF", "Small"="#FA9E3BFF"))+
  labs(color = "Body Mass Category", shape = "Body Mass Category")+ ## legend title
  xlab("Log10 body mass")+
  ylab("Log10 mean PFU Dose")+
  theme_classic(base_size = 15)

mass_pfu_cat

## 21.b) save graph
ggsave("outputs/figures/mass_pfu_cat.png", plot = mass_pfu_cat, width = 8, height = 6, dpi = 300)

## 22.a) graphing categorical bodymass vs prevalence%
mass_prev_cat<-ggplot(avonet_prevalence_filtered,aes(amass_log,prevperc_log))+
  geom_point(aes(colour = amass_category, shape = amass_category))+
  geom_smooth(method=lm, color="blue", alpha=0.3)+
  scale_color_viridis_d(option = "viridis")+
  scale_color_manual(values = c("Large" = "#440154FF","Medium"="#26828EFF", "Small"="#B4DE2CFF"))+
  labs(color = "Body Mass Category", shape = "Body Mass Category")+
  xlab("Log10 body mass")+
  ylab("Log10 prevalence")+
  theme_classic(base_size = 15)
  
mass_prev_cat

## 22.b) save graph
ggsave("outputs/figures/mass_prev_cat.png", plot = mass_prev_cat, width = 8, height = 6, dpi = 300)

## 23.a) Graphing with boxplots/bins for competence
mass_pfu_box <- ggplot(avonet_competence, 
  aes(mass_category, pfu_dose_log))+ 
  geom_boxplot(aes(colour = mass_category), outlier.shape = NA)+ ## added outlier.shape = NA to remove/ignore the default dots that geom_boxplot automatically puts for outlier values
  geom_jitter(aes(colour = mass_category, shape = mass_category),size = 2, alpha = 0.7)+
  scale_color_viridis_d(option = "turbo")+
  scale_color_manual(values = c("Large" = "#47039FFF","Medium"="#9C179EFF", "Small"="#FA9E3BFF"))+
  scale_x_discrete(limits = c("Small", "Medium","Large"))+
  labs(color = "Body Mass Category", shape = "Body Mass Category")+
  xlab("Body mass category")+
  ylab("Log10 mean PFU dose")+
  theme_classic(base_size = 15)

mass_pfu_box

## 23.b) save graph
ggsave("outputs/figures/mass_pfu_box.png", plot = mass_pfu_box, width = 8, height = 6, dpi = 300)

## 24.a) Graphing with bins for prevalence
mass_prev_box <- ggplot(avonet_prevalence_filtered, 
                        aes(amass_category, prevperc_log))+ 
  geom_boxplot(aes(colour = amass_category), outlier.shape = NA)+
  geom_jitter(aes(colour = amass_category, shape = amass_category), size= 2, alpha = 0.7)+
  scale_color_viridis_d()+
  scale_color_manual(values = c("Large" = "#440154FF","Medium"="#26828EFF", "Small"="#B4DE2CFF"))+
  scale_x_discrete(limits = c("Small", "Medium","Large"))+
  labs(color = "Body Mass Category", shape = "Body Mass Category")+
  xlab("Body mass category")+
  ylab("Log10 prevalence")+
  theme_classic(base_size = 15)

mass_prev_box

## 24.b) save graph
ggsave("outputs/figures/mass_prev_box.png", plot = mass_prev_box, width = 8, height = 6, dpi = 300)

## 25.a) statistical analyses - Oct 27 new session

## note for step 25 --> make sure to reload avonet_competence and avonet_prevalence_filtered if you are doing a new session! I had to do this ;D, but if you are doing it in one session, no need to reload it or reread the files ;D!
read.csv("outputs/tables/avonet_competence.csv")
read.csv("outputs/tables/avonet_prevalence_filtered.csv")
head(avonet_prevalence_filtered)
head(avonet_competence)

## 25.b)i) ANOVA for pfu to answer if mean log pfu dose differ among small, medium, and large birds?
anova_pfu <- aov(pfu_dose_log~mass_category,
                 data = avonet_competence)
summary(anova_pfu)

## 25.b)ii) ANOVA for prev to answer if mean prevalence differ among small, medium, and large birds?
anova_prev <- aov(prevperc_log~amass_category,
                  data=avonet_prevalence_filtered)
summary(anova_prev)

## 25.c)i) linear regression for pfu to answer if log PFU dose increase/decrease as log body mass increase/decrease?
lm_pfu <- lm(pfu_dose_log~mass_log,
             avonet_competence)
summary(lm_pfu)

## 25.c)ii) linear regression for prevalence to answer if prevalence increase/decrease as log body mass increase/decrease?
lm_prev <- lm(prevperc_log ~ amass_log,
              data=avonet_prevalence_filtered)
summary(lm_prev)

## 25.d) checking for confidence intervals and standard errors for linear regression -- forgot what date I did this, think it was November 3 session

library(broom)
tidy(lm_pfu,conf.int=TRUE)
tidy(lm_prev, conf.int=TRUE)

## 25.e) to calculate effect size for ANOVA, install.packages("effectsize") if you haven't yet; side note, this was so hard to find but after searching for so long I finally found a package that calculates effect size for ANOVA: from https://www.rdocumentation.org/packages/effectsize/versions/1.0.0/topics/effectsize-package
library(effectsize)
effectsize(anova_pfu)
effectsize(anova_prev)

## 26. checking for quality and goodness of fit via performance model for anova and linear regression; evaluating if chosen models fit the data --> TA Jelany helped; installed performance and see packages - This was done before November 3 session, most likely week of October 26 lab... then save the models

## note for step 26, please install packages if you do not have it!

library(performance)

## performance anova_pfu
png("outputs/figures/perf_anova_pfu.png", width = 3600, height = 2400, units = "px", res = 300)
check_model(anova_pfu)

dev.off()

## performance anova_prev
png("outputs/figures/perf_anova_prev.png", width = 3600, height = 2400, units = "px", res = 300)
check_model(anova_prev)

dev.off()

##performance lm_pfu
png("outputs/figures/perf_lm_pfu.png", width = 3600, height = 2400, units = "px", res = 300)
check_model(lm_pfu)
dev.off()

## performance lm_prev
png("outputs/figures/perf_lm_prev.png", width = 3600, height = 2400, units = "px", res = 300)
check_model(lm_prev)
dev.off()

## 27. saving analyses tables to outputs/tables

write.csv(tidy(anova_pfu), "outputs/tables/anova_pfu.csv", row.names = FALSE)

write.csv(tidy(anova_prev), "outputs/tables/anova_prev.csv", row.names = FALSE)

write.csv(tidy(lm_pfu, conf.int = TRUE), "outputs/tables/lm_pfu.csv", row.names = FALSE)

write.csv(tidy(lm_prev, conf.int = TRUE), "outputs/tables/lm_prev.csv", row.names = FALSE)

write.csv(glance(lm_pfu), "outputs/tables/lm_pfu_stats.csv", row.names = FALSE)

write.csv(glance(lm_prev), "outputs/tables/lm_prev_stats.csv", row.names = FALSE)

write.csv(effectsize(anova_pfu), "outputs/tables/anova_pfu_es.csv", row.names = FALSE)

write.csv(effectsize(anova_prev), "outputs/tables/anova_prev_es.csv", row.names = FALSE)
## That's it!!!

