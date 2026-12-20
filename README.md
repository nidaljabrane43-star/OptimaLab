
# OptimaLab

## Présentation du projet

OptimaLab est une application web interactive dédiée
à l'étude comparative des algorithmes d'optimisation
appliqués au problème d'affectation des employés
aux tâches.

## Objectif

Minimiser le coût total d'affectation et comparer
les performances des différentes méthodes de résolution.

## Algorithmes

- Méthode exacte : Jonker-Volgenant avec SciPy.
- Heuristique : algorithme glouton.
- Métaheuristique : recuit simulé.

## Datasets

- Petit : 10 employés et 10 tâches.
- Moyen : 100 employés et 100 tâches.
- Grand : 500 employés et 500 tâches.

Les données sont synthétiques et reproductibles.

## Technologies utilisées

Python, NumPy, Pandas, SciPy, R, Reticulate,
Shiny, Plotly, Bslib, DT et CSS.

## Fonctionnalités

- Sélection des datasets et des algorithmes.
- Benchmark automatique.
- Comparaison des temps d'exécution.
- Analyse de la qualité des solutions.
- Mesure des allocations mémoire tracées.
- Courbes de convergence.
- Analyse multicritère de Pareto.
- Recommandation automatique.
- Simulation des affectations.
- Exportation CSV.

## Installation sous Windows

Installer Python, R et RStudio.

Ouvrir Projet_Optimisation.Rproj dans RStudio.

Dans la Console R :

    install.packages(c("shiny", "reticulate",
      "plotly", "bslib", "DT", "dplyr"))

Dans le Terminal :

    python -m venv .venv
    .\.venv\Scripts\python.exe -m pip install -r requirements.txt
    .\.venv\Scripts\python.exe python/generate_data.py
    .\.venv\Scripts\python.exe tests/test_algorithms.py
    .\.venv\Scripts\python.exe python/benchmark.py

Dans la Console R, lancer l'application :

    shiny::runApp()

## Limites

Les mesures de mémoire correspondent aux allocations
tracées par tracemalloc et non à la consommation totale
de RAM.

Les résultats dépendent du matériel, des datasets
et des paramètres des algorithmes.

La recommandation repose sur des règles multicritères
et non sur un modèle d'intelligence artificielle entraîné.
