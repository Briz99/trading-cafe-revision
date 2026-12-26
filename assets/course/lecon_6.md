# Leçon 6 : lire un P&L de négociant de bout en bout

Un P&L de négociant café se lit de haut en bas comme une suite de questions : quelle base a-t-on capturée, combien ont coûté les rolls, qu’est-ce que le MTM a anticipé, puis combien ont pris le change, le financement et les frais. Le résultat final tient souvent en quelques dollars par tonne.

### Un mois de P&L, ligne par ligne

Voici le mois de janvier d’un desk robusta ougandais fictif : 1 000 t vendues à des torréfacteurs européens, 800 t de stock encore ouvertes en fin de mois.

| Ligne | USD | Leçon | Ce qu’elle mesure |
| --- | --- | --- | --- |
| Base capturée sur les ventes du mois | +200 000 | 2 | 1 000 t × (base vendue +60 − base achetée −140) |
| Résultat des rolls | −12 000 | 3 | 400 t roulées en backwardation de 30 |
| MTM base du stock ouvert | −16 000 | 4 | 800 t, base de marché affaiblie de 20 |
| MTM prix flat résiduel | +3 000 | 1 et 4 | 20 t longues non couvertes, future +150 |
| **Marge brute de négoce** | **+175 000** |  |  |
| Logistique et transformation | −90 000 | 2 | 1 000 t × 90 USD/t |
| Change (EUR et UGX) | −6 500 | 5 | Inefficacité de couverture EUR, réévaluation de dettes en UGX |
| Financement | −25 000 | 3 et 4 | Intérêts sur le stock financé et sur les marges déposées |
| Frais généraux | −30 000 |  | Équipe, bureaux, systèmes |
| **Contribution** | **+23 500** |  | Soit 23,5 USD/t vendue |

[[visuel:cascade-pl]]

Quatre lectures à faire systématiquement :

1. **La base capturée est le moteur** : 200 USD/t bruts, dont il ne reste que 23,5 après tous les coûts. Une base affaiblie de 25 USD/t suffit à effacer le mois.
2. **Le MTM est une anticipation, pas un résultat acquis** : les −16 000 de base sur le stock ouvert peuvent se retourner le mois prochain. On sépare toujours le réalisé du latent.
3. **Le prix flat doit être proche de zéro** : un gros chiffre sur cette ligne veut dire que la position n’était pas couverte, et c’est une question à poser aux traders.
4. **Rolls et financement vont ensemble** : en contango, le roll rapporte mais le stockage coûte ; en backwardation, le roll coûte mais le marché paie pour du café immédiat. Le coût de portage se lit sur les deux lignes à la fois.

### Le pont entre budget et réel

Le budget prévoyait 1 100 t vendues avec une base capturée de 190 USD/t, des rolls à −5 000, aucun MTM, 22 000 de financement : soit **53 000 USD** de contribution. Le réel est de **23 500 USD**, un écart de **−29 500 USD**.

| Effet | Calcul | USD |
| --- | --- | --- |
| Volume | (1 000 − 1 100) t × marge budgétée de 100 USD/t (190 − 90 de logistique) | −10 000 |
| Base capturée | (200 − 190) × 1 000 t | +10 000 |
| Rolls | −12 000 − (−5 000) | −7 000 |
| MTM base | −16 000 − 0 | −16 000 |
| MTM prix flat | +3 000 − 0 | +3 000 |
| Change | −6 500 − 0 | −6 500 |
| Financement | −25 000 − (−22 000) | −3 000 |
| **Écart total** |  | **−29 500** |

[[visuel:cascade-pont]]

Ce que le pont raconte : le commercial a été bon (base +10 USD/t), le volume a manqué, et l’essentiel de l’écart vient du marché sur le stock ouvert (base affaiblie, backwardation). C’est exactement la décomposition que fpa-toolkit doit produire : un effet volume, un effet base par origine et qualité, un effet roll, un effet MTM séparant base et prix flat, un effet change et un effet financement.

### Les questions à poser chaque mois

1. La base capturée est-elle en ligne avec les différentiels de marché du mois, par origine et par qualité ?
2. Quelle part du résultat est latente (MTM), et sur quelles positions ?
3. La position flat nette est-elle restée dans les limites ? Pourquoi la ligne prix flat n’est-elle pas à zéro ?
4. Combien ont coûté les rolls, et pourquoi le stock est-il resté plus longtemps que prévu ?
5. Quel a été le pic d’appels de marge, et comment a-t-il été financé ?
6. Le résultat IFRS diffère-t-il du résultat de gestion, et l’écart s’explique-t-il entièrement par la comptabilité de couverture et le timing ?

### À retenir

- La marge brute d’un négociant, c’est la base capturée, moins les rolls, plus ou moins le MTM.
- La contribution finale tient en quelques dizaines de dollars par tonne : chaque effet compte.
- On sépare toujours réalisé et latent, base et prix flat, résultat et trésorerie.
- Un bon pont d’écarts répond à la question des traders : qu’est-ce qui vient du commercial, du marché, du change et du financement ?

### Récapitulatif du cours

Le cours est terminé : les six leçons forment une seule chaîne, du contrat ICE jusqu’à la contribution du mois.

| Leçon | Idée centrale | Où elle apparaît dans le P&L |
| --- | --- | --- |
| 1 | Une couverture est une position papier de sens contraire au physique | La ligne prix flat doit rester proche de zéro |
| 2 | Un négociant couvert gagne la base vendue moins la base achetée | Base capturée, le moteur de la marge |
| 3 | Le roll déplace la couverture et ajoute le spread à la base | Résultat des rolls, lié au financement |
| 4 | Le MTM anticipe le résultat ; les futures se règlent en cash chaque jour | MTM base et MTM prix flat ; trésorerie |
| 5 | La comptabilité de couverture aligne le timing, elle ne crée pas de résultat | Écart entre résultat IFRS et résultat de gestion |
| 6 | Le pont sépare le commercial, le marché, le change et le financement | Toutes les lignes |

### Et ensuite

- Un glossaire français-anglais viendra plus tard, pour le vocabulaire des traders à Kampala.
- Une fois sur place : vérifier avec la comptabilité de LDC le traitement réel des stocks, des contrats physiques et des couvertures de change, puis ajuster le cours si besoin.
