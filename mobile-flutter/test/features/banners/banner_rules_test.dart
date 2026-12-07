import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/banners/data/models/home_banner_model.dart';
import 'package:beninconnect/features/banners/domain/entities/banner_destination.dart';
import 'package:beninconnect/features/banners/domain/rules/banner_targets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BannerTargets', () {
    test('écran connu, lien https, clé inconnue', () {
      final screen = BannerTargets.resolve('jobs', voyagesEnabled: false);
      expect(screen, isA<ScreenDestination>());
      expect((screen! as ScreenDestination).route, AppRoutes.jobs);

      final link = BannerTargets.resolve('https://monbenin.com/aide', voyagesEnabled: false);
      expect((link! as LinkDestination).url, 'https://monbenin.com/aide');

      expect(BannerTargets.resolve('http://exemple.com', voyagesEnabled: true), isNull);
      expect(BannerTargets.resolve('inconnu', voyagesEnabled: true), isNull);
    });

    test('voyages ignoré tant que le module est fermé', () {
      expect(BannerTargets.resolve('voyages.publish', voyagesEnabled: false), isNull);
      final open = BannerTargets.resolve('voyages.publish', voyagesEnabled: true)! as ScreenDestination;
      expect(open.route, AppRoutes.tripPublishPath);
    });
  });

  test('lecture des bannières', () {
    final banners = HomeBannerModel.listFromJson([
      {
        'id': 'b1',
        'title': 'Rentrée',
        'imagePath': 'uploads/b1.jpg',
        'target': '',
        'actions': [
          {'label': 'Emplois', 'icon': 'briefcase-outline', 'target': 'jobs'},
        ],
      },
    ]);
    expect(banners.single.target, isNull);
    expect(banners.single.actions.single.target, 'jobs');
  });
}
