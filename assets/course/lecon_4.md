# Leçon 4 : MTM, appels de marge et volatilité du P&L

Un négociant revalorise chaque jour son stock, ses contrats ouverts et ses futures au prix du marché : le P&L bouge même quand la couverture est parfaite, et la trésorerie bouge encore plus.

### Le principe du MTM

Le **mark-to-market** (MTM) revalorise une position ouverte au prix du marché du jour : on compare le prix auquel on a traité au prix auquel on pourrait traiter aujourd’hui.

**MTM = (prix de marché − prix du contrat) × tonnage** pour une position acheteuse, et l’inverse pour une position vendeuse.

Chez les grands négociants, le stock n’est pas valorisé au coût, comme dans une entreprise industrielle, mais à la juste valeur diminuée des coûts de vente. C’est une exception que la norme IAS 2 prévoit pour les négociants de matières premières. Les contrats d’achat et de vente physiques à terme sont aussi souvent traités comme des dérivés et valorisés au marché. Le traitement exact chez LDC est à vérifier avec l’équipe comptable.

### Ce qu’on revalorise

| Position | Prix de marché utilisé | MTM |
| --- | --- | --- |
| Stock | Future du jour + base de marché (qualité, lieu) | Valeur de marché − coût |
| Achat physique à prix fixe, non livré | Future + base de marché | (marché − prix du contrat) × t |
| Vente physique à prix fixe, non livrée | Future + base de marché | (prix du contrat − marché) × t |
| Contrat en différentiel non fixé | Base de marché seule | (écart entre base de marché et base du contrat) × t |
| Futures | Cours de compensation du jour (*settlement*) | (cours du jour − prix traité) × t, signé |

Le prix des futures est publié par la bourse chaque soir : il est objectif. **La base de marché, elle, n’est cotée nulle part.** Elle est estimée par les traders à partir des transactions récentes, des offres reçues et des courtiers. C’est un point de jugement, et donc un point de contrôle pour le FP&A.

### Les appels de marge

Sur les futures, la chambre de compensation de la bourse impose deux flux de trésorerie :

- la **marge initiale**, un dépôt de garantie versé à l’ouverture de la position et rendu à la fermeture (quelques milliers de dollars par lot, fixé par la bourse et modifié selon la volatilité) ;
- la **marge de variation**, versée ou reçue **chaque jour** : c’est le MTM du jour des futures, réglé en cash.

Le physique, lui, ne se règle qu’à la vente. **Couverture parfaite en P&L ne veut donc pas dire couverture parfaite en trésorerie.**

### Exemple : la semaine du 11 au 18 décembre

Nos 100 t ont été achetées le 11/12 à 2 500 USD/t (mars −150), couvertes par la vente de 10 lots mars à 2 650. Le robusta mars a touché un creux de 3 ans à 2 564 le 15/12, puis est remonté à 2 779 le 18/12.

**MTM au 18/12, base inchangée à −150.** Valeur de marché du stock : 2 779 − 150 = 2 629.

| Poste | Calcul | USD |
| --- | --- | --- |
| MTM stock | (2 629 − 2 500) × 100 | +12 900 |
| MTM futures | (2 650 − 2 779) × 100 | −12 900 |
| **P&L total** |  | **0** |

**La trésorerie raconte une autre histoire.** Le 15/12, LDC a reçu 8 600 USD de marge de variation ((2 650 − 2 564) × 100). Entre le 15 et le 18/12, il a payé 21 500 USD. Au total, **12 900 USD sont sortis en cash**, plus la marge initiale, alors que le gain sur le stock ne sera encaissé qu’à la vente.

[[visuel:resultat-tresorerie]]

**Si la base bouge, le P&L bouge.** Ton brief du 21/12 montre un bord champ en baisse pendant que les futures montaient : la base locale s’affaiblit. Si la base de marché passe de −150 à −200, le stock ne vaut plus que 2 579. MTM stock : +7 900 ; futures : −12 900 ; **P&L : −5 000 USD**, soit la variation de base (−50) × 100 t. C’est le risque de base de la leçon 2, désormais visible chaque mois dans le P&L, avant même la vente.

**À l’échelle d’un portefeuille.** Un livre de couvertures vendeuses de 300 lots (3 000 t, chiffre illustratif) subit une hausse de 500 USD/t : **1,5 M USD d’appels de marge** en quelques jours, financés par la trésorerie ou les lignes bancaires, alors que le stock gagne autant mais sans un dollar encaissé. Avec des fonds très vendeurs sur le robusta (−36 189 lots au 15/12), un rachat brutal est exactement ce scénario. C’est pour ça que les négociants suivent leurs besoins de marge aussi attentivement que leur P&L.

### Pourquoi le P&L est volatil

1. **La base bouge** et n’est couverte par rien : chaque revalorisation la fait apparaître.
2. **La base de marché est estimée** : un changement d’estimation crée du P&L sans aucune transaction.
3. **Tout n’est pas valorisé de la même façon** : si un élément couvert est au coût et sa couverture au marché, le P&L montre la jambe futures seule. C’est l’objet de la comptabilité de couverture (leçon 5).
4. **Le latent se retourne** : un gain de MTM ce mois-ci peut redevenir une perte le mois suivant, et le résultat définitif n’est connu qu’au dénouement.
5. **Le change** : un achat fixé en UGX et non payé est revalorisé au cours USD/UGX du jour (leçon 6).

[[visuel:realise-latent]]

### Lien avec fpa-toolkit

Un P&L de négoce se lit en deux parties : le **réalisé** (positions dénouées) et la **variation de MTM** (positions ouvertes). Le pont d’écarts de marge gagne à décomposer la variation de MTM d’une période en :

- **effet prix flat** : variation des futures × position flat nette, proche de zéro si tout est couvert ;
- **effet base** : variation de la base de marché × tonnage physique ouvert, par qualité et origine ;
- **effet nouvelles transactions** : écart entre le prix traité et le marché le jour même de la transaction.

Côté données, il faut une table de prix de compensation par échéance et une table de bases de marché par qualité, origine, lieu et date, historisées pour pouvoir refaire le MTM de n’importe quel jour. À côté, un suivi quotidien de la marge de variation et de la marge initiale relie le P&L à la trésorerie.

### À retenir

- Le MTM compare le prix traité au prix du marché du jour, sur toutes les positions ouvertes : stock, contrats physiques non livrés, futures.
- Le prix du future est publié chaque soir ; la base de marché est estimée par les traders, c’est un point de jugement.
- La marge de variation règle chaque jour en cash le MTM des futures, alors que le physique ne s’encaisse qu’à la vente.
- Une couverture parfaite neutralise le prix flat dans le P&L, pas dans la trésorerie.
- Le P&L d’un négociant couvert bouge surtout avec la base, les estimations et les décalages de traitement comptable.
