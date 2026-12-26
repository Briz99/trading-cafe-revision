# Leçon 2 : base et différentiels

Couvert, un négociant ne gagne plus sur le niveau du marché mais sur la base : la base vendue moins la base achetée, moins les coûts.

### La base

**Base = prix physique − prix du future de référence.** Dans la leçon 1, le café acheté à Kampala 2 500 USD/t quand le mars cotait 2 650 avait une base de **−150** (« mars −150 »). Revendu à Hambourg « mars +50 », il avait une base de **+50**.

La base dépend du **lieu**, de la **qualité**, de l'**origine** et de la **période**. Entre Kampala et Hambourg, elle passe de −150 à +50 : ces 200 USD/t paient les coûts (120) et laissent la marge (80).

[[visuel:escalier-base]]

### Prix fixe ou différentiel

- **Prix fixe** (*flat price*), par exemple 2 700 USD/t : les deux parties sont exposées au prix dès la signature.
- **Différentiel** (*price to be fixed*, PTBF), par exemple « mars +50 » : seule la base est fixée. Le prix final sera le niveau du mars au moment de la fixation, plus 50.

En Ouganda, on achète surtout à prix fixe en UGX : le négociant se couvre dès l'achat. Les gros torréfacteurs européens achètent souvent en différentiel : ils négocient la qualité et la base avec LDC, puis choisissent quand fixer le prix.

**Qui fixe ?** En **buyer's call** (cas courant avec un torréfacteur), c'est l'acheteur ; en **seller's call**, le vendeur. Il faut fixer avant que l'échéance de référence entre en livraison, sinon le contrat est en général roulé sur l'échéance suivante avec un différentiel ajusté (leçon 3).

**Chez LDC, à la fixation**, le trader rachète les futures qui couvraient le stock, au niveau de la fixation. Souvent, les futures achetés par le torréfacteur lui sont transférés directement : c'est un **EFP** (*exchange for physical*). Le prix flat disparaît des deux côtés au même instant.

### Exemple : la suite des 100 t

Point de départ : 100 t achetées à 2 500 USD/t (mars −150), couvertes par 10 lots mars vendus à 2 650 ; coûts de 120 USD/t.

- **Le 18/12**, LDC vend les 100 t à Hambourg « mars +50, buyer's call ». Le prix flat n'est pas encore connu : LDC **garde sa couverture**.
- **Le 2/02**, le mars est à 2 420 et le torréfacteur fixe. Prix de vente : 2 470. LDC rachète ses 10 lots à 2 420.

| Poste | Calcul | USD |
| --- | --- | --- |
| Marge physique | (2 470 − 2 500 − 120) × 100 | −15 000 |
| Futures | (2 650 − 2 420) × 100 | +23 000 |
| **Total** |  | **+8 000** |

On retrouve la marge de la leçon 1 : (+50 − (−150) − 120) × 100 = 8 000 USD. **Le niveau de la fixation n'a pas compté.**

**Le risque de base.** Si LDC n'avait pas vendu en décembre et que la récolte vietnamienne avait attiré les torréfacteurs vers le Vietnam, l'ougandais n'aurait plus trouvé preneur qu'à mars +0. La marge tombe alors à (0 + 150 − 120) × 100 = **3 000 USD**, et la couverture n'y peut rien. **Un stock couvert est une position longue sur la base** : il gagne si la base se renforce et perd si elle s'affaiblit.

Autres causes de variation de la base :

- la logistique : congestion à Mombasa, fret plus cher ;
- la qualité réelle : un lot qui ressort en screen 12 au lieu de 15 ;
- le shilling : un achat fixé en UGX mais payé plus tard ;
- le décalage d'échéances : stock couvert sur mars mais vendu sur mai (leçon 3).

### Différentiels de qualité et d'origine

**Qualité.** Le robusta ougandais est trié par taille de grain (*screen*) et par défauts. Les niveaux ci-dessous sont inventés pour l'exercice : les vrais sont à demander aux traders.

| Qualité, FOB Mombasa | Différentiel illustratif vs ICE (USD/t) |
| --- | --- |
| Screen 18 | +150 |
| Screen 15 | +60 |
| Screen 12 | −20 |
| BHP (grains noirs, cosses) | −300 |

**Origine.** Un torréfacteur compare l'ougandais screen 15 au Vietnam grade 2, au conillon brésilien ou à l'indonésien. Ces écarts bougent avec les récoltes, le fret et la réglementation : l'EUDR peut renchérir une origine bien tracée.

**Lieu de livraison.** Passer de FOB Mombasa à livré Hambourg ajoute le fret, l'assurance, le financement et les frais de port.

Le différentiel facturé au client additionne la qualité, l'origine, la logistique et la marge.

### Ce que ça change pour la data

Un rapport de position a deux dimensions distinctes :

1. **La position prix flat**, en tonnes ou en lots : contrats physiques à prix fixe et futures. Les différentiels non fixés n'y entrent pas.
2. **La position base** : tous les contrats physiques, fixés ou non, ventilés par origine, qualité, lieu et période.

Pour fpa-toolkit, l'effet prix unique se remplace par trois effets : un **effet prix flat net de couverture** (proche de zéro si tout est couvert), un **effet base** ventilé par qualité et origine, et un **effet coûts logistiques**. C'est la lecture que les traders font eux-mêmes de leur marge.

### À retenir

- La base, c'est le prix physique moins le future ; elle dépend du lieu, de la qualité, de l'origine et de la période.
- Un contrat à prix fixe est exposé au prix flat ; un contrat en différentiel n'est exposé qu'à la base, jusqu'à la fixation.
- À la fixation, le négociant rachète ses futures, souvent par EFP.
- La couverture supprime le risque de prix flat, pas le risque de base.
