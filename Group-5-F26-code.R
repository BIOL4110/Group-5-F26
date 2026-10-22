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

## 3. cleaning up by selecting specific variables from avonet dataset 
avonet_clean <- avonet |> 
  select(order,family,species,mass)

head(avonet_clean)

## 4. saving to its own clean file
write.csv(avonet_clean, "data/clean/avonet_clean.csv", row.names = FALSE)

## 5. cleaning up competence dataset and calculating averages for virus_dose and pfu_dose per species
competence_clean <- competence |> 
  group_by(species) |> 
  summarise(pfu_dose = mean(pfu_dose, na.rm = TRUE))

## 6. saving to its own clean file
write.csv(competence_clean, "data/clean/competence_clean.csv", row.names = FALSE)

## 7. renaming and cleaning up prevalence dataset
prevalence <- prevalence |> 
  rename(species=species_name)

prevalence_clean <- prevalence |> 
  select(species,positive_individuals,total_tested)

## 8. saving to its own clean file
write.csv(prevalence_clean,"data/clean/prevalence_clean.csv", row.names = FALSE)

## 9. joining tables by species from avonet and competence datasets
avonet_competence <- competence_clean |> 
  inner_join(avonet_clean, by="species")

head(avonet_competence)

## 10. organizing joined table
avonet_competence <- avonet_competence |> 
  select(order,family,species,mass,pfu_dose)

head(avonet_competence)

## 10. saving joined table to outputs tables 
write.csv(avonet_competence,"outputs/tables/avonet_competence.csv", row.names = FALSE)

## 11. preparing prevalence table by ignoring NA values, solving for prevalence % from positive_individuals / total_tested
prevalence_clean <- prevalence_clean |> 
  group_by(species) |> 
  summarise(positive_individuals=sum(positive_individuals, na.rm = TRUE),
            total_tested=sum(total_tested, na.rm = TRUE)) |> 
  mutate(prevperc=positive_individuals/total_tested *100)
  

## 12. sample figure for bodymass vs competence using avonet_competence table
library(ggplot2)

mass_pfu <- ggplot(avonet_competence,
       aes(mass,pfu_dose))+
  geom_point()+
  xlab("Body mass(g)")+
  ylab("Mean PFU Dose (PFU/ml)")+
  theme_classic()
mass_pfu

## 13. because of outliers, trying log transformed figure. adding log columns for mass and pfu_dose
avonet_competence <- avonet_competence |> 
  mutate(mass_log =log10(mass),
         pfu_dose_log=log10(pfu_dose))

head(avonet_competence)

mass_pfu_log<-ggplot(avonet_competence,
                aes(mass_log,pfu_dose_log))+
  geom_point()+
  geom_smooth(method=lm, color="red", alpha=0.5)+
  xlab("Body mass (g)")+
  ylab("Mean PFU Dose (PFU/ml)")+
  theme_classic()
mass_pfu_log

## 14. now joining to create a table for bodymass vs prevalence %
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

## 17. similarly, due to outliers, log table for bodymass vs prev
avonet_prevalence <- avonet_prevalence |> 
  mutate(amass_log =log10(mass),
         prevperc_log=log10(prevperc))

str(avonet_prevalence)

## 18. now log figure for bodymass vs prevalence%
mass_prev_log<-ggplot(avonet_prevalence,
                aes(amass_log,prevperc_log))+
  geom_point()+
  geom_smooth(method=lm, color="blue", alpha=0.5)+
  xlab("Body mass (g)")+
  ylab("Prevalence (%)")+
  theme_classic()
mass_prev_log

## 19. now, categorizing mass by small, medium, large for avonet_competence

## 20. saving table to its own file

## 21. then, categorizing mass by small, medium, large for avonet_prevalence

## 22. saving table to its own file

## 23. graphing categorical bodymass vs competence

## 24. graphing categorical bodymass vs prevalence

## 25. statistical analyses (if needed)

