library(dplyr)
library(lubridate)
library(ggplot2)
library(stringr)

#------------------------------------------------------------
# Couleurs, source et thème commun (ChatGPT)
#------------------------------------------------------------

bleu <- "#2E86AB"
orange <- "#F18F01"
gris <- "#4D4D4D"

source_graph <- "Source : réalisation de l’auteur à partir des données de data.gouv.fr"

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

#------------------------------------------------------------
# Analyse SMR
#------------------------------------------------------------

SMR <- read.csv2("../Data/smr-20260424.csv")

SMR_base <- SMR %>%
  filter(Motif.de.demande == "Inscription (CT)") %>%
  mutate(
    date_avis = dmy(Date.avis.d.finitif),
    annee = year(date_avis),
    Valeur.SMR = str_squish(Valeur.SMR)
  ) %>%
  filter(
    Valeur.SMR %in% c("Important", "Insuffisant", "Modéré", "Faible"),
    !is.na(date_avis)
  )

SMR_evolution <- bind_rows(
  
  SMR_base %>%
    filter(Valeur.SMR == "Important") %>%
    count(annee, name = "nombre") %>%
    mutate(groupe_SMR = "SMR important"),
  
  SMR_base %>%
    filter(Valeur.SMR %in% c("Insuffisant", "Modéré", "Faible")) %>%
    count(annee, name = "nombre") %>%
    mutate(groupe_SMR = "SMR insuffisant, modéré ou faible"),
  
  SMR_base %>%
    count(annee, name = "nombre") %>%
    mutate(groupe_SMR = "Total SMR")
)

ggplot(SMR_evolution, aes(x = annee, y = nombre, color = groupe_SMR)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 2.5) +
  scale_color_manual(
    values = c(
      "SMR important" = bleu,
      "SMR insuffisant, modéré ou faible" = orange,
      "Total SMR" = gris
    )
  ) +
  labs(
    title = "Évolution annuelle du niveau de SMR",
    subtitle = "Nouveaux médicaments inscrits",
    x = "Année",
    y = "Nombre de médicaments",
    color = "Groupe SMR",
    caption = source_graph
  ) +
  theme_rapport()

#------------------------------------------------------------
# SMR : inscriptions vs extensions d'indication (ChatGPT)
#------------------------------------------------------------

SMR_motif_evolution <- SMR %>%
  mutate(
    date_avis = dmy(Date.avis.d.finitif),
    annee = year(date_avis),
    Motif.de.demande = str_squish(Motif.de.demande),
    
    type_demande = case_when(
      Motif.de.demande %in% c("Inscription (CT)", "Inscriptions (CT)") ~ "Inscription (CT)",
      Motif.de.demande == "Extension d'indication" ~ "Extension d'indication",
      TRUE ~ NA_character_
    )
  ) %>%
  filter(
    !is.na(date_avis),
    !is.na(type_demande)
  ) %>%
  count(annee, type_demande, name = "nombre")

ggplot(SMR_motif_evolution, aes(x = annee, y = nombre, fill = type_demande)) +
  geom_col(position = "dodge", width = 0.75) +
  scale_fill_manual(
    values = c(
      "Inscription (CT)" = bleu,
      "Extension d'indication" = orange
    )
  ) +
  labs(
    title = "Comparaison annuelle entre inscriptions et extensions d’indication",
    subtitle = "Données SMR",
    x = "Année",
    y = "Nombre de médicaments",
    fill = "Motif de demande",
    caption = source_graph
  ) +
  theme_rapport()

#------------------------------------------------------------
# Analyse ASMR
#------------------------------------------------------------

ASMR <- read.csv2("../Data/asmr-20260424.csv")

ASMR_base <- ASMR %>%
  filter(Motif.de.demande == "Inscription (CT)") %>%
  mutate(
    date_avis = dmy(Date.avis.d.finitif),
    annee = year(date_avis),
    Valeur.ASMR = str_squish(Valeur.ASMR)
  ) %>%
  filter(
    Valeur.ASMR %in% c("I", "II", "III", "IV", "V"),
    !is.na(date_avis)
  )

ASMR_evolution <- bind_rows(
  
  ASMR_base %>%
    filter(Valeur.ASMR %in% c("I", "II")) %>%
    count(annee, name = "nombre") %>%
    mutate(groupe_ASMR = "ASMR I-II"),
  
  ASMR_base %>%
    filter(Valeur.ASMR %in% c("III", "IV", "V")) %>%
    count(annee, name = "nombre") %>%
    mutate(groupe_ASMR = "ASMR III-IV-V"),
  
  ASMR_base %>%
    count(annee, name = "nombre") %>%
    mutate(groupe_ASMR = "Total ASMR I à V")
)

ggplot(ASMR_evolution, aes(x = annee, y = nombre, color = groupe_ASMR)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 2.5) +
  scale_color_manual(
    values = c(
      "ASMR I-II" = bleu,
      "ASMR III-IV-V" = orange,
      "Total ASMR I à V" = gris
    )
  ) +
  labs(
    title = "Évolution annuelle du niveau d’ASMR",
    subtitle = "Nouveaux médicaments inscrits",
    x = "Année",
    y = "Nombre de médicaments",
    color = "Groupe ASMR",
    caption = source_graph
  ) +
  theme_rapport()



#------------------------------------------------------------
# ASMR : inscriptions vs extensions d'indication (ChatGPT)
#------------------------------------------------------------

ASMR_motif_evolution <- ASMR %>%
  mutate(
    date_avis = dmy(Date.avis.d.finitif),
    annee = year(date_avis),
    Motif.de.demande = str_squish(Motif.de.demande),
    
    type_demande = case_when(
      Motif.de.demande %in% c("Inscription (CT)", "Inscriptions (CT)") ~ "Inscription (CT)",
      Motif.de.demande == "Extension d'indication" ~ "Extension d'indication",
      TRUE ~ NA_character_
    )
  ) %>%
  filter(
    !is.na(date_avis),
    !is.na(type_demande)
  ) %>%
  count(annee, type_demande, name = "nombre")

ggplot(ASMR_motif_evolution, aes(x = annee, y = nombre, fill = type_demande)) +
  geom_col(position = "dodge", width = 0.75) +
  scale_fill_manual(
    values = c(
      "Inscription (CT)" = bleu,
      "Extension d'indication" = orange
    )
  ) +
  labs(
    title = "Comparaison annuelle entre inscriptions et extensions d’indication",
    subtitle = "Données ASMR",
    x = "Année",
    y = "Nombre de médicaments",
    fill = "Motif de demande",
    caption = source_graph
  ) +
  theme_rapport()



#------------------------------------------------------------
# Répartition des niveaux d'ASMR selon le type de demande
#------------------------------------------------------------

ASMR_motif_niveau_part <- ASMR_motif_niveau %>%
  group_by(type_demande) %>%
  mutate(part = nombre / sum(nombre)) %>%
  ungroup()

ggplot(ASMR_motif_niveau_part, aes(x = type_demande, y = part, fill = groupe_ASMR)) +
  geom_col(position = "fill", width = 0.75) +
  scale_fill_manual(
    values = c(
      "ASMR I-II" = bleu,
      "ASMR III-IV-V" = orange
    )
  ) +
  scale_y_continuous(
    labels = function(x) paste0(round(x * 100), "%")
  ) +
  labs(
    title = "Répartition des niveaux d’ASMR selon le type de demande",
    x = "Type de demande",
    y = "Part des médicaments",
    fill = "Niveau d’ASMR",
    caption = source_graph
  ) +
  theme_rapport()



#------------------------------------------------------------
# Corrélation entre ASMR I-II et total des médicaments inscrits
#------------------------------------------------------------

ASMR_correlation <- ASMR_base %>%
  count(annee, name = "total_medicaments") %>%
  left_join(
    ASMR_base %>%
      filter(Valeur.ASMR %in% c("I", "II")) %>%
      count(annee, name = "asmr_I_II"),
    by = "annee"
  ) %>%
  mutate(
    asmr_I_II = ifelse(is.na(asmr_I_II), 0, asmr_I_II)
  )

correlation_ASMR <- cor(
  ASMR_correlation$asmr_I_II,
  ASMR_correlation$total_medicaments,
  use = "complete.obs",
  method = "pearson"
)

print(correlation_ASMR)



#------------------------------------------------------------
# Part des extensions d'indication dans les demandes ASMR (ChatGPT)
#------------------------------------------------------------

ASMR_pie_motif <- ASMR %>%
  mutate(
    Motif.de.demande = str_squish(Motif.de.demande),
    
    type_demande = case_when(
      Motif.de.demande %in% c("Inscription (CT)", "Inscriptions (CT)") ~ "Inscription (CT)",
      Motif.de.demande == "Extension d'indication" ~ "Extension d'indication",
      TRUE ~ NA_character_
    )
  ) %>%
  filter(!is.na(type_demande)) %>%
  count(type_demande, name = "nombre") %>%
  mutate(
    part = nombre / sum(nombre),
    label = paste0(type_demande, "\n", round(part * 100, 1), "%")
  )

ggplot(ASMR_pie_motif, aes(x = "", y = nombre, fill = type_demande)) +
  geom_col(width = 1, color = "white") +
  coord_polar(theta = "y") +
  geom_text(
    aes(label = label),
    position = position_stack(vjust = 0.5),
    size = 4
  ) +
  scale_fill_manual(
    values = c(
      "Inscription (CT)" = bleu,
      "Extension d'indication" = orange
    )
  ) +
  labs(
    title = "Part des extensions d’indication parmi les demandes ASMR",
    fill = "Type de demande",
    caption = source_graph
  ) +
  theme_void() +
  theme(
    plot.title = element_text(face = "bold", size = 16, hjust = 0.5),
    legend.position = "bottom",
    legend.title = element_text(face = "bold"),
    plot.caption = element_text(size = 7, color = "grey45", hjust = 1)
  )



#------------------------------------------------------------
# Amélioration ASMR (ChatGPT)
#------------------------------------------------------------

asmr_num <- c("I" = 1, "II" = 2, "III" = 3, "IV" = 4, "V" = 5)

ASMR_compare <- ASMR %>%
  mutate(
    Valeur.ASMR = str_squish(Valeur.ASMR),
    Motif.de.demande = str_squish(Motif.de.demande),
    date_avis = dmy(Date.avis.d.finitif)
  ) %>%
  filter(
    Valeur.ASMR %in% c("I", "II", "III", "IV", "V"),
    !is.na(date_avis)
  ) %>%
  arrange(Code.CIS, date_avis)

initial <- ASMR_compare %>%
  filter(Motif.de.demande %in% c("Inscription (CT)", "Inscriptions (CT)")) %>%
  group_by(Code.CIS) %>%
  slice(1) %>%
  ungroup() %>%
  select(
    Code.CIS,
    ASMR_initiale = Valeur.ASMR,
    date_initiale = date_avis
  )

motifs_reeval_asmr <- c(
  "R��valuation ASMR",
  "R��valuation SMR et ASMR",
  "R��valuation suite � r�sultats �tude post-inscription",
  "Nouvel examen suite au d�p�t de nouvelles donn�es",
  "R��valuation suite saisine Minist�res (CT)"
)

reeval <- ASMR_compare %>%
  filter(Motif.de.demande %in% motifs_reeval_asmr) %>%
  group_by(Code.CIS) %>%
  slice_tail(n = 1) %>%
  ungroup() %>%
  select(
    Code.CIS,
    ASMR_finale = Valeur.ASMR,
    date_reevaluation = date_avis,
    motif_reevaluation = Motif.de.demande
  )

ASMR_variation <- initial %>%
  inner_join(reeval, by = "Code.CIS") %>%
  mutate(
    score_initial = asmr_num[ASMR_initiale],
    score_final = asmr_num[ASMR_finale],
    
    evolution = case_when(
      score_final < score_initial ~ "Amélioration",
      score_final > score_initial ~ "Dégradation",
      score_final == score_initial ~ "Inchangé",
      TRUE ~ NA_character_
    ),
    
    transition = paste0(ASMR_initiale, " → ", ASMR_finale)
  )

ASMR_variation %>%
  count(evolution, name = "nombre")

ASMR_variation %>%
  count(transition, sort = TRUE, name = "nombre")

ASMR_ameliorations_I_II <- ASMR_variation %>%
  filter(
    evolution == "Amélioration",
    ASMR_finale %in% c("I", "II")
  )


#------------------------------------------------------------
# Analyse complémentaire : extensions d'indication, ASMR et SMR
#------------------------------------------------------------

# 1. Nombre total d'extensions d'indication dans la base ASMR

ASMR_extensions <- ASMR %>%
  mutate(
    Motif.de.demande = str_squish(Motif.de.demande),
    Valeur.ASMR = str_squish(Valeur.ASMR)
  ) %>%
  filter(
    Motif.de.demande == "Extension d'indication",
    Valeur.ASMR %in% c("I", "II", "III", "IV", "V")
  )

nombre_extensions_ASMR <- nrow(ASMR_extensions)

print(nombre_extensions_ASMR)


# 2. Nombre moyen d'extensions par médicament + ASMR moyen
# Attention : ASMR I = 1 et ASMR V = 5, donc plus la moyenne est basse,
# plus l'amélioration thérapeutique est importante.

ASMR_extensions_resume <- ASMR_extensions %>%
  mutate(
    ASMR_score = asmr_num[Valeur.ASMR]
  ) %>%
  group_by(Code.CIS) %>%
  summarise(
    nombre_extensions = n(),
    ASMR_moyen = mean(ASMR_score, na.rm = TRUE),
    .groups = "drop"
  )

extensions_moyennes_par_medicament <- mean(
  ASMR_extensions_resume$nombre_extensions,
  na.rm = TRUE
)

ASMR_moyen_extensions <- mean(
  ASMR_extensions_resume$ASMR_moyen,
  na.rm = TRUE
)

# Nombre médian d'extensions par médicament

extensions_medianes_par_medicament <- median(
  ASMR_extensions_resume$nombre_extensions,
  na.rm = TRUE
)

print(extensions_medianes_par_medicament)
print(extensions_moyennes_par_medicament)
print(ASMR_moyen_extensions)


# 3. SMR moyen des extensions d'indication
# Codage ordinal : Important = 1, Modéré = 2, Faible = 3, Insuffisant = 4.
# Donc plus la moyenne est basse, plus le SMR est élevé.

smr_num <- c(
  "Important" = 1,
  "Modéré" = 2,
  "Faible" = 3,
  "Insuffisant" = 4
)

SMR_extensions <- SMR %>%
  mutate(
    Motif.de.demande = str_squish(Motif.de.demande),
    Valeur.SMR = str_squish(Valeur.SMR)
  ) %>%
  filter(
    Motif.de.demande == "Extension d'indication",
    Valeur.SMR %in% c("Important", "Modéré", "Faible", "Insuffisant")
  ) %>%
  mutate(
    SMR_score = smr_num[Valeur.SMR]
  )

SMR_moyen_extensions <- mean(
  SMR_extensions$SMR_score,
  na.rm = TRUE
)

print(SMR_moyen_extensions)


# 4. Tableau récapitulatif

resume_extensions <- tibble(
  indicateur = c(
    "Nombre d'extensions d'indication dans la base ASMR",
    "Nombre moyen d'extensions par médicament",
    "Nombre médian d'extensions par médicament",
    "ASMR moyen des extensions d'indication",
    "SMR moyen des extensions d'indication"
  ),
  valeur = c(
    nombre_extensions_ASMR,
    extensions_moyennes_par_medicament,
    extensions_medianes_par_medicament,
    ASMR_moyen_extensions,
    SMR_moyen_extensions
  )
)

print(resume_extensions)
