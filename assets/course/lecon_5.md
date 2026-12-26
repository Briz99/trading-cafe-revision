# Leçon 5 : comptabilité de couverture IFRS 9

La comptabilité de couverture ne change pas le résultat économique d’une couverture : elle change **le moment** où le résultat de l’élément couvert et celui de la couverture apparaissent, pour qu’ils tombent dans la même période.

### Corrigé de la leçon 4

**Exercice 1 (MTM d’un stock couvert).**

1. Valeur de marché : future + base de marché = 2 650 − 130 = **2 520 USD/t**. MTM du stock : (2 520 − 2 700) × 60 = **−10 800 USD**.
2. MTM des futures (short) : (2 800 − 2 650) × 60 = **+9 000 USD**. P&L total : **−1 800 USD**.
3. Variation de base × tonnage : (−130 − (−100)) × 60 = −30 × 60 = **−1 800 USD**. La base s’est affaiblie de 30 : c’est tout le P&L.

**Exercice 2 (appels de marge).** Short 20 lots = 200 t : LDC paie quand le cours monte.

| Jour | Cours | Variation | Marge de variation |
| --- | --- | --- | --- |
| 1 | 2 700 | +50 | −10 000 USD (payés) |
| 2 | 2 760 | +60 | −12 000 USD (payés) |
| 3 | 2 720 | −40 | +8 000 USD (reçus) |
| 4 | 2 800 | +80 | −16 000 USD (payés) |

Cumul : **−30 000 USD**. Vérification en un calcul : (2 650 − 2 800) × 200 = −30 000 USD.

**Exercice 3 (contrat en différentiel).**

1. LDC a vendu la base à +120, alors que le marché ne paierait plus que +90 : MTM = (120 − 90) × 100 = **+3 000 USD**, un gain.
2. Tant que le client n’a pas fixé, le contrat ne porte que la base : le prix final sera « juillet à la fixation + 120 », et le niveau du juillet sera neutralisé par les futures rachetés à ce moment-là.

### Le problème : un décalage comptable

La leçon 4 l’a montré : si l’élément couvert et sa couverture ne sont pas valorisés de la même façon, le P&L affiche une seule jambe. Reprenons les 100 t couvertes par 10 lots mars vendus à 2 650, avec le mars monté à 2 779.

- Les futures sont **toujours** valorisés au marché, par le résultat : −12 900 USD.
- Si le stock est au **coût** (250 000 USD, comme dans une usine de transformation), il ne bouge pas.
- Le P&L du mois affiche donc **−12 900 USD** alors que la position est parfaitement couverte. Le gain sur le stock n’apparaîtra qu’à la vente, le mois suivant.

La comptabilité de couverture corrige ce décalage, à condition de respecter les règles d’IFRS 9.

[[visuel:decalage]]

### Quand un négociant en a besoin

Chez un négociant dont **tout** est déjà au marché (stocks à la juste valeur selon IAS 2, contrats physiques à terme traités comme dérivés), le physique et les futures bougent ensemble dans le P&L : pas de décalage, donc pas besoin de comptabilité de couverture. On parle de **couverture économique**.

Le décalage réapparaît dans quatre cas :

- un **stock au coût** (entité de transformation plutôt que de négoce) ;
- un **contrat physique « own use »** : un contrat d’achat ou de vente conclu pour les besoins propres de l’entreprise n’est pas un dérivé et n’est donc pas valorisé au marché (IFRS 9 permet toutefois de le désigner à la juste valeur pour supprimer le décalage) ;
- une **transaction future** pas encore contractée, par exemple des ventes en euros prévues le trimestre prochain ;
- le **change**, quand l’entité tient ses comptes en USD et vend en EUR à des clients européens.

Le traitement exact chez LDC est à vérifier avec la comptabilité : c’est souvent sur le change et les transactions futures que la comptabilité de couverture est utilisée.

### Les trois types de relation

| Type | Ce qu’on couvre | Traitement de la couverture |
| --- | --- | --- |
| Juste valeur (*fair value hedge*) | La valeur d’un actif, d’un passif ou d’un engagement ferme | Dérivé au résultat ; l’élément couvert est réévalué au résultat pour le risque couvert |
| Flux de trésorerie (*cash flow hedge*) | La variabilité de flux futurs : transaction prévue hautement probable | Partie efficace du dérivé en capitaux propres (OCI), recyclée en résultat quand la transaction couverte touche le résultat ; partie inefficace au résultat |
| Investissement net à l’étranger | Les capitaux propres d’une filiale en devise | Comme un cash flow hedge (rare dans le quotidien d’un desk) |

**Couverture de juste valeur, exemple du stock au coût.** On désigne la **composante de risque** « prix ICE » du stock comme élément couvert : IFRS 9 l’autorise quand elle est identifiable séparément et mesurable de façon fiable, ce qui est le cas du future de référence pour le café. À la clôture :

- futures : −12 900 USD au résultat ;
- stock : valeur comptable ajustée de +129 × 100 = **+12 900 USD** au résultat, pour le seul risque couvert ;
- P&L : **0**. La base n’est pas couverte : sa variation n’est pas réévaluée et apparaîtra à la vente.

**Couverture de flux de trésorerie, exemple du change.** LDC Uganda tient ses comptes en USD et prévoit de manière hautement probable 1 000 000 EUR de ventes en mars. En janvier, il vend 1 000 000 EUR à terme à 1,0700.

- Fin janvier, le terme mars vaut 1,0500 : le contrat de change gagne environ (1,0700 − 1,0500) × 1 000 000 = **+20 000 USD**.
- La transaction couverte, mesurée par un **dérivé hypothétique** qui reproduit exactement ses conditions, a varié de −19 200 USD.
- Règle du « plus petit des deux » : **19 200 USD en OCI** (réserve de couverture, dans les capitaux propres) et **800 USD au résultat** (inefficacité).
- En mars, la vente est encaissée au cours du jour, 1,0400 : chiffre d’affaires 1 040 000 USD. La réserve est recyclée dans le chiffre d’affaires, qui ressort à environ 1 070 000 USD : le cours de 1,0700 a été garanti.

[[visuel:oci]]

### Les conditions d’IFRS 9

Une relation n’est qualifiée que si trois conditions d’efficacité sont remplies :

1. une **relation économique** entre l’élément couvert et l’instrument (leurs valeurs bougent en sens inverse sous l’effet du même risque) ;
2. le **risque de crédit** ne domine pas ces variations ;
3. un **ratio de couverture** cohérent avec les quantités réellement utilisées par la gestion des risques.

Il n’y a **plus de seuil de 80 à 125 %** : c’était la règle de l’ancienne norme, IAS 39. Sous IFRS 9, l’efficacité s’apprécie de façon prospective et qualitative ou quantitative, et l’inefficacité réelle est simplement mesurée et passée au résultat. Une relation ne peut pas être arrêtée volontairement tant qu’elle remplit ses objectifs ; si le ratio dérive, on la **rééquilibre**.

Sources d’inefficacité typiques dans le café :

- la **base** (qualité, origine, lieu) quand on couvre le prix total avec un future ;
- le **calendrier** : échéance du future différente de la date du flux couvert ;
- les **quantités** : les lots ronds de 10 t ne collent pas exactement au tonnage ;
- le **risque de crédit** de la contrepartie, pour un contrat de gré à gré.

### La documentation

Tout se joue **au départ** : la relation doit être formellement désignée et documentée à sa mise en place, jamais après coup. La documentation précise :

- l’objectif et la stratégie de gestion du risque ;
- l’instrument de couverture et l’élément couvert ;
- la nature du risque couvert (prix ICE, change EUR/USD…) ;
- la méthode d’appréciation de l’efficacité, les sources d’inefficacité et le ratio de couverture.

Pour un data engineer, c’est une table de relations de couverture : identifiant, date de désignation, élément couvert, instruments rattachés (les `trade_id` de la leçon 3), risque, ratio, méthode, et un historique des tests et de l’inefficacité mesurée.

### Ce que ça change dans le reporting

- Une partie du résultat des couvertures passe par les **capitaux propres** (OCI) avant de revenir au résultat : le P&L du mois et la variation de la réserve de couverture se lisent ensemble.
- Le **chiffre d’affaires** et le **coût des ventes** peuvent intégrer les montants recyclés : le prix « vu » dans les comptes est le prix couvert, pas le prix spot.
- La plupart des négociants publient aussi un **résultat sous-jacent** (ou « de gestion ») qui neutralise les décalages de timing. Le rôle du FP&A est de réconcilier ce résultat de gestion avec le résultat IFRS.
- Dans le pont d’écarts de marge, cela ajoute une barre **« effet comptabilité de couverture et timing »**, distincte de l’effet base et de l’effet change.

### À retenir

- La comptabilité de couverture ne crée ni ne supprime de résultat : elle aligne le moment où couverture et élément couvert touchent le P&L.
- Un négociant entièrement au marché n’en a pas besoin ; elle sert pour les stocks au coût, les contrats own use, les transactions futures et le change.
- Juste valeur : l’élément couvert est réévalué au résultat pour le risque couvert. Flux de trésorerie : la partie efficace du dérivé attend en OCI.
- IFRS 9 exige une relation économique, un risque de crédit non dominant et un ratio cohérent ; le seuil de 80 à 125 % n’existe plus.
- La documentation se fait au départ, jamais après coup.

### Exercices de la leçon 5

1. **Stock au coût.** Une entité tient 200 t de café au coût, couvertes par la vente de 20 lots à 2 600. En fin de mois, le future est à 2 450, la base n’a pas bougé.
   1. Quel est le P&L du mois sans comptabilité de couverture ?
   2. Et avec une couverture de juste valeur sur la composante prix ICE ?
2. **Change.** LDC prévoit 800 000 EUR de ventes en avril et vend ce montant à terme à 1,0800. À la clôture, le terme avril vaut 1,0600 ; le dérivé hypothétique a varié de −15 000 USD.
   1. Quel est le gain du contrat de change ?
   2. Combien va en OCI, combien au résultat ?
   3. Quel montant total en USD la couverture garantit-elle, à peu près, pour ces ventes ?
3. **Besoin ou pas ?** Pour chaque cas, dis si la comptabilité de couverture est utile pour éviter un décalage dans le P&L, et pourquoi.
   1. Un stock de négoce à la juste valeur, couvert par des futures.
   2. Un contrat d’achat own use à prix fixe, couvert par des futures.
   3. Des ventes en euros prévues, couvertes par du change à terme.
