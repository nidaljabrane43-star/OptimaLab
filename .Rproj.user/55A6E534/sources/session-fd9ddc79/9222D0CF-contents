
import numpy as np
import pandas as pd
from pathlib import Path


def recuit_simule(
    couts,
    iterations=20000,
    temperature=100.0,
    refroidissement=0.9995,
    seed=42
):

    couts = np.asarray(couts, dtype=float)

    if (
        couts.ndim != 2
        or couts.shape[0] != couts.shape[1]
        or couts.shape[0] < 2
    ):
        raise ValueError("Matrice carree de taille >= 2 requise")

    if not np.isfinite(couts).all():
        raise ValueError("Couts invalides")

    if iterations < 1 or temperature <= 0:
        raise ValueError("Parametres invalides")

    if not 0 < refroidissement < 1:
        raise ValueError("Refroidissement invalide")

    n = couts.shape[0]
    rng = np.random.default_rng(seed)

    # Solution initiale aleatoire
    solution = rng.permutation(n)

    cout_actuel = float(
        couts[np.arange(n), solution].sum()
    )

    meilleure_solution = solution.copy()
    meilleur_cout = cout_actuel

    convergence = [meilleur_cout]

    T = temperature

    for k in range(iterations):

        # Choisir deux employes distincts
        i = int(rng.integers(n))
        j = int(rng.integers(n - 1))

        if j >= i:
            j += 1

        a = solution[i]
        b = solution[j]

        # Calculer la variation du cout
        delta = (
            couts[i, b] + couts[j, a]
            - couts[i, a] - couts[j, b]
        )

        # Accepter ou refuser le changement
        if (
            delta <= 0
            or rng.random() < np.exp(-delta / T)
        ):

            solution[i], solution[j] = b, a
            cout_actuel += delta

        # Memoriser la meilleure solution
        if cout_actuel < meilleur_cout:

            meilleur_cout = cout_actuel
            meilleure_solution = solution.copy()

        # Diminuer la temperature
        T = max(T * refroidissement, 1e-12)

        # Enregistrer la convergence
        convergence.append(float(meilleur_cout))

    # Recalculer le cout final
    meilleur_cout = float(
        couts[np.arange(n), meilleure_solution].sum()
    )

    return {
        "algorithme": "Recuit simule",
        "affectation": meilleure_solution.tolist(),
        "cout_total": meilleur_cout,
        "convergence": convergence
    }


if __name__ == "__main__":

    base = Path(__file__).resolve().parent.parent

    df = pd.read_csv(
        base / "data" / "petit.csv",
        index_col=0
    )

    resultat = recuit_simule(df.to_numpy())

    print("RECUIT SIMULE")
    print("-------------------------")

    for i, j in enumerate(resultat["affectation"]):
        print(
            f"{df.index[i]} -> {df.columns[j]}"
        )

    print("Cout total :", resultat["cout_total"])
    print("Nombre d'iterations : 20000")
