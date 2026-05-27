import '../entities/feature_entity.dart';

class GetOnboardingFeatures {
  List<FeatureEntity> call() {
    return const [
      FeatureEntity(
        title: 'Single tap payments',
        description: 'Enjoy seamless payments without the wait for OTPs',
        iconType: FeatureIconType.singleTap,
      ),
      FeatureEntity(
        title: 'Zero failures',
        description: 'Zero payment failures ensure you never miss an order',
        iconType: FeatureIconType.zeroFailures,
      ),
      FeatureEntity(
        title: 'Real-time refunds',
        description: 'No need to wait for refunds. blinkit Money refunds are instant!',
        iconType: FeatureIconType.realTimeRefunds,
      ),
    ];
  }
}
