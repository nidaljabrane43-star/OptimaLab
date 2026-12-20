
import numpy as np
import pandas as pd
from pathlib import Path

# Dossier principal du projet
BASE_DIR = Path(__file__).resolve().parent.parent

# Dossier de stockage des datasets
DATA_DIR = BASE_DIR / "data"

DATA_DIR.mkdir(exist_ok=True)


def generer_dataset(n, nom, seed):

    # Generateur aleatoire reproductible
    rng = np.random.default_rng(seed)

    # Matrice des couts entre 1 et 100
    couts = rng.integers(1, 101, size=(n, n))

    # Noms des employes
    employes = [f"E{i+1}" for i in range(n)]

    # Noms des taches
    taches = [f"T{j+1}" for j in range(n)]

    # Construction du tableau
    df = pd.DataFrame(
        couts,
        index=employes,
        columns=taches
    )

    df.index.name = "Employe"

    # Exportation au format CSV
    df.to_csv(DATA_DIR / f"{nom}.csv")

    print(f"{nom}.csv : {n} x {n} - OK")


if __name__ == "__main__":

    generer_dataset(10, "petit", 42)
    generer_dataset(100, "moyen", 43)
    generer_dataset(500, "grand", 44)

    print("Generation terminee.")
