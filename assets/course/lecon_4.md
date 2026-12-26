# Leçon 4 : MTM, appels de marge et volatilité du P&L

Un négociant revalorise chaque jour son stock, ses contrats ouverts et ses futures au prix du marché : le P&L bouge même quand la couverture est parfaite, et la trésorerie bouge encore plus.

### Corrigé de la leçon 3

**Exercice 1 (roll d’un stock).**

1. Backwardation : le mai (2 550) est plus cher que le juillet (2 520). Le roll coûte 30 × 40 = **1 200 USD**.
2. Prix de vente : 2 450 + 80 = **2 530 USD/t**. Physique : (2 530 − 2 480) × 40 = **+2 000 USD** ; le coût du roll n’y entre pas, il est déjà dans les futures. Jambe mai : (2 600 − 2 550) × 40 = **+2 000 USD**. Jambe juillet : (2 520 − 2 450) × 40 = **+2 800 USD**. Total : **+6 800 USD**.
3. Base achetée sur mai : 2 480 − 2 600 = −120 ; réexprimée sur juillet : −120 + 30 = **−90**. Base vendue +80, soit un gain de 170 USD/t : 170 × 40 = **6 800 USD**.

Recette d’une jambe de futures : prix de vente − prix d’achat, multiplié par le tonnage, quel que soit l’ordre des opérations.

**Exercice 2 (roll d’une vente à prix fixe).** LDC vend ses 5 lots mars et achète 5 lots mai. En contango, il rachète 25 USD/t plus cher : le roll **coûte 25 × 50 = 1 250 USD**. On compte en tonnes, ou en lots × 10, jamais les deux.

**Exercice 3 (modèle de données).** Une ligne = une transaction, pas une position. Colonnes minimales : identifiant, date, produit, échéance, sens (achat ou vente), lots, prix, type (couverture initiale, roll, fermeture), identifiant de roll commun aux deux jambes, élément couvert (lot de stock ou contrat de vente). La position par échéance est une somme de lots signés groupée par produit et échéance. L’effet roll est, pour chaque roll, la somme de (prix de vente − prix d’achat) × tonnage sur ses deux jambes. Version Excel : le classeur futures\_trades.xlsx.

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

### Exercices de la leçon 4

1. **MTM d’un stock couvert.** LDC détient 60 t achetées à 2 700 USD/t (mai −100), couvertes par la vente de 6 lots mai à 2 800. En fin de mois, le mai cote 2 650 et la base de marché de cette qualité est à −130.
   1. Quelle est la valeur de marché du stock, et son MTM ?
   2. Quel est le MTM des futures, et le P&L total ?
   3. Retrouve le P&L total en une seule multiplication.
2. **Appels de marge.** LDC est short 20 lots mars, vendus à 2 650. Les cours de compensation des quatre jours suivants sont 2 700, 2 760, 2 720 et 2 800.
   1. Quelle marge de variation LDC paie-t-il ou reçoit-il chaque jour ?
   2. Quel est le cumul au bout de quatre jours ? Vérifie-le avec un seul calcul.
3. **Contrat en différentiel.** LDC a vendu 100 t « juillet +120 », non fixées. Aujourd’hui, une vente identique se ferait à juillet +90.
   1. Quel est le MTM de ce contrat pour LDC ? Est-ce un gain ou une perte ?
   2. Pourquoi le niveau du juillet n’entre-t-il pas dans ce calcul ?
