import 'package:beninconnect/features/shell/presentation/pages/main_shell/logic/create_menu_item.dart';
import 'package:beninconnect/features/shell/presentation/pages/main_shell/logic/radial_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final count in [4, 5]) {
    test('$count entrées : au-dessus du bouton, de gauche à droite et symétriques', () {
      final offsets = RadialLayout.offsets(count);
      expect(offsets, hasLength(count));
      expect(offsets.every((o) => o.dy < -RadialLayout.lift), isTrue);
      for (var i = 1; i < offsets.length; i++) {
        expect(offsets[i].dx, greaterThan(offsets[i - 1].dx));
        // Libellés de 88 px sans chevauchement.
        expect((offsets[i] - offsets[i - 1]).distance, greaterThanOrEqualTo(88));
      }
      expect(offsets.first.dx, closeTo(-offsets.last.dx, 0.001));
      expect(offsets.first.dy, closeTo(offsets.last.dy, 0.001));
    });
  }

  test('le rayon se réduit sur un petit écran', () {
    expect(RadialLayout.radiusFor(430, 5), RadialLayout.maxRadius);
    expect(RadialLayout.radiusFor(320, 5), lessThan(RadialLayout.maxRadius));
  });

  test('une seule entrée : droit au-dessus', () {
    expect(RadialLayout.offsets(1).single.dx, 0);
  });

  test('apparition en cascade', () {
    expect(RadialLayout.intervalOf(0, 5).begin, 0);
    expect(RadialLayout.intervalOf(4, 5).begin, greaterThan(RadialLayout.intervalOf(3, 5).begin));
  });

  test('Voyage seulement si le module est ouvert', () {
    expect(CreateMenuItem.available(voyagesEnabled: false).map((i) => i.title), isNot(contains('Voyage')));
    expect(CreateMenuItem.available(voyagesEnabled: true).map((i) => i.title), contains('Voyage'));
  });
}
