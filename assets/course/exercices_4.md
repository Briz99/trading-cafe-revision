# Exercices de la leçon 4 : MTM, appels de marge et volatilité du P&L

## MTM d’un stock couvert

LDC détient 60 t achetées à 2 700 USD/t (mai −100), couvertes par la vente de 6 lots mai à 2 800. En fin de mois, le mai cote 2 650 et la base de marché de cette qualité est à −130.

1. Quelle est la valeur de marché du stock, et son MTM ?
2. Quel est le MTM des futures, et le P&L total ?
3. Retrouve le P&L total en une seule multiplication.

### Correction

1. Valeur de marché : future + base de marché = 2 650 − 130 = **2 520 USD/t**. MTM du stock : (2 520 − 2 700) × 60 = **−10 800 USD**.
2. MTM des futures (short) : (2 800 − 2 650) × 60 = **+9 000 USD**. P&L total : **−1 800 USD**.
3. Variation de base × tonnage : (−130 − (−100)) × 60 = −30 × 60 = **−1 800 USD**. La base s’est affaiblie de 30 : c’est tout le P&L.

## Appels de marge

LDC est short 20 lots mars, vendus à 2 650. Les cours de compensation des quatre jours suivants sont 2 700, 2 760, 2 720 et 2 800.

1. Quelle marge de variation LDC paie-t-il ou reçoit-il chaque jour ?
2. Quel est le cumul au bout de quatre jours ? Vérifie-le avec un seul calcul.

### Correction

Short 20 lots = 200 t : LDC paie quand le cours monte.

| Jour | Cours | Variation | Marge de variation |
| --- | --- | --- | --- |
| 1 | 2 700 | +50 | −10 000 USD (payés) |
| 2 | 2 760 | +60 | −12 000 USD (payés) |
| 3 | 2 720 | −40 | +8 000 USD (reçus) |
| 4 | 2 800 | +80 | −16 000 USD (payés) |

Cumul : **−30 000 USD**. Vérification en un calcul : (2 650 − 2 800) × 200 = −30 000 USD.

## Contrat en différentiel

LDC a vendu 100 t « juillet +120 », non fixées. Aujourd’hui, une vente identique se ferait à juillet +90.

1. Quel est le MTM de ce contrat pour LDC ? Est-ce un gain ou une perte ?
2. Pourquoi le niveau du juillet n’entre-t-il pas dans ce calcul ?

### Correction

1. LDC a vendu la base à +120, alors que le marché ne paierait plus que +90 : MTM = (120 − 90) × 100 = **+3 000 USD**, un gain.
2. Tant que le client n’a pas fixé, le contrat ne porte que la base : le prix final sera « juillet à la fixation + 120 », et le niveau du juillet sera neutralisé par les futures rachetés à ce moment-là.
