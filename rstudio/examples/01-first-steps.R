# =============================================================
#  01 - First steps in R            (Classroom RStudio example)
#  Run a line: put the cursor on it and press Ctrl+Enter
#  Run everything: click "Source" (top right of this panel)
# =============================================================
library(tidyverse)

# 1. Load the example data (synthetic -- not real patients)
survey <- read_csv("data/health_survey.csv", show_col_types = FALSE)

# 2. Look at it
glimpse(survey)
summary(survey$age)

# 3. Summarise by group
survey %>%
  group_by(district) %>%
  summarise(people = n(), malaria_rate = mean(malaria), bednet_use = mean(bednet))

# 4. A first chart (appears in the Plots panel, bottom right)
ggplot(survey, aes(x = district, fill = factor(malaria))) +
  geom_bar(position = "fill") +
  labs(y = "Proportion", fill = "Malaria", title = "Malaria by district") +
  theme_minimal()

# 5. A first statistical test: is bed net use related to malaria?
chisq.test(table(survey$bednet, survey$malaria))
