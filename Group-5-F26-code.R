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

## 13.a) because of outliers, trying log transformed figure. adding log columns for mass and pfu_dose
avonet_competence <- avonet_competence |> 
  mutate(mass_log =log10(mass),
         pfu_dose_log=log10(pfu_dose))
head(avonet_competence)

## 13.b) save updated table with log
write.csv(avonet_competence,"outputs/tables/avonet_competence.csv", row.names = FALSE)

##13.c) graph log mass and log body mass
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

## 17.a) similarly, due to outliers, log table for bodymass vs prev; update and save file with log values
avonet_prevalence <- avonet_prevalence |> 
  mutate(amass_log =log10(mass),
         prevperc_log=log10(prevperc))
write.csv(avonet_prevalence, "outputs/tables/avonet_prevalence.csv", row.names = FALSE)

##17. b) filter out the 0-values
avonet_prevalence_filtered <- avonet_prevalence |> 
  filter(prevperc>0)

str(avonet_prevalence)

##17. c) save table to its own file
write.csv(avonet_prevalence_filtered, "outputs/tables/avonet_prevalence_filtered.csv",row.names = FALSE)

## 18. now log figure for bodymass vs prevalence%
mass_prev_log<-ggplot(avonet_prevalence_filtered,
                aes(amass_log,prevperc_log))+
  geom_point()+
  geom_smooth(method=lm, color="blue", alpha=0.5)+
  xlab("Body mass (g)")+
  ylab("Prevalence (%)")+
  theme_classic()

mass_prev_log

## 19. now, categorizing mass by small, medium, large for avonet_competence, I looked at the dataset manually and divided the groups as equally as possible so that there are approx. equal number of data for each category
avonet_competence <- avonet_competence |> 
  mutate(mass_category = case_when(mass<=77.1 ~ "Small", mass <=312 ~ "Medium", mass >312 ~ "Large" ))

str(avonet_competence)

## 19.a) re-saving file to update for mass_category
write.csv(avonet_competence,"outputs/tables/avonet_competence.csv", row.names = FALSE)

## 20. then, categorizing mass by small, medium, large for avonet_prevalence
avonet_prevalence_filtered <- avonet_prevalence_filtered |> 
  mutate(amass_category = case_when(mass<=77.1 ~ "Small", mass <=312 ~ "Medium", mass >312 ~ "Large" ))

str(avonet_prevalence_filtered)

## 20.a) re-saving file to update for amass_category
write.csv(avonet_prevalence_filtered, "outputs/tables/avonet_prevalence_filtered.csv",row.names = FALSE)

## 21. graphing categorical bodymass vs competence
mass_pfu_cat<-ggplot(avonet_competence,
                     aes(mass_log,pfu_dose_log, colour=mass_category))+
  geom_point()+
  geom_smooth(method=lm, color="black", alpha=0.5)+
  scale_color_manual(name="Body Mass Category", values = c("Small" ="red", "Medium"="orange", "Large"="blue"))+
  xlab("Log Body mass (g)")+
  ylab("Log Mean PFU Dose (PFU/ml)")+
  theme_classic()

mass_pfu_cat

## 22. graphing categorical bodymass vs prevalence
mass_prev_cat<-ggplot(avonet_prevalence_filtered,
                     aes(amass_log,prevperc_log, colour=amass_category))+
  geom_point()+
  geom_smooth(method=lm, color="black", alpha=0.5)+
  scale_color_manual(name="Body Mass Category", values = c("Small" ="red", "Medium"="orange", "Large"="blue"))+
  xlab("Log Body mass (g)")+
  ylab("Prevalence (%)")+
  theme_classic()

mass_prev_cat

## 23. Graphing with bins for competence
mass_pfu_bins <- ggplot(avonet_competence, 
  aes(mass_category, pfu_dose_log, colour = mass_category))+ 
  geom_boxplot(alpha = 0.7)+
  geom_jitter(alpha = 0.3)+
  scale_color_manual(values = c("Small"="red", "Medium"="orange", "Large"="blue"))+
  scale_x_discrete(limits = c("Small", "Medium","Large"))+
  xlab("Body Mass Category")+
  ylab("Log Mean PFU Dose")+
  theme_classic()

mass_pfu_bins

## 24. Graphing with bins for prevalence
mass_prev_bins <- ggplot(avonet_prevalence_filtered, 
                        aes(amass_category, prevperc_log, colour = amass_category))+ 
  geom_boxplot(alpha = 0.7)+
  geom_jitter(alpha = 0.3)+
  scale_color_manual(values = c("Small"="red", "Medium"="orange", "Large"="blue"))+
  scale_x_discrete(limits = c("Small", "Medium","Large"))+
  xlab("Body Mass Category")+
  ylab("Prevalence (%)")+
  theme_classic()

mass_prev_bins

## 25. statistical analyses -- October 27 - new session
head(avonet_prevalence_filtered)
head(avonet_competence)

## note for step 25 --> make sure to reload avonet_competence and avonet_prevalence_filtered, if you are doing a new session! I had to do this ;D, but if you are doing it in one session, no need to reload it or reread the files ;D!

## 25.a)i) anova for pfu to answer "does mean log pfu dose differ among small, medium, and large birds?"
anova_pfu <- aov(pfu_dose_log~mass_category,
                 data = avonet_competence)
summary(anova_pfu)

## 25.a)ii) anova for prev to answer "does mean prevalence differ among the three categories?"
anova_prev <- aov(prevperc_log~amass_category,
                  data=avonet_prevalence_filtered)
summary(anova_prev)
## 25.b)i) linear regression for pfu to answer "does log PFU dose change as log body mass increases?"
lm_pfu <- lm(pfu_dose_log~mass_log,
             avonet_competence)
summary(lm_pfu)

## 25.b)ii) linear regression for prev to answer "does prevalence change as log body mass increases?"
lm_prev <- lm(prevperc_log ~ amass_log,
              data=avonet_prevalence_filtered)
summary(lm_prev)

## 26. checking for quality and goodness of fit via performance model for anova and linear regression; evaluating if chosen models fit the data --> TA Jelany helped; installed performance and see packages

install.packages("performance")
install.packages("see")
library(performance)

check_model(anova_pfu)

check_model(anova_prev)

check_model(lm_pfu)

check_model(lm_prev)

## That's it!!!

