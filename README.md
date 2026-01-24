# Projet M1 SSD : Analyseurs Sanguins & Globules Rouges

**Exploration du lien entre les propriétés des globules rouges et le signal mesuré dans les analyseurs sanguins.**

## 🎯 Description du projet / Objectif

Ce projet s'inscrit dans le cadre du Master 1 SSD (2025-2026). Il analyse la relation complexe entre les **propriétés physiques** des globules rouges (volume, viscosité, forme) et les **signaux électriques** mesurés par les automates d'hématologie modernes (principe de Coulter).

L'objectif est de remettre en question et d'améliorer l'hypothèse classique ("Amplitude = Volume") en utilisant des méthodes statistiques avancées sur des données de simulation.

Les trois objectifs principaux sont :
*   **Analyse Exploratoire :** Comprendre les liens entre la variabilité des globules (entrées) et le signal (sorties) via réduction de dimension et clustering.
*   **Modélisation Directe :** Prédire les caractéristiques du signal à partir des propriétés de la cellule (Régression Linéaire, Analyse de sensibilité).
*   **Problème Inverse (Inférence) :** Retrouver les propriétés biologiques d'une cellule à partir de son signal électrique (le but ultime des analyseurs sanguins).

---

## 👥 Membres de l'équipe et rôles

| Nom | Rôle Principal |
| :--- | :--- |
| **Yonkeu-Waya Kevin-Roseverlt** | Gestion des données, Analyse exploratoire & Pipeline GitHub |
| **Djosso Espérance** | Modélisation statistique, Problème inverse & Rédaction |

*(Note : Les tâches de modélisation et d'analyse seront effectuées en collaboration étroite sur l'ensemble du projet)*

---

## 💾 Sources de données

Les données utilisées ne sont pas cliniques mais issues de **simulations numériques complexes** (Interaction Fluide-Structure).

*   **Source :** Travaux de thèse de P. Taraconat (2020), Université de Montpellier / IMAG / Horiba.
*   **Nature des données :** Tableaux de valeurs simulant le passage de cellules dans un micro-orifice.
*   **Contenu :**
    *   *Entrées :* Volume réduit, ratio de viscosité, viscosité de membrane, trajectoire, orientation.
    *   *Sorties :* Maximum du pulse, largeur, rapport d'aspect du signal électrique.

---

## 🛠 Choix des langages et packages

## 🛠 Choix des langages et packages

**Langage principal :** R

*   **tidyverse :** Suite d'outils incontournable (dplyr, readr) pour la manipulation et le nettoyage des données.
*   **ggplot2 :** Création de graphiques avancés et professionnels.
*   **FactoMineR & factoextra :** Référence (notamment en France) pour l'Analyse en Composantes Principales (ACP) et le Clustering.
*   **caret / randomForest :** Pour la modélisation statistique (Régression) et le Machine Learning (Problème inverse).
*   **RMarkdown / Quarto :** Pour la génération de rapports automatisés et la reproductibilité.
*   **git / github :** Versioning et gestion collaborative du projet.
## ⚙️ Pipeline général

1.  **Ingestion des données :** Chargement du dataset `dataset.csv` et vérification de l'intégrité.
2.  **Nettoyage (Preprocessing) :** Gestion des valeurs aberrantes, normalisation des variables.
3.  **Analyse Exploratoire (EDA) :**
    *   Matrices de corrélation.
    *   Visualisation de l'effet "Trajectoire" sur le signal.
    *   Analyse en Composantes Principales (ACP).
4.  **Modélisation Statistique :** Mise en place de modèles de régression pour quantifier la sensibilité des paramètres.
5.  **Prédiction (Inverse) :** Entraînement de modèles pour prédire le volume réel des globules.
6.  **Rendu :** Rédaction du rapport final et synthèse des résultats.

---

## 📅 Diagramme de Gantt (Planification)

```mermaid
gantt
    title Planification du projet M1 SSD - Globules Rouges
    dateFormat  YYYY-MM-DD
    axisFormat  %W

    section Démarrage
    Création du GitHub et Chargement données   :done,    des1, 2026-01-24, 2d
    Compréhension du sujet (Biblio)            :active,  des2, 2026-01-24, 3d

    section Analyse Exploratoire
    Nettoyage et stats descriptives            :         a1, after des1, 3d
    Visualisations (Corrélations, Scatter)     :         a2, after a1, 3d
    ACP et Clustering                          :         a3, after a2, 3d

    section Modélisation
    Régression Linéaire Multiple               :         m1, after a3, 4d
    Analyse de sensibilité                     :         m2, after m1, 3d
    Problème Inverse (Machine Learning)        :         m3, after m2, 4d

    section Finalisation
    Rédaction du Rapport                       :         doc1, after m3, 5d# M1-SSD-Modelisation-Sanguine
Exploration du lien entre les propriétés des globules rouges et le signal mesuré dans les analyseurs sanguins - Projet M1 SSD
