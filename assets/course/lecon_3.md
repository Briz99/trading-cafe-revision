# Leçon 3 : rolls de futures

Rouler une couverture, c'est la déplacer d'une échéance à la suivante : le résultat dépend de l'écart entre les deux échéances, qui s'ajoute à la base achetée.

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
