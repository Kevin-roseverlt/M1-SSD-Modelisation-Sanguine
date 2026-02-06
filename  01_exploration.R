if (!require("tidyverse"))install.packages("tidyverse")
if (!require("ggcorrplot")) install.packages("ggcorrplot")
if (!require("Factoshiny"))install.packages("Factoshiny")
library(ggcorrplot)
library(tidyverse)
library(Factoshiny)


setwd("~/M1-SSD-Modelisation-Sanguine/data")

# ---------------------------------------------------------
          ###   OBJECTIF 1 ###
# ---------------------------------------------------------


# ---------------------------------------------------------
###  Analyse Univarié et Bivariée
# ---------------------------------------------------------

cimd <- read_csv("dataset.csv") %>%
  select(-Directory, -NO)
head(cimd)
summary(cimd)
# ---------------------------------------------------------
#  Histogramme du Volume des GR (reduced_volume)
# ---------------------------------------------------------
plot_hist <- ggplot(cimd, aes(x = reduced_volume)) +
  geom_histogram(bins = 30, fill = "#4E79A7", color = "white", alpha = 0.8) +
  labs(
    title = "Distribution des Volumes Réduits",
    subtitle = "Majorité des globules autour de 0.9-1.0 (sphériques) ?",
    x = "Volume Réduit (reduced_volume)",
    y = "Nombre de simulations"
  ) +
  theme_minimal()

print(plot_hist)
# ---------------------------------------------------------
# Histogramme de la variable cible 'f'
# ---------------------------------------------------------

plot_hist_f <- ggplot(cimd, aes(x = f)) +
  geom_histogram(bins = 30, fill = "#E15759", color = "white", alpha = 0.8) +
  labs(
    title = "Distribution du Signal Électrique (f)",
    subtitle = "C'est la variable 'Output' que l'on cherchera à prédire",
    x = "Amplitude du Signal (f en %)",
    y = "Nombre de simulations"
  ) +
  theme_minimal()

print(plot_hist_f)

# ---------------------------------------------------------
# Nuage de points Volume vs Signal (f)
# Colorié par l'orientation (offplan_orientation)
# ---------------------------------------------------------
# Le mail de ton prof dit : "Comprendre le lien inputs -> f"
plot_scatter <- ggplot(cimd, aes(x = reduced_volume, y = f, color = offplan_orientation)) +
  geom_point(alpha = 0.6, size = 2) +
  scale_color_viridis_c(option = "magma") + # Jolie palette de couleurs
  labs(
    title = "Lien entre Volume et Signal (f)",
    subtitle = "La couleur indique l'orientation du globule",
    x = "Volume Réduit (Input)",
    y = "Amplitude du Signal f (Output)"
  ) +
  theme_minimal()

print(plot_scatter)

# ---------------------------------------------------------
# Matrice de Corrélation (Heatmap)
# ---------------------------------------------------------

# Calcul de la corrélation
matrice_corr <- cor(cimd, use = "complete.obs")

# Affichage graphique
plot_corr <- ggcorrplot(matrice_corr, 
                        method = "square", 
                        type = "lower", 
                        lab = TRUE, 
                        lab_size = 3, 
                        colors = c("#E46726", "white", "#6D9EC1"),
                        title = "Matrice de Corrélation : Qui influence f ?",
                        tl.cex = 10) # Taille du texte

print(plot_corr)


# -----------------------------------------------------------------------------
### Réaliser l'Analyse en Composantes Principales (ACP) Globale
# -----------------------------------------------------------------------------

# 1. Installation et Chargement des "Outils"
# FactoMineR : Le moteur de calcul (créé par des chercheurs français)
# factoextra : Pour faire de beaux graphiques à partir des résultats
if (!require("FactoMineR")) install.packages("FactoMineR")
if (!require("factoextra")) install.packages("factoextra")

library(FactoMineR)
library(factoextra)

 
# -----------------------------------------------------------------------------
# 2. Le Calcul de l'ACP (La commande la plus importante)
# -----------------------------------------------------------------------------
res.pca <- PCA(cimd, 
               scale.unit = TRUE,  # TRES IMPORTANT : Centrer-Réduire
               graph = FALSE)      # On n'affiche pas les graphes moches par défaut


# -----------------------------------------------------------------------------
# 3. Visualisation 1 : L'Éboulis des Valeurs Propres (Scree Plot)
# -----------------------------------------------------------------------------
# Sert à voir combien d'axes (dimensions) résument l'information.
plot_eig <- fviz_eig(res.pca, addlabels = TRUE, ylim = c(0, 50)) +
  labs(title = "Combien d'inertie est expliquée par chaque axe ?")

print(plot_eig)


# -----------------------------------------------------------------------------
# 4. Visualisation 2 : Le Cercle des Corrélations (Variables)
# -----------------------------------------------------------------------------
# Sert à voir les liens entre Entrées et Sorties (Angles).
plot_var <- fviz_pca_var(res.pca,
                         col.var = "cos2", # Couleur selon la qualité de représentation
                         gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"),
                         repel = TRUE,     # Évite que les textes se chevauchent
                         title = "Cercle des Corrélations (Variables)"
)

print(plot_var)


# -----------------------------------------------------------------------------
# 5. Visualisation 3 : Le Plan des Individus (Observations)
# -----------------------------------------------------------------------------
# On projette chaque simulation sur le plan.
# On colorie par "offplan_orientation" pour voir l'effet de la trajectoire/angle.

plot_ind <- fviz_pca_ind(res.pca,
                         geom.ind = "point", # On met des points, pas du texte (trop chargé)
                         col.ind = cimd$offplan_orientation, # Colorier par l'Orientation
                         gradient.cols = c("blue", "white", "red"),
                         alpha.ind = 0.7,    # Transparence
                         title = "Plan des Individus (Colorié par Orientation)"
) +
  labs(color = "Orientation") # Légende propre

print(plot_ind)

Factoshiny(cimd)
