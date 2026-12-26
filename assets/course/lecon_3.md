# Leçon 3 : rolls de futures

Rouler une couverture, c'est la déplacer d'une échéance à la suivante : le résultat dépend de l'écart entre les deux échéances, qui s'ajoute à la base achetée.

### Corrigé de la leçon 2

**Exercice 1 (calcul de base).** Bases : +110 le 5/01, +130 le 12/01, donc un renforcement de 20. Physique : (2 730 − 2 790) × 60 = **−3 600 USD**. Futures (short) : (2 680 − 2 600) × 60 = **+4 800 USD**. Total : **+1 200 USD**. Vérification : un stock couvert est long sur la base, donc son résultat vaut la variation de la base × le tonnage, soit +20 × 60 = +1 200 USD. Une fois multiplié par le tonnage, le résultat est en USD, plus en USD/t.

**Exercice 2 (vente en différentiel).**

1. Prix de vente : 2 380 + 120 = **2 500 USD/t**.
2. Physique : (2 500 − 2 450) × 80 = **+4 000 USD**. Futures : (2 600 − 2 380) × 80 = **+17 600 USD**. Total : **+21 600 USD**.
3. Base achetée : 2 450 − 2 600 = **−150** (« juillet −150 »). Revendue à +120, elle rapporte 270 USD/t, soit 270 × 80 = 21 600 USD : exactement le total. Le niveau de fixation (2 380) n'a rien changé.

**Exercice 3 (rapport de position).** Position flat : +300 − 120 − 150 (futures) = **+30 t, soit 3 lots, LDC est long** : il perd si le prix baisse. Les 150 t non fixées n'entrent pas dans le calcul. Base : 300 t achetées − 270 t vendues = **+30 t, long base** ; les futures n'y entrent pas. Les deux chiffres valent 30 t par coïncidence.

### Pourquoi rouler

Une couverture est prise sur une échéance précise, mais le physique ne suit pas le calendrier de la bourse. Il faut rouler quand :

- la vente du stock est repoussée au-delà de l'échéance couverte ;
- l'échéance approche de sa période de livraison, qu'on veut éviter ;
- un client en différentiel n'a pas fixé à temps (leçon 2) et son contrat glisse sur l'échéance suivante.

**Rouler une couverture short**, c'est racheter l'échéance proche et revendre l'échéance suivante, pour la même quantité. Les deux jambes s'exécutent en un seul ordre de *spread* (par exemple « mars/mai ») : on traite directement l'écart entre les deux prix, pas chaque prix séparément.

### Contango et backwardation

Le **spread** est l'écart entre deux échéances. La forme de la courbe dit dans quel sens il joue :

- **Contango** : l'échéance lointaine est plus chère que la proche. C'est la forme « normale » : garder du café coûte du stockage, de l'assurance et du financement, et la courbe paie ce portage (le *carry*).
- **Backwardation** (ou *inversion*) : l'échéance proche est plus chère. Le marché paie pour avoir du café tout de suite, signe d'une offre tendue à court terme.

Le 11/12/2026, le janvier 27 cotait environ 2 640 et le mars 27 environ 2 650 : un **léger contango d'environ 10 USD/t**. Le robusta a souvent été en backwardation ces dernières années, pendant les périodes d'offre tendue.

| Courbe | Pour une couverture short (stock) | Pour une couverture long (vente à prix fixe) |
| --- | --- | --- |
| Contango | Le roll rapporte : on revend plus cher qu'on ne rachète | Le roll coûte |
| Backwardation | Le roll coûte : on revend moins cher qu'on ne rachète | Le roll rapporte |

En contango, le gain de roll d'un stock couvert n'est pas un cadeau : il rémunère le coût de détention du café, et les acheteurs le savent. Une base exprimée sur une échéance lointaine est donc mécaniquement plus faible que sur l'échéance proche.

[[visuel:courbe]]

### Exemple : la vente est repoussée

Reprenons nos 100 t achetées le 11/12 à 2 500 USD/t, couvertes par 10 lots mars vendus à 2 650 (base −150 vs mars), avec 120 USD/t de coûts. Le torréfacteur de Hambourg repousse son achat à avril : le stock doit rester couvert après mars.

**Mi-février, le roll.** Le mars cote 2 420 et le mai 2 380 : la courbe est en **backwardation de 40**. Le trader rachète 10 lots mars à 2 420 et vend 10 lots mai à 2 380.

**En avril, la vente.** Le torréfacteur paie « mai +50 » et fixe quand le mai cote 2 300 : prix de vente 2 350. LDC rachète ses 10 lots mai à 2 300.

| Poste | Calcul | USD |
| --- | --- | --- |
| Marge physique | (2 350 − 2 500 − 120) × 100 | −27 000 |
| Futures mars (réalisé au roll) | (2 650 − 2 420) × 100 | +23 000 |
| Futures mai | (2 380 − 2 300) × 100 | +8 000 |
| **Total** |  | **+4 000** |

La marge attendue était de 8 000 USD : le roll en backwardation a coûté **40 × 100 = 4 000 USD**. On peut le voir autrement : au roll, la base achetée se réexprime sur la nouvelle échéance. Acheté à mars −150, le stock vaut désormais mai −110 (−150 + 40). Marge : (50 − (−110) − 120) × 100 = 4 000 USD.

Avec un **contango de 40** au même moment (mai à 2 460), le roll aurait au contraire **rapporté** 4 000 USD, à condition que le client accepte toujours mai +50.

### L'impact sur le P&L et le reporting

- **Le roll réalise un résultat.** La jambe rachetée (ici +23 000 USD sur le mars) passe du latent au réalisé, alors que le stock qu'elle couvrait n'est pas encore vendu. Un P&L qui ne regarde que le réalisé paraît très bon en février et très mauvais en avril : il faut toujours lire le physique et les futures ensemble.
- **Le spread est un risque à part.** Entre le moment où on se couvre et celui où on roule, le spread peut bouger. C'est un risque de base sur la dimension « temps », appelé **risque de spread** ou **risque calendaire**.
- **Le rapport de position se lit par échéance.** Un stock couvert sur mai mais vendu sur juillet est neutre en prix flat, mais exposé au spread mai/juillet. Un rapport doit donc ventiler la position par mois de contrat.

### Lien avec fpa-toolkit

Le pont d'écarts de marge gagne à isoler un **effet roll** (ou effet spread) : le spread payé ou reçu à chaque roll, multiplié par le tonnage roulé. Dans l'exemple, la barre « effet roll » vaut −4 000 USD et explique à elle seule l'écart entre la marge budgétée (8 000) et la marge réalisée (4 000). Côté données, cela demande de garder pour chaque position future son échéance, la date et le prix de chaque roll, et de rattacher chaque position à un lot physique ou à un contrat de vente.

### À retenir

- Rouler une couverture short, c'est racheter l'échéance proche et revendre la suivante, en un ordre de spread.
- Contango : l'échéance lointaine est plus chère. Backwardation : l'échéance proche est plus chère.
- Pour un stock couvert, le roll rapporte en contango et coûte en backwardation. C'est l'inverse pour une couverture long.
- Le spread du roll s'ajoute à la base achetée : la marge reste « base vendue − base achetée − coûts », à condition d'exprimer les deux bases sur la même échéance.
- Le roll réalise un résultat sur la jambe rachetée : le P&L se lit toujours physique et futures ensemble.

### Exercices de la leçon 3

1. **Roll d'un stock.** LDC détient 40 t achetées à 2 480 USD/t, couvertes par 4 lots mai vendus à 2 600. Fin mars, il roule sur juillet : le mai cote 2 550 et le juillet 2 520. En juin, il vend le stock « juillet +80 » et le client fixe quand le juillet cote 2 450.
   1. La courbe est-elle en contango ou en backwardation ? Le roll coûte-t-il ou rapporte-t-il, et combien ?
   2. Calcule le prix de vente, le résultat physique, le résultat de chaque jambe de futures et le total, sans les coûts.
   3. Retrouve le total avec la base achetée réexprimée sur juillet.
2. **Roll d'une vente à prix fixe.** LDC a vendu 50 t à prix fixe et s'est couvert en achetant 5 lots mars. Il doit rouler sur mai, et la courbe est en contango de 25 USD/t. Quelles opérations fait-il ? Le roll lui coûte-t-il ou lui rapporte-t-il, et combien ?
3. **Modèle de données.** Propose les colonnes minimales d'une table de positions futures qui permette de calculer l'effet roll dans le pont d'écarts de marge et de ventiler la position par échéance.
