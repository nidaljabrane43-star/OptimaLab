
import numpy as np
import pandas as pd
from pathlib import Path


def methode_gloutonne(couts):

    couts = np.asarray(couts, dtype=float)

    if (
        couts.ndim != 2
        or couts.shape[0] != couts.shape[1]
        or couts.shape[0] == 0
    ):
        raise ValueError("Matrice carree non vide requise")

    if not np.isfinite(couts).all():
        raise ValueError("Couts invalides")

    n = couts.shape[0]

    # Toutes les taches sont disponibles au debut
    disponibles = np.ones(n, dtype=bool)

    affectation = []
    cout_total = 0.0

    # Parcourir les employes
    for i in range(n):

        # Ignorer les taches deja attribuees
        ligne = np.where(
            disponibles,
            couts[i],
            np.inf
        )

        # Choisir la tache la moins couteuse
        j = int(np.argmin(ligne))

        affectation.append(j)
        cout_total += couts[i, j]

        # Rendre la tache indisponible
        disponibles[j] = False

    return {
        "algorithme": "Glouton",
        "affectation": affectation,
        "cout_total": float(cout_total)
    }


if __name__ == "__main__":

    base = Path(__file__).resolve().parent.parent

    df = pd.read_csv(
        base / "data" / "petit.csv",
        index_col=0
    )

    couts = df.to_numpy()

    resultat = methode_gloutonne(couts)

    print("METHODE GLOUTONNE")
    print("-------------------------")

    for i, j in enumerate(resultat["affectation"]):
        print(
            f"{df.index[i]} -> {df.columns[j]}"
            f" | Cout : {couts[i, j]}"
        )

    print("Cout total :", resultat["cout_total"])
