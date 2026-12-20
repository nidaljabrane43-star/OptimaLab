
import sys
from pathlib import Path
import numpy as np
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent.parent

sys.path.insert(
    0,
    str(BASE_DIR / "python")
)

from exact import methode_exacte
from heuristic import methode_gloutonne
from metaheuristic import recuit_simule
from utils import verifier_solution


algorithmes = [
    methode_exacte,
    methode_gloutonne,
    recuit_simule
]

# Test sur notre exemple initial
couts = np.array([
    [8, 5, 6],
    [4, 7, 5],
    [7, 6, 3]
])

assert methode_exacte(couts)["cout_total"] == 12

for algo in algorithmes:

    resultat = algo(couts)

    assert verifier_solution(couts, resultat)
    assert resultat["cout_total"] >= 12

    print(
        resultat["algorithme"],
        ": TEST REUSSI"
    )

# Test sur les trois datasets
for nom in ["petit", "moyen", "grand"]:

    df = pd.read_csv(
        BASE_DIR / "data" / f"{nom}.csv",
        index_col=0
    )

    couts = df.to_numpy()

    optimal = methode_exacte(couts)["cout_total"]

    for algo in algorithmes:

        resultat = algo(couts)

        assert verifier_solution(couts, resultat)

        assert resultat["cout_total"] >= optimal

        print(
            nom,
            resultat["algorithme"],
            ": TEST REUSSI"
        )

print("TOUS LES TESTS SONT REUSSIS")
