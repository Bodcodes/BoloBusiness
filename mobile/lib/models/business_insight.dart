enum InsightType { positive, warning, critical, information }

enum InsightCategory {
  sales,
  expenses,
  performance,
  udhaar,
  inventory,
  general,
}

class BusinessInsight {
  final String title;
  final String description;
  final InsightType type;
  final InsightCategory category;

  const BusinessInsight({
    required this.title,
    required this.description,
    required this.type,
    required this.category,
  });
}
