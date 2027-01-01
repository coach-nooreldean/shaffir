import 'package:flutter_test/flutter_test.dart';
import 'package:shaffir/cipher/shaffir_cipher.dart';

void main() {
  group('ShaffirCipher', () {
    test('all 32 keys round-trip cleanly', () {
      for (final entry in ShaffirCipher.allPairs) {
        expect(ShaffirCipher.encode(entry.key), entry.value,
            reason: 'Encoding ${entry.key}');
        expect(ShaffirCipher.decode(entry.value), entry.key,
            reason: 'Decoding ${entry.value}');
      }
    });

    test('encodes and decodes Arabic phrase accurately', () {
      const phrase = 'السلام عليكم';
      const encoded = 'hgsghl ugd;l';
      expect(ShaffirCipher.encode(phrase), encoded);
      expect(ShaffirCipher.decode(encoded), phrase);
    });

    test('normalizes hamza variants during encoding', () {
      expect(ShaffirCipher.encode('أإآٱ'), 'hhhh');
      expect(ShaffirCipher.encode('ئ'), 'v');
    });

    test('decoding is case-insensitive for auto-capitalization', () {
      expect(ShaffirCipher.decode('Hgsghl'), 'السلام');
    });

    test('preserves spaces, numbers, punctuation, and emojis', () {
      const mixed = 'س 123! 😊';
      final encoded = ShaffirCipher.encode(mixed);
      expect(encoded, 's 123! 😊');
      expect(ShaffirCipher.decode(encoded), mixed);
    });
  });
}
