# Exercices de la leçon 3 : rolls de futures

## Roll d'un stock

LDC détient 40 t achetées à 2 480 USD/t, couvertes par 4 lots mai vendus à 2 600. Fin mars, il roule sur juillet : le mai cote 2 550 et le juillet 2 520. En juin, il vend le stock « juillet +80 » et le client fixe quand le juillet cote 2 450.

1. La courbe est-elle en contango ou en backwardation ? Le roll coûte-t-il ou rapporte-t-il, et combien ?
2. Calcule le prix de vente, le résultat physique, le résultat de chaque jambe de futures et le total, sans les coûts.
3. Retrouve le total avec la base achetée réexprimée sur juillet.

### Correction

1. Backwardation : le mai (2 550) est plus cher que le juillet (2 520). Le roll coûte 30 × 40 = **1 200 USD**.
2. Prix de vente : 2 450 + 80 = **2 530 USD/t**. Physique : (2 530 − 2 480) × 40 = **+2 000 USD** ; le coût du roll n’y entre pas, il est déjà dans les futures. Jambe mai : (2 600 − 2 550) × 40 = **+2 000 USD**. Jambe juillet : (2 520 − 2 450) × 40 = **+2 800 USD**. Total : **+6 800 USD**.
3. Base achetée sur mai : 2 480 − 2 600 = −120 ; réexprimée sur juillet : −120 + 30 = **−90**. Base vendue +80, soit un gain de 170 USD/t : 170 × 40 = **6 800 USD**.

Recette d’une jambe de futures : prix de vente − prix d’achat, multiplié par le tonnage, quel que soit l’ordre des opérations.

## Roll d'une vente à prix fixe

LDC a vendu 50 t à prix fixe et s'est couvert en achetant 5 lots mars. Il doit rouler sur mai, et la courbe est en contango de 25 USD/t. Quelles opérations fait-il ? Le roll lui coûte-t-il ou lui rapporte-t-il, et combien ?

### Correction

LDC vend ses 5 lots mars et achète 5 lots mai. En contango, il rachète 25 USD/t plus cher : le roll **coûte 25 × 50 = 1 250 USD**. On compte en tonnes, ou en lots × 10, jamais les deux.

## Modèle de données

Propose les colonnes minimales d'une table de positions futures qui permette de calculer l'effet roll dans le pont d'écarts de marge et de ventiler la position par échéance.

### Correction

Une ligne = une transaction, pas une position. Colonnes minimales : identifiant, date, produit, échéance, sens (achat ou vente), lots, prix, type (couverture initiale, roll, fermeture), identifiant de roll commun aux deux jambes, élément couvert (lot de stock ou contrat de vente). La position par échéance est une somme de lots signés groupée par produit et échéance. L’effet roll est, pour chaque roll, la somme de (prix de vente − prix d’achat) × tonnage sur ses deux jambes. Version Excel : le classeur futures\_trades.xlsx.
