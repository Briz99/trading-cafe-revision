# Leçon 2 : base et différentiels

Couvert, un négociant ne gagne plus sur le niveau du marché mais sur la base : la base vendue moins la base achetée, moins les coûts.

### Corrigé de la leçon 1

**Exercice 1 (arabica).** L'écart est de 8 c/lb, soit 0,08 USD/lb. Sur un lot de 37 500 lb, cela fait 3 000 USD : **perte de 6 000 USD** sur deux lots (achat à 270, revente à 262). Le tonnage est de 75 000 lb, soit 34 t : **3,4 lots** de robusta, donc 3 lots (ou 4) en pratique, car on ne trade que des lots entiers.

**Exercice 2 (achat en UGX).**

1. 10 500 × 1 000 / 4 300 = **2 441,86 USD/t**. Total : 200 × 2 441,86 = **488 372 USD** (2,1 milliards d'UGX).
2. 200 t / 10 t = **20 lots**. Il n'existe pas d'échéance avril en robusta, et mars entre en livraison fin février : on vend **mai**.
3. On est short futures : quand le prix baisse de 180, on **gagne 36 000 USD**. Le stock physique perd à peu près autant.

**Exercice 3 (vente à prix fixe).** Short physique ; on **achète 5 lots**. Il n'y a pas d'échéance juin, et mai entre en livraison fin avril : on prend **juillet**. Sans couverture, une hausse de 400 USD/t renchérit l'achat de **20 000 USD** alors que le prix de vente est figé : c'est une **perte réelle** sur la marge, pas un manque à gagner.

Les trois réflexes : un lot fait 10 t ; on ne se couvre que sur des échéances qui existent ; un short gagne quand le prix baisse.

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

### Exercices de la leçon 2

1. **Calcul de base.** Le 5/01, un lot de screen 15 FOB Mombasa vaut 2 790 USD/t et le mai cote 2 680. Le 12/01, le physique vaut 2 730 et le mai 2 600.
   1. Quelle est la base à chaque date, et comment a-t-elle évolué ?
   2. LDC détient 60 t de ce café, couvertes par 6 lots mai vendus à 2 680. Quel est son résultat physique, futures et total sur la semaine ?
2. **Vente en différentiel.** LDC détient 80 t achetées à 2 450, couvertes par 8 lots juillet vendus à 2 600. Il les vend « juillet +120, buyer's call », et le client fixe à 2 380.
   1. Quel est le prix de vente ?
   2. Quels sont le résultat physique, le résultat futures et le total, sans les coûts ?
   3. Quelle base LDC avait-il achetée, et comment la retrouve-t-on dans le total ?
3. **Rapport de position.** Le portefeuille contient 300 t de stock acheté à prix fixe, 120 t vendues à prix fixe, 150 t vendues en différentiel non fixé et 15 lots de futures vendus.
   1. Quelle est la position prix flat nette, en tonnes et en lots ? LDC est-il long ou short ?
   2. Quelle est l'exposition à la base, en tonnes ?
