import 'dart:convert';
import 'dart:typed_data';

import 'package:lottie/lottie.dart';

/// Minimal valid vector Lottie JSON: one rounded square, 30 fps, [frames].
String testLottieJson({int frames = 60}) => jsonEncode({
      'v': '5.7.4',
      'fr': 30,
      'ip': 0,
      'op': frames,
      'w': 100,
      'h': 100,
      'nm': 'test',
      'ddd': 0,
      'assets': <dynamic>[],
      'layers': [
        {
          'ddd': 0,
          'ind': 1,
          'ty': 4,
          'nm': 'rect',
          'sr': 1,
          'ks': {
            'o': {'a': 0, 'k': 100},
            'r': {'a': 0, 'k': 0},
            'p': {'a': 0, 'k': [0, 0, 0]},
            'a': {'a': 0, 'k': [0, 0, 0]},
            's': {'a': 0, 'k': [100, 100, 100]},
          },
          'ao': 0,
          'shapes': [
            {
              'ty': 'gr',
              'it': [
                {
                  'ty': 'rc',
                  'd': 1,
                  's': {'a': 0, 'k': [60, 60]},
                  'p': {'a': 0, 'k': [0, 0]},
                  'r': {'a': 0, 'k': 8},
                },
                {
                  'ty': 'fl',
                  'c': {'a': 0, 'k': [1, 0.8, 0.2, 1]},
                  'o': {'a': 0, 'k': 100},
                  'r': 1,
                },
                {
                  'ty': 'tr',
                  'p': {'a': 0, 'k': [50, 50]},
                  'a': {'a': 0, 'k': [0, 0]},
                  's': {'a': 0, 'k': [100, 100]},
                  'r': {'a': 0, 'k': 0},
                  'o': {'a': 0, 'k': 100},
                },
              ],
            },
          ],
          'ip': 0,
          'op': frames,
          'st': 0,
          'bm': 0,
        },
      ],
    });

Future<LottieComposition> testComposition({int frames = 60}) {
  return LottieComposition.fromBytes(
    Uint8List.fromList(utf8.encode(testLottieJson(frames: frames))),
  );
}
