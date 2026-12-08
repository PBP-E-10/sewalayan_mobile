const itemScoreLabels = {
  'functional_score': 'Fungsi dan performa',
  'physical_score': 'Kondisi fisik',
  'safety_score': 'Keamanan',
  'completeness_score': 'Kelengkapan',
  'hygiene_score': 'Kebersihan',
};

typedef ItemCategory = ({int id, String name});

String conditionGrade(Map<String, int> scores) {
  final function = scores['functional_score']!;
  final safety = scores['safety_score']!;
  if (safety <= 2 || function == 1 || scores['hygiene_score'] == 1) {
    return 'Tidak Layak Disewakan';
  }
  if (function == 2) return 'Grade D — Cukup';
  if (scores.values.every((score) => score == 4)) {
    return 'Grade A — Seperti Baru';
  }
  if (function == 4 &&
      safety == 4 &&
      scores['physical_score']! >= 3 &&
      scores['completeness_score']! >= 3) {
    return 'Grade B — Sangat Baik';
  }
  return 'Grade C — Baik/Layak Pakai';
}
