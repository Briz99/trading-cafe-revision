/// A small, invented dashboard file in the format written by fpa-toolkit.
const sampleBoard = '''
{
 "version": 1,
 "genere_le": "2026-12-21",
 "series": [
  {"id": "usd_ugx_quotidien", "titre": "Dollar en shillings",
   "unite": "UGX pour 1 USD", "decimales": 0, "note": "", "variation": 120.0,
   "periode": "20 séances", "age_max_jours": 7,
   "points": [["2026-12-14", 4180.0], ["2026-12-15", 4230.0],
    ["2026-12-16", 4210.0], ["2026-12-17", 4290.0], ["2026-12-21", 4300.0]]},
  {"id": "cot_robusta_fonds_net", "titre": "Position nette des fonds, robusta",
   "unite": "lots", "decimales": 0, "note": "Négatif : les fonds sont vendeurs.",
   "variation": -9000.0, "periode": "4 semaines", "age_max_jours": 14,
   "points": [["2026-11-24", 6000.0], ["2026-12-01", 2000.0],
    ["2026-12-08", -1000.0], ["2026-12-09", -3000.0]]},
  {"id": "eur_usd_quotidien", "titre": "Euro en dollars",
   "unite": "USD pour 1 EUR", "decimales": 4, "note": "", "variation": null,
   "periode": "20 séances", "age_max_jours": 7,
   "points": [["2026-12-18", 1.071], ["2026-12-21", 1.0665]]}
 ],
 "alertes": [
  {"id": "a", "titre": "Fonds très vendeurs sur le robusta",
   "gravite": "attention", "declenche": true, "date_donnee": "2026-12-09",
   "message": "9e percentile (seuil ≤ 15e percentile) : déclenché",
   "lecture_fpa": "Risque de rachat brutal et de hausse rapide des prix."},
  {"id": "b", "titre": "Shilling au-delà de 4 400 UGX pour 1 USD",
   "gravite": "alerte", "declenche": false, "date_donnee": "2026-12-21",
   "message": "4 300 (seuil ≥ 4 400) : non déclenché",
   "lecture_fpa": "Gain de change sur les achats en UGX."}
 ]
}
''';
