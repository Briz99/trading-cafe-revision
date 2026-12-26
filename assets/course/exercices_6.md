# Exercices de la leçon 6 : lire un P&L de négociant de bout en bout

## Classer

Pour chaque montant, indique la ligne du P&L et la leçon concernée :

1. −8 000 USD réalisés sur des futures mars rachetés en février, alors que le stock n’est pas vendu.
2. +4 500 USD parce qu’un client a fixé un contrat « mai +150 » alors que le marché ne paierait plus que +120 sur 150 t.
3. −3 200 USD de réévaluation d’une dette fournisseur en UGX.
4. +1 800 USD d’inefficacité sur une couverture de ventes en euros.

### Correction

1. **Rolls** (leçon 3) : c’est la jambe rachetée d’un roll, réalisée avant la vente du stock. Elle se lit avec le physique encore ouvert, jamais seule.
2. **MTM base** (leçon 4) : la vente est fixée mais pas encore livrée ; LDC a vendu 30 USD/t au-dessus du marché, soit (150 − 120) × 150 = 4 500 USD. À la livraison, ce montant passera en base capturée.
3. **Change** (leçon 6) : réévaluation d’une dette en UGX dans des comptes en USD.
4. **Change** (leçon 5) : inefficacité d’une couverture de flux de trésorerie, passée directement au résultat.

## Pont

Même budget que dans la leçon, mais le réel affiche 1 200 t vendues et une base capturée de 185 USD/t. Calcule l’effet volume et l’effet base.

### Correction

Effet volume : (1 200 − 1 100) × 100 = **+10 000 USD**. Effet base : (185 − 190) × 1 200 = **−6 000 USD**. On valorise l’écart de volume à la marge budgétée, puis l’écart de base au volume réel.

## Question ouverte

Le chef de desk t’annonce un mois record de +90 000 USD de contribution, dont +60 000 de MTM prix flat. Quelles questions poses-tu ?

### Correction

Sans la ligne prix flat, la contribution serait de 30 000 USD : le mois record vient d’une position non couverte. Questions à poser :

- Quelle était la position flat nette, et était-elle dans les limites autorisées ?
- S’agit-il d’une prise de position voulue ou d’une couverture incomplète ?
- Ce gain est-il latent ? Que devient-il si le prix se retourne ?
- Quel est le résultat hors prix flat par rapport au budget ?
- Quel impact sur la trésorerie et les appels de marge ?
