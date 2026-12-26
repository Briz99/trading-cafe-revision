/// Typical reasoning errors the checker can recognise in a wrong answer.
enum MistakeCode {
  /// Right size, wrong sign: long and short swapped.
  signInverted(
    'Bon montant, mauvais signe : vérifie le sens de la position. '
    'Un short gagne quand le prix baisse.',
  ),

  /// Off by a factor of 10: lots and tonnes mixed up.
  lotsTonnesMix(
    'Un facteur 10 (ou le nombre de lots) de trop ou de moins : '
    'un lot de robusta fait 10 t. Compte en tonnes, ou en lots × 10, '
    'jamais les deux.',
  ),

  /// A per-tonne figure given where a total in USD was asked.
  perTonneNotTotal(
    "C'est un montant par tonne : multiplie par le tonnage pour obtenir "
    'un résultat en USD.',
  ),

  /// Kilograms and tonnes mixed up (factor 1 000).
  kilogramTonneMix(
    'Un facteur 1 000 : les prix ougandais sont en UGX/kg, ICE est en '
    'USD/t.',
  ),

  /// The roll spread deducted from the physical as well as the futures.
  rollCountedTwice(
    'Le coût du roll est déjà dans les futures : ne le retire pas aussi '
    'du physique.',
  ),

  /// The roll spread forgotten when re-expressing the basis.
  rollForgotten(
    'Il manque le spread du roll : la base achetée se réexprime sur la '
    'nouvelle échéance.',
  ),

  /// The whole hedging gain put in OCI instead of its effective part.
  ociWholeGain(
    'En couverture de flux de trésorerie, seule la partie efficace va en '
    'OCI : le plus petit des deux montants, en valeur absolue.',
  ),

  /// A bridge effect valued on the wrong volume or margin.
  bridgeWrongBase(
    'Effet volume : écart de volume × marge budgétée. Effet base : écart de '
    'base × volume réel. Mélanger les deux fait compter un effet deux '
    'fois.',
  ),

  /// Logistics costs forgotten in the budgeted margin per tonne.
  grossInsteadOfNet(
    'La marge budgétée par tonne se compte après les coûts logistiques : '
    'base captée moins coûts.',
  ),

  /// The futures price level used where only the basis matters.
  flatPriceIncluded(
    "Le niveau du future ne compte pas ici : seule la base (l'écart au "
    'future) est exposée.',
  );

  new(this.explanation);

  /// Plain-language explanation shown to the learner.
  final String explanation;
}
