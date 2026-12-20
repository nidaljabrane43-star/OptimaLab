
import numpy as np


def verifier_solution(couts, resultat):

    couts = np.asarray(couts)
    n = couts.shape[0]

    affectation = resultat["affectation"]

    # Verifier le nombre d'affectations
    if len(affectation) != n:
        return False

    # Verifier que chaque tache est attribuee une fois
    if sorted(affectation) != list(range(n)):
        return False

    # Recalculer le cout total
    cout_calcule = sum(
        couts[i, j]
        for i, j in enumerate(affectation)
    )

    return bool(
        np.isclose(
            cout_calcule,
            resultat["cout_total"]
        )
    )


def calculer_ecart(cout, cout_optimal):

    if cout_optimal == 0:
        return None

    return (
        (cout - cout_optimal)
        / cout_optimal
    ) * 100
