# Leçon 1 : physique, papier et couverture

Un négociant achète et vend du café réel, mais gère son risque de prix avec des futures : couvert, il ne parie plus sur le prix du marché.

### Deux marchés : le physique et le papier

**Le physique**, c'est le café réel : des sacs de robusta ougandais (screen 18, 15, 12, FAQ) achetés à des producteurs, des collecteurs ou des usines de décorticage, stockés, triés, mis en conteneurs à Mombasa puis vendus à un torréfacteur européen. Un contrat physique précise la qualité, la quantité, le lieu (FOB Mombasa, livré Hambourg), la période d'expédition et le prix.

**Le papier**, ce sont des contrats financiers standardisés, surtout les **futures ICE**. Ils servent à fixer un prix et à transférer le risque. Presque tous sont fermés par une opération inverse avant l'échéance, sans livraison.

### Les deux contrats de référence

|  | Robusta (ICE Europe, Londres) | Arabica « C » (ICE US, New York) |
| --- | --- | --- |
| Code | RC | KC |
| Taille d'un lot | 10 t | 37 500 lb (≈ 17 t) |
| Cotation | USD/t | cents US/lb |
| Pas de cotation | 1 USD/t = 10 USD par lot | 0,05 c/lb = 18,75 USD par lot |
| Échéances | janv., mars, mai, juil., sept., nov. | mars, mai, juil., sept., déc. |

Conversion : **1 c/lb = 22,0462 USD/t**. L'arabica à 270 c/lb vaut environ 5 950 USD/t, contre environ 2 640 pour le robusta. Cet écart d'environ 3 300 USD/t s'appelle l'**arbitrage** arabica/robusta. Le café ougandais est surtout du robusta : le contrat de référence est celui de Londres.

**Les échéances.** Chaque mois de livraison est un contrat à part. Le 11/12/2026, le robusta janvier 27 clôturait vers 2 640 USD/t et le mars 27 vers 2 650. L'ensemble de ces prix forme la **courbe** (leçon 3). Une position doit être fermée ou roulée avant la période de livraison, qui commence quelques jours avant le mois d'échéance (dates exactes dans le calendrier ICE). On se couvre sur l'échéance la plus proche de la date de vente du physique, sans entrer dans la période de livraison.

[[visuel:calendrier]]

**Long ou short.** Acheter un future, c'est être *long* : on gagne si le prix monte. Vendre, c'est être *short* : on gagne s'il baisse. Le résultat vaut la variation de prix multipliée par le tonnage : 1 lot de robusta qui bouge de 100 USD/t donne 1 000 USD.

**Future ou option : engagement ou droit.** Acheter un future, c'est s'engager à acheter à un prix fixé aujourd'hui, pour une date future. On gagne si le prix monte, on perd s'il baisse, sans possibilité de renoncer. Le droit sans l'obligation, c'est une option (un *call* pour acheter, un *put* pour vendre), payée d'avance par une prime. En pratique, on revend le future avant l'échéance et on encaisse la différence, réglée chaque jour par appels de marge (leçon 4).

### Pourquoi un négociant se couvre

1. **Les prix bougent beaucoup** : le robusta a perdu environ 19 % en un mois (de 3 245 à 2 640 USD/t).
2. **Les marges sont fines** : quelques dizaines de dollars par tonne sur un produit à 2 600, soit 2 à 4 %. Sur un stock non couvert, une baisse de 5 % efface la marge.
3. **Le métier n'est pas de parier sur le prix** : la valeur ajoutée vient de la qualité, de la logistique, du financement et des écarts entre origines.
4. **Les banques l'exigent** : un stock non couvert coûte plus cher à financer, quand il est financé.

Règle de base : **une position physique se couvre par une position papier de sens contraire.**

- Stock acheté, pas encore vendu : *long physique*, donc on **vend** des futures.
- Café vendu à prix fixe, pas encore acheté : *short physique*, donc on **achète** des futures.

[[visuel:gains]]

### Exemple : 100 t de robusta ougandais

Le 11/12, LDC Uganda achète 100 t à 10 775 UGX/kg. Avec un dollar à 4 310 UGX, cela fait **2 500 USD/t**, soit 1,0775 milliard d'UGX ou **250 000 USD**. On suppose des comptes en USD et une conversion au paiement : le risque de change s'arrête là (leçon 6).

Les traders prévoient de revendre en février à un torréfacteur de Hambourg, au prix du future mars + 50 USD/t. Les coûts (transformation, transport, financement) sont de 120 USD/t. Le mars étant à 2 650, la vente attendue est à 2 700 : **marge attendue de 80 USD/t, soit 8 000 USD**.

Le même jour, le trader vend **10 lots de robusta mars 27 à 2 650** (100 t).

| En février | Le mars baisse à 2 350 | Le mars monte à 2 950 |
| --- | --- | --- |
| Prix de vente du physique (USD/t) | 2 400 | 3 000 |
| Marge physique (USD) | −22 000 | +38 000 |
| Résultat des futures (USD) | +30 000 | −30 000 |
| **Total couvert (USD)** | **+8 000** | **+8 000** |

Sans couverture, le résultat irait de −22 000 à +38 000 USD. Avec couverture, il reste à 8 000 USD dans les deux cas : la marge est figée. Ce qui reste exposé, c'est l'écart entre le prix physique et le future (−150 à l'achat, +50 à la vente) : la **base**, sujet de la leçon 2.

Deux points qui reviendront :

- **Trésorerie** : quand le prix monte, les futures perdent jour après jour et ces pertes se paient en cash (appels de marge), alors que le gain physique n'arrive qu'à la vente. La couverture protège le P&L, pas la trésorerie (leçon 4).
- **Clôture comptable** : si une clôture tombe entre l'achat et la vente, le P&L montre une grosse perte sur une ligne et un gros gain sur une autre (leçon 5).

### Lien avec fpa-toolkit

Dans un négoce couvert, un effet prix physique isolé ne veut rien dire : ici, −30 000 USD d'effet prix sont compensés par +30 000 USD de résultat sur futures. Le pont d'écarts de marge doit afficher une barre « résultat de couverture » à côté de l'effet prix, ou les fusionner en un **effet prix net de couverture**. L'effet restant est alors l'effet base, celui que les traders pilotent.

### À retenir

- Le physique, c'est le café réel ; le papier, ce sont les futures ICE, qui servent surtout à fixer un prix et à se couvrir.
- Robusta de Londres : lots de 10 t, en USD/t, six échéances par an. Arabica de New York : 37 500 lb, en c/lb, cinq échéances.
- Une couverture est une position papier de sens opposé à la position physique, prise sur l'échéance proche de la vente.
- Se couvrir remplace un pari sur le prix flat par une exposition à la base.

### Exercices de la leçon 1

1. **Arabica.** Un trader achète 2 lots d'arabica mars 27 à 270 c/lb et les revend à 262 c/lb. Quel est son résultat en USD ? Combien de lots de robusta couvriraient à peu près le même tonnage ?
2. **Achat en UGX.** LDC Uganda achète 200 t à 10 500 UGX/kg, avec un dollar à 4 300 UGX, pour une vente prévue fin avril.
   1. Quel est le prix en USD/t, et le total en USD ?
   2. Combien de lots faut-il vendre, et sur quelle échéance ?
   3. Si cette échéance baisse de 180 USD/t avant la vente, quel est le résultat des futures ?
3. **Sens de la couverture.** Le 15 janvier, LDC vend 50 t de robusta ougandais à prix fixe à un torréfacteur italien, pour juin, sans avoir encore acheté le café. Quelle est sa position physique ? Quelle opération fait-il sur les futures, avec combien de lots et sur quelle échéance ? Sans couverture, que se passe-t-il si le robusta monte de 400 USD/t avant qu'il achète ?
