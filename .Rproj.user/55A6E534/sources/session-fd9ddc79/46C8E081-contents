
import numpy as np
import pandas as pd
from scipy.optimize import linear_sum_assignment
from pathlib import Path


def methode_exacte(couts):

    # Conversion en matrice numerique
    couts = np.asarray(couts, dtype=float)

    # Verification des dimensions
    if (
        couts.ndim != 2
        or couts.shape[0] != couts.shape[1]
        or couts.shape[0] == 0
    ):
        raise ValueError("Matrice carree non vide requise")

    if not np.isfinite(couts).all():
        raise ValueError("Couts invalides")

    # Recherche de la solution optimale
    lignes, colonnes = linear_sum_assignment(couts)

    # Calcul du cout total
    cout_total = couts[lignes, colonnes].sum()

    # Retourner les resultats
    return {
        "algorithme": "Exact",
        "affectation": colonnes.tolist(),
        "cout_total": float(cout_total)
    }


if __name__ == "__main__":

    BASE_DIR = Path(__file__).resolve().parent.parent

    # Lecture du petit dataset
    df = pd.read_csv(
        BASE_DIR / "data" / "petit.csv",
        index_col=0
    )

    couts = df.to_numpy()

    resultat = methode_exacte(couts)

    print("METHODE EXACTE")
    print("-------------------------")

    for i, j in enumerate(resultat["affectation"]):

        print(
            f"{df.index[i]} -> {df.columns[j]}"
            f" | Cout : {couts[i, j]}"
        )

    print("-------------------------")
    print("Cout optimal :", resultat["cout_total"])
