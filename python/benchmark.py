
import time
import tracemalloc
import pandas as pd
from pathlib import Path

from exact import methode_exacte
from heuristic import methode_gloutonne
from metaheuristic import recuit_simule

from utils import (
    verifier_solution,
    calculer_ecart
)


BASE_DIR = Path(__file__).resolve().parent.parent

DATA_DIR = BASE_DIR / "data"
RESULTS_DIR = BASE_DIR / "results"

RESULTS_DIR.mkdir(exist_ok=True)


def lancer_benchmark(
    datasets=None,
    algorithmes=None,
    repetitions=3,
    iterations=20000,
    temperature=100.0,
    refroidissement=0.9995
):

    if datasets is None:
        datasets = ["petit", "moyen", "grand"]

    if algorithmes is None:
        algorithmes = [
            "Exact",
            "Glouton",
            "Recuit simule"
        ]

    repetitions = int(repetitions)
    iterations = int(iterations)

    if repetitions < 3:
        raise ValueError("Minimum 3 repetitions")

    resultats = []
    historique = []

    for nom in datasets:

        df = pd.read_csv(
            DATA_DIR / f"{nom}.csv",
            index_col=0
        )

        couts = df.to_numpy()
        n = couts.shape[0]

        # Reference optimale pour le calcul du gap
        reference = methode_exacte(couts)
        cout_optimal = reference["cout_total"]

        for algo in algorithmes:

            for repetition in range(1, repetitions + 1):

                seed = 42 + repetition

                def executer():

                    if algo == "Exact":
                        return methode_exacte(couts)

                    if algo == "Glouton":
                        return methode_gloutonne(couts)

                    if algo == "Recuit simule":
                        return recuit_simule(
                            couts,
                            iterations=iterations,
                            temperature=temperature,
                            refroidissement=refroidissement,
                            seed=seed
                        )

                    raise ValueError("Algorithme inconnu")

                # Mesurer le temps sans tracemalloc
                debut = time.perf_counter()

                resultat = executer()

                temps_ms = (
                    time.perf_counter() - debut
                ) * 1000

                # Mesurer la memoire separement
                tracemalloc.start()

                try:
                    resultat_memoire = executer()
                    _, pic = tracemalloc.get_traced_memory()
                finally:
                    tracemalloc.stop()

                memoire_ko = pic / 1024

                del resultat_memoire

                cout = resultat["cout_total"]

                valide = verifier_solution(
                    couts,
                    resultat
                )

                if not valide:
                    raise ValueError("Solution invalide")

                ecart = calculer_ecart(
                    cout,
                    cout_optimal
                )

                resultats.append({
                    "dataset": nom,
                    "taille": n,
                    "algorithme": algo,
                    "repetition": repetition,
                    "seed": seed,
                    "temps_ms": temps_ms,
                    "memoire_ko": memoire_ko,
                    "cout_total": cout,
                    "cout_optimal": cout_optimal,
                    "ecart_pct": ecart,
                    "solution_valide": valide
                })

                # Enregistrer la convergence
                if algo == "Recuit simule":

                    for k, valeur in enumerate(
                        resultat["convergence"]
                    ):

                        historique.append({
                            "dataset": nom,
                            "repetition": repetition,
                            "iteration": k,
                            "cout": valeur
                        })

                print(
                    f"{nom} | {algo} | "
                    f"Test {repetition} | "
                    f"Cout : {cout:.2f} | "
                    f"Temps : {temps_ms:.3f} ms"
                )

    df_resultats = pd.DataFrame(resultats)

    df_convergence = pd.DataFrame(
        historique,
        columns=[
            "dataset",
            "repetition",
            "iteration",
            "cout"
        ]
    )

    # Exportation des resultats
    df_resultats.to_csv(
        RESULTS_DIR / "benchmark.csv",
        index=False
    )

    df_convergence.to_csv(
        RESULTS_DIR / "convergence.csv",
        index=False
    )

    # Calcul des moyennes et ecarts-types
    resume = df_resultats.groupby(
        ["dataset", "taille", "algorithme"],
        as_index=False
    ).agg(
        temps_moyen_ms=("temps_ms", "mean"),
        temps_ecart_type=("temps_ms", "std"),
        memoire_moyenne_ko=("memoire_ko", "mean"),
        cout_moyen=("cout_total", "mean"),
        cout_minimal=("cout_total", "min"),
        ecart_moyen_pct=("ecart_pct", "mean")
    )

    resume.to_csv(
        RESULTS_DIR / "resume.csv",
        index=False
    )

    print("BENCHMARK TERMINE")

    return df_resultats


if __name__ == "__main__":

    lancer_benchmark()
