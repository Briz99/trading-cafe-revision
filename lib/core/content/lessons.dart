/// Lesson titles, as in the course document.
const lessonTitles = <int, String>{
  1: 'Physique, papier et couverture',
  2: 'Base et différentiels',
  3: 'Rolls de futures',
  4: 'MTM et appels de marge',
  5: 'Comptabilité de couverture IFRS 9',
  6: 'Lire un P&L de négociant',
};

String lessonTitle(int lesson) => lessonTitles[lesson] ?? 'Leçon $lesson';
