import 'package:beninconnect/core/utils/file_size_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('octets, Ko, Mo', () {
    expect(FileSizeFormatter.format(850), '850 o');
    expect(FileSizeFormatter.format(120 * 1024), '120 Ko');
    expect(FileSizeFormatter.format((2.4 * 1024 * 1024).round()), '2,4 Mo');
  });
}
