library(dplyr)
library(tidyr)
library(ggplot2)
library(stringr)
library(lubridate)

#------------------------------------------------------------
# Couleurs, source et thème commun (ChatGPT)
#------------------------------------------------------------

bleu <- "#2E86AB"
orange <- "#F18F01"
gris <- "#AAAAAA"

source_graph <- "Source : réalisation de l’auteur à partir des données de l’ANSM"

theme_rapport <- function() {
  theme_minimal(base_size = 13) +
    theme(
      plot.title = element_text(face = "bold", size = 16, hjust = 0.5),
      plot.subtitle = element_text(size = 11, hjust = 0.5, color = "grey35"),
      plot.caption = element_text(size = 7, color = "grey45", hjust = 1),
      axis.title = element_text(face = "bold"),
      legend.position = "bottom",
      legend.title = element_text(face = "bold"),
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank()
    )
}

theme_camembert <- function() {
  theme_void(base_size = 13) +
    theme(
      plot.title = element_text(face = "bold", size = 16, hjust = 0.5),
      plot.caption = element_text(size = 7, color = "grey45", hjust = 1),
      legend.position = "bottom",
      legend.title = element_text(face = "bold")
    )
}

nettoyer_prix <- function(x) {
  x <- as.character(x)
  x <- gsub(" ", "", x)
  x <- gsub(",", ".", x)
  x <- gsub("[^0-9\\.]", "", x)
  as.numeric(x)
}

#------------------------------------------------------------
# Importation et filtrage AMM active
#------------------------------------------------------------

BDD <- read.csv("../Data/BDD_10-05-2026.csv")

BDD_AMM_Active <- BDD %>%
  filter(Statut.AMM == "AMM Active")

col_brevet <- "Breveté..OUI.NON."
col_generique <- "Groupe.générique..OUI.NON."
col_prix_euros <- "Prix..Euros."
col_prix_us_eur <- "Prix.US..EUR."
col_nom_medoc <- "Titre"

col_hosp <- names(BDD_AMM_Active)[
  str_detect(str_to_lower(names(BDD_AMM_Active)), "hospitalier")
][1]

col_date <- names(BDD_AMM_Active)[
  str_detect(str_to_lower(names(BDD_AMM_Active)), "date") &
    str_detect(str_to_lower(names(BDD_AMM_Active)), "début")
][1]

#------------------------------------------------------------
# Base avec prix renseignés (ChatGPT)
#------------------------------------------------------------

BDD_AMM_Active_prix <- BDD_AMM_Active %>%
  mutate(
    Prix_Euros_num = nettoyer_prix(.data[[col_prix_euros]]),
    Prix_US_EUR_num = nettoyer_prix(.data[[col_prix_us_eur]])
  ) %>%
  filter(
    !is.na(Prix_Euros_num),
    !is.na(Prix_US_EUR_num),
    Prix_Euros_num > 0,
    Prix_US_EUR_num > 0
  )

#------------------------------------------------------------
# Camembert : AMM active
#------------------------------------------------------------

BDD_camembert <- BDD_AMM_Active %>%
  mutate(
    Brevete = str_to_upper(str_trim(as.character(.data[[col_brevet]]))),
    Generique = str_to_upper(str_trim(as.character(.data[[col_generique]]))),
    Categorie = case_when(
      Brevete == "OUI" ~ "Breveté",
      Generique == "OUI" ~ "Générique",
      TRUE ~ "Ni breveté ni générique"
    )
  ) %>%
  count(Categorie) %>%
  mutate(
    Pourcentage = n / sum(n) * 100,
    Label = paste0(Categorie, "\n", round(Pourcentage, 1), "%")
  )

ggplot(BDD_camembert, aes(x = "", y = n, fill = Categorie)) +
  geom_col(width = 1, color = "white") +
  coord_polar(theta = "y") +
  geom_text(
    aes(label = Label),
    position = position_stack(vjust = 0.5),
    size = 4
  ) +
  scale_fill_manual(
    values = c(
      "Breveté" = bleu,
      "Générique" = orange,
      "Ni breveté ni générique" = gris
    )
  ) +
  labs(
    title = "Répartition des MITM avec AMM active",
    fill = "Catégorie",
    caption = source_graph
  ) +
  theme_camembert()

#------------------------------------------------------------
# Camembert : AMM active avec prix renseignés (ChatGPT)
#------------------------------------------------------------

BDD_camembert_prix <- BDD_AMM_Active_prix %>%
  mutate(
    Brevete = str_to_upper(str_trim(as.character(.data[[col_brevet]]))),
    Generique = str_to_upper(str_trim(as.character(.data[[col_generique]]))),
    Categorie = case_when(
      Brevete == "OUI" ~ "Breveté",
      Generique == "OUI" ~ "Générique",
      TRUE ~ "Ni breveté ni générique"
    )
  ) %>%
  count(Categorie) %>%
  mutate(
    Pourcentage = n / sum(n) * 100,
    Label = paste0(Categorie, "\n", round(Pourcentage, 1), "%")
  )

ggplot(BDD_camembert_prix, aes(x = "", y = n, fill = Categorie)) +
  geom_col(width = 1, color = "white") +
  coord_polar(theta = "y") +
  geom_text(
    aes(label = Label),
    position = position_stack(vjust = 0.5),
    size = 4
  ) +
  scale_fill_manual(
    values = c(
      "Breveté" = bleu,
      "Générique" = orange,
      "Ni breveté ni générique" = gris
    )
  ) +
  labs(
    title = "Répartition des MITM avec AMM active et prix renseignés",
    fill = "Catégorie",
    caption = source_graph
  ) +
  theme_camembert()

#------------------------------------------------------------
# Médicaments hospitaliers : comparaison des deux bases (ChatGPT)
#------------------------------------------------------------

BDD_hospitalier <- bind_rows(
  BDD_AMM_Active %>%
    mutate(Base = "AMM active"),
  
  BDD_AMM_Active_prix %>%
    mutate(Base = "AMM active avec prix")
) %>%
  mutate(
    Hospitalier = str_to_upper(str_trim(as.character(.data[[col_hosp]])))
  ) %>%
  filter(
    !is.na(Hospitalier),
    Hospitalier != "",
    Hospitalier %in% c("OUI", "NON")
  ) %>%
  count(Base, Hospitalier) %>%
  group_by(Base) %>%
  mutate(
    Pourcentage = n / sum(n) * 100,
    Label = paste0(n, "\n", round(Pourcentage, 1), "%")
  ) %>%
  ungroup()

ggplot(BDD_hospitalier, aes(x = Hospitalier, y = n, fill = Hospitalier)) +
  geom_col(width = 0.7) +
  geom_text(
    aes(label = Label),
    vjust = -0.3,
    size = 4
  ) +
  facet_wrap(~ Base) +
  scale_fill_manual(
    values = c(
      "OUI" = bleu,
      "NON" = orange
    )
  ) +
  labs(
    title = "Répartition des MITM hospitaliers",
    x = "Médicament hospitalier",
    y = "Nombre de médicaments",
    fill = "Réponse",
    caption = source_graph
  ) +
  theme_rapport()

#------------------------------------------------------------
# Durée moyenne depuis la date de début
#------------------------------------------------------------

date_reference <- as.Date("2026-05-10")

preparer_dates <- function(data, nom_base) {
  data %>%
    mutate(
      Base = nom_base,
      Date_debut = dmy(as.character(.data[[col_date]])),
      Duree_jours = as.numeric(date_reference - Date_debut),
      Duree_annees = Duree_jours / 365.25
    ) %>%
    filter(
      !is.na(Date_debut),
      !is.na(Duree_jours),
      Duree_jours >= 0
    )
}

BDD_dates <- bind_rows(
  preparer_dates(BDD_AMM_Active, "AMM active"),
  preparer_dates(BDD_AMM_Active_prix, "AMM active avec prix")
)

duree_moyenne <- BDD_dates %>%
  group_by(Base) %>%
  summarise(
    Nombre_observations = n(),
    Date_debut_min = min(Date_debut),
    Date_debut_max = max(Date_debut),
    Duree_moyenne_jours = round(mean(Duree_jours), 1),
    Duree_moyenne_annees = round(mean(Duree_annees), 2),
    .groups = "drop"
  )

duree_moyenne

#------------------------------------------------------------
# Distribution des dates de début (ChatGPT)
#------------------------------------------------------------

ggplot(BDD_dates, aes(x = Date_debut, fill = Base)) +
  geom_histogram(
    binwidth = 30,
    alpha = 0.65,
    position = "identity",
    color = "white",
    linewidth = 0.3
  ) +
  scale_x_date(
    date_breaks = "1 year",
    date_labels = "%Y"
  ) +
  scale_y_continuous(
    labels = function(x) format(x, big.mark = " ", scientific = FALSE),
    expand = expansion(mult = c(0, 0.08))
  ) +
  scale_fill_manual(
    values = c(
      "AMM active" = bleu,
      "AMM active avec prix" = orange
    )
  ) +
  labs(
    title = "Distribution des dates de début",
    subtitle = "Comparaison entre les médicaments avec AMM active et ceux avec prix renseignés",
    x = "Année de début",
    y = "Nombre de médicaments",
    fill = "Base étudiée",
    caption = source_graph
  ) +
  theme_rapport() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

#------------------------------------------------------------
# Courbe de distribution des prix (ChatGPT)
#------------------------------------------------------------

BDD_prix_distribution <- BDD_AMM_Active_prix %>%
  select(Prix_Euros_num, Prix_US_EUR_num) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Variable",
    values_to = "Prix"
  ) %>%
  filter(
    !is.na(Prix),
    Prix > 0
  ) %>%
  mutate(
    Variable = recode(
      Variable,
      "Prix_Euros_num" = "Prix en euros",
      "Prix_US_EUR_num" = "Prix US converti en euros"
    )
  )

ggplot(BDD_prix_distribution, aes(x = Prix, color = Variable, fill = Variable)) +
  geom_density(
    alpha = 0.25,
    linewidth = 1.2
  ) +
  scale_x_log10() +
  scale_color_manual(
    values = c(
      "Prix en euros" = bleu,
      "Prix US converti en euros" = orange
    )
  ) +
  scale_fill_manual(
    values = c(
      "Prix en euros" = bleu,
      "Prix US converti en euros" = orange
    )
  ) +
  labs(
    title = "Distribution des prix des MITM en France et aux USA",
    subtitle = "Comparaison entre les prix en euros et les prix américains convertis en euros",
    x = "Prix, échelle logarithmique",
    y = "Densité",
    color = "Variable",
    fill = "Variable",
    caption = source_graph
  ) +
  theme_rapport()

#------------------------------------------------------------
# Comparaison des prix pour les mêmes médicaments génériques (ChatGPT)
#------------------------------------------------------------

BDD_generiques_barres <- BDD_AMM_Active_prix %>%
  mutate(
    Generique = str_to_upper(str_trim(as.character(.data[[col_generique]]))),
    Medicament = as.character(.data[[col_nom_medoc]]),
    Prix_Euros = Prix_Euros_num,
    Prix_US_EUR = Prix_US_EUR_num
  ) %>%
  filter(
    Generique == "OUI",
    !is.na(Prix_Euros),
    !is.na(Prix_US_EUR),
    Prix_Euros > 0,
    Prix_US_EUR > 0
  ) %>%
  mutate(
    Ecart = abs(Prix_US_EUR - Prix_Euros)
  ) %>%
  arrange(desc(Ecart)) %>%
  slice_head(n = 20) %>%
  mutate(
    Medicament = factor(Medicament, levels = rev(unique(Medicament)))
  ) %>%
  select(Medicament, Prix_Euros, Prix_US_EUR) %>%
  pivot_longer(
    cols = c(Prix_Euros, Prix_US_EUR),
    names_to = "Type_prix",
    values_to = "Prix"
  ) %>%
  mutate(
    Type_prix = recode(
      Type_prix,
      "Prix_Euros" = "Prix en euros",
      "Prix_US_EUR" = "Prix US converti en euros"
    )
  )

ggplot(BDD_generiques_barres, aes(x = Medicament, y = Prix, fill = Type_prix)) +
  geom_col(position = "dodge", width = 0.75) +
  coord_flip() +
  scale_fill_manual(
    values = c(
      "Prix en euros" = bleu,
      "Prix US converti en euros" = orange
    )
  ) +
  labs(
    title = "Comparaison des prix pour les mêmes médicaments génériques",
    subtitle = "Prix en euros vs prix américain converti en euros",
    x = "Médicament générique",
    y = "Prix en euros",
    fill = "Type de prix",
    caption = source_graph
  ) +
  theme_rapport()

#------------------------------------------------------------
# Répartition des domaines médicaux
#------------------------------------------------------------

BDD_domaines <- BDD_AMM_Active %>%
  mutate(
    Domaine_medical = as.character(Domaine.s..médical.aux.)
  ) %>%
  filter(
    !is.na(Domaine_medical),
    Domaine_medical != ""
  ) %>%
  separate_rows(Domaine_medical, sep = ",") %>%
  mutate(
    Domaine_medical = str_trim(Domaine_medical)
  ) %>%
  count(Domaine_medical, sort = TRUE) %>%
  mutate(
    Pourcentage = round(n / sum(n) * 100, 2)
  )

BDD_domaines


#------------------------------------------------------------
# Courbe de distribution des prix :
# médicaments ni brevetés ni génériques (ChatGPT)
#------------------------------------------------------------

BDD_prix_distribution_ni_brevet_ni_generique <- BDD_AMM_Active_prix %>%
  mutate(
    Brevete = str_to_upper(str_trim(as.character(.data[[col_brevet]]))),
    Generique = str_to_upper(str_trim(as.character(.data[[col_generique]])))
  ) %>%
  filter(
    Brevete != "OUI",
    Generique != "OUI"
  ) %>%
  select(Prix_Euros_num, Prix_US_EUR_num) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Variable",
    values_to = "Prix"
  ) %>%
  filter(
    !is.na(Prix),
    Prix > 0
  ) %>%
  mutate(
    Variable = recode(
      Variable,
      "Prix_Euros_num" = "Prix en euros",
      "Prix_US_EUR_num" = "Prix US converti en euros"
    )
  )

ggplot(BDD_prix_distribution_ni_brevet_ni_generique, aes(x = Prix, color = Variable, fill = Variable)) +
  geom_density(
    alpha = 0.25,
    linewidth = 1.2
  ) +
  scale_x_log10() +
  scale_color_manual(
    values = c(
      "Prix en euros" = bleu,
      "Prix US converti en euros" = orange
    )
  ) +
  scale_fill_manual(
    values = c(
      "Prix en euros" = bleu,
      "Prix US converti en euros" = orange
    )
  ) +
  labs(
    title = "Distribution des prix des MITM ni brevetés ni génériques",
    subtitle = "Comparaison entre les prix en euros et les prix américains convertis en euros",
    x = "Prix, échelle logarithmique",
    y = "Densité",
    color = "Variable",
    fill = "Variable",
    caption = source_graph
  ) +
  theme_rapport()

