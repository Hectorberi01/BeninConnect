import 'package:beninconnect/features/banners/domain/entities/banner_action.dart';
import 'package:beninconnect/features/banners/domain/entities/home_banner.dart';

/// Conversion JSON des bannières.
abstract final class HomeBannerModel {
  static HomeBanner fromJson(Map<String, Object?> j) => HomeBanner(
        id: j['id'] as String? ?? '',
        title: j['title'] as String? ?? '',
        imagePath: j['imagePath'] as String? ?? '',
        target: (j['target'] as String?)?.isEmpty ?? true ? null : j['target'] as String?,
        actions: [
          for (final a in (j['actions'] as List<Object?>? ?? const []).cast<Map<String, Object?>>())
            BannerAction(
              label: a['label'] as String? ?? '',
              icon: a['icon'] as String? ?? '',
              target: a['target'] as String? ?? '',
            ),
        ],
      );

  static List<HomeBanner> listFromJson(Object? json) =>
      (json as List<Object?>? ?? const []).cast<Map<String, Object?>>().map(fromJson).toList();
}
