install.packages("FactoMineR")
install.packages("factoextra")
install.packages("Factoshiny")
library(Factoshiny)
library(FactoMineR)
library(factoextra)

head(data)

# Création du dataframe propre (sans texte)
df_clean <- read_csv("data/dataset.csv") %>%
  select(-Directory, -NO)

dim(data)
head(data)

str(df_clean)
summary(df_clean)
X <- data[, 3:8]
Y <- data[, 9:13]
head(X)
head(Y)
summary(X)
summary(Y)
# Vérification de sécurité : on s'assure que X est bien un format standard
vars_input <- as.data.frame(X)

par(mfrow=c(2,3))

for(i in 1:6){
  # 1. On vérifie si la colonne est bien numérique avant de tracer
  if(is.numeric( vars_input[[i]])) {
    hist( vars_input[[i]], 
          col="skyblue", 
          main=colnames( vars_input)[i], # Titre = Nom de la colonne
          xlab="Valeur", 
          breaks=30) # breaks=30 fait des barres plus fines, c'est plus joli
  } else {
    plot(1, 1, type="n", main=paste(colnames( vars_input)[i], "(Non Numérique)"))
    text(1, 1, "Erreur: Données Texte")
  }
}

# Vérification de sécurité : on s'assure que X est bien un format standard
vars_output <- as.data.frame(Y)

par(mfrow=c(2,3))

for(i in 1:5){
  # 1. On vérifie si la colonne est bien numérique avant de tracer
  if(is.numeric(vars_output[[i]])) {
    hist(vars_output[[i]], 
         col="skyblue", 
         main=colnames(vars_output)[i], # Titre = Nom de la colonne
         xlab="Valeur", 
         breaks=30) # breaks=30 fait des barres plus fines, c'est plus joli
  } else {
    plot(1, 1, type="n", main=paste(colnames(vars_output)[i], "(Non Numérique)"))
    text(1, 1, "Erreur: Données Texte")
  }
}

cor(vars_input, vars_output)


library(corrplot)

cor_XY <- cor(vars_input, vars_output)

corrplot(cor_XY,
         method = "color",
         tl.col = "black",
         tl.srt = 45,
         addCoef.col = "black",
         col = colorRampPalette(c("blue", "white", "red"))(200))


library(ggplot2)

ggplot(data, aes(x = radius, y = f)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  labs(title = "Relation entre le rayon et le signal f",
       x = "Rayon du globule rouge",
       y = "Signal f") +
  theme_minimal()

ggplot(data, aes(x = offplan_orientation, y = f)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  labs(title = "Relation entre l'orientation et le signal f",
       x = "Orientation du globule",
       y = "Signal f") +
  theme_minimal()

ggplot(df_clean, aes(x = offplan_orientation, y = f)) +
  geom_point(alpha = 0.4) +
  # Modèle Linéaire (Bleu)
  geom_smooth(method = "lm", formula = y ~ x, color = "blue", se = FALSE) +
  # Modèle Polynomial degré 2 (Rouge) -> La Parabole
  geom_smooth(method = "lm", formula = y ~ poly(x, 2), color = "red", se = FALSE) +
  labs(title = "Comparaison : Droite (Bleu) vs Courbe (Rouge)") +
  theme_minimal()
ggplot(data, aes(x = reduced_volume, y = f)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  labs(title = "Relation entre le volume réduit et le signal f",
       x = "Volume réduit",
       y = "Signal f") +
  theme_minimal()

ggplot(df_clean, aes(x = reduced_volume, y = f)) +
  geom_point(alpha = 0.4) +
  # Modèle Linéaire (Bleu)
  geom_smooth(method = "lm", formula = y ~ x, color = "blue", se = FALSE) +
  # Modèle Polynomial degré 2 (Rouge) -> La Parabole
  geom_smooth(method = "lm", formula = y ~ poly(x, 2), color = "red", se = FALSE) +
  labs(title = "Comparaison : Droite (Bleu) vs Courbe (Rouge)") +
  theme_minimal()

modele_radius <- lm(f ~ radius, data = data)
summary(modele_radius)

model_poly <- lm(f ~ poly(radius, 2), data = data)
summary(model_poly)

modele_orient <- lm(f ~ offplan_orientation, data = data)
summary(modele_orient)

model_poly <- lm(f ~ poly(offplan_orientation, 2), data = data)
summary(model_poly)

modele_vol <- lm(f ~ reduced_volume, data = data)
summary(modele_vol)

model_poly <- lm(f ~ poly(reduced_volume, 2), data = data)
summary(model_poly)

modele_global <- lm(f ~ radius + offplan_orientation + reduced_volume, data = data)
summary(modele_global)

modele_global <- lm(f ~ radius + offplan_orientation + reduced_volume + shear_modulus + viscosity_ratio + membrane_viscosity, data = data)
summary(modele_global)

modele_global <- lm(f ~ radius + offplan_orientation + reduced_volume + viscosity_ratio , data = data)
summary(modele_global)

modele_global <- lm(f ~ shear_modulus + membrane_viscosity, data = data)
summary(modele_global)

# I(...) permet de dire à R de calculer le carré mathématique
model_poly <- lm(f ~ radius + 
                   offplan_orientation + I(offplan_orientation^2) + 
                   reduced_volume + I(reduced_volume^2) +
                   offplan_orientation * reduced_volume, # Interaction Orientation/Volume
                 data = data)

summary(model_poly)

# On crée un tableau propre pour la modélisation
data_model <- cbind(vars_input, f=data$f)

# -----------------------------------------------------------------------------
# 2. DÉFINITION DES MODÈLES EXTRÊMES
# -----------------------------------------------------------------------------

# Modèle VIDE (Intercept seul) : La pire prédiction (juste la moyenne)
model_null <- lm(f ~ 1, data = data_model)

# Modèle COMPLET (Toutes les variables) : Le point de départ
model_full <- lm(f ~ ., data = data_model) # Le "." veut dire "toutes les autres colonnes"

print("--- Résumé du Modèle COMPLET (Toutes variables) ---")
summary(model_full)



# -----------------------------------------------------------------------------
# 3. SÉLECTION AUTOMATIQUE (Méthode Stepwise AIC)
# -----------------------------------------------------------------------------
# La fonction step() va chercher le meilleur équilibre entre Erreur et Complexité
# direction="both" : Il peut ajouter ou enlever des variables
print("--- Démarrage de la sélection Stepwise ---")

model_best <- step(model_full, direction = "both", trace = 0) 
# (trace=0 cache les calculs intermédiaires, mets trace=1 pour voir le travail de R)

print("--- RÉSULTAT FINAL : MEILLEUR MODÈLE SÉLECTIONNÉ ---")
summary(model_best)

# -----------------------------------------------------------------------------
# 4. COMPARAISON DES CRITÈRES
# -----------------------------------------------------------------------------
library(tidyverse)  # Pour bind_rows, select, mutate
library(broom)      # Pour glance (extraire les R2 et AIC)

# On compare le modèle avec tout (Full) et le modèle optimisé (Best)

# Fonction pour extraire les critères
get_criteria <- function(model, name) {
  glance(model) %>% 
    select(adj.r.squared, AIC, BIC, sigma) %>% # sigma est l'erreur résiduelle (RMSE)
    mutate(Modele = name) %>%
    relocate(Modele)
}

comparaison <- bind_rows(
  get_criteria(model_full, "Modèle Complet (6 vars)"),
  get_criteria(model_best, "Modèle Sélectionné (Stepwise)")
)
print(comparaison)






