enum FeatureIconType {
  singleTap,
  zeroFailures,
  realTimeRefunds,
}

class FeatureEntity {
  final String title;
  final String description;
  final FeatureIconType iconType;

  const FeatureEntity({
    required this.title,
    required this.description,
    required this.iconType,
  });
}
