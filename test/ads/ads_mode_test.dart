import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AdsMode.fromDefine', () {
    test('empty debug defaults to test', () {
      expect(AdsMode.fromDefine('', release: false), AdsMode.test);
    });
    test('empty release defaults to live', () {
      expect(AdsMode.fromDefine('', release: true), AdsMode.live);
    });
    test('explicit fake wins', () {
      expect(AdsMode.fromDefine('fake', release: true), AdsMode.fake);
    });
    test('explicit test wins', () {
      expect(AdsMode.fromDefine('test', release: true), AdsMode.test);
    });
    test('explicit live wins', () {
      expect(AdsMode.fromDefine('live', release: false), AdsMode.live);
    });
    test('case and spaces are ignored', () {
      expect(AdsMode.fromDefine('  FAKE ', release: true), AdsMode.fake);
      expect(AdsMode.fromDefine(' Test', release: false), AdsMode.test);
    });
    test('unknown value uses the build default', () {
      expect(AdsMode.fromDefine('other', release: false), AdsMode.test);
      expect(AdsMode.fromDefine('other', release: true), AdsMode.live);
    });
  });

  group('AdsIds', () {
    const androidArgs = {
      'androidBanner': 'b',
      'androidInterstitial': 'i',
      'androidRewarded': 'r',
      'iosBanner': 'ib',
      'iosInterstitial': 'ii',
      'iosRewarded': 'ir',
    };

    test('fake mode has no ids on either platform', () {
      for (final platform in AdPlatform.values) {
        final ids = AdsIds.resolve(mode: AdsMode.fake, platform: platform);
        expect(ids.banner, isNull);
        expect(ids.interstitial, isNull);
        expect(ids.rewarded, isNull);
      }
    });

    test('test mode uses the official Android sample ids', () {
      final ids = AdsIds.resolve(
        mode: AdsMode.test,
        platform: AdPlatform.android,
      );
      expect(ids.banner, 'ca-app-pub-3940256099942544/9214589741');
      expect(ids.interstitial, 'ca-app-pub-3940256099942544/1033173712');
      expect(ids.rewarded, 'ca-app-pub-3940256099942544/5224354917');
    });

    test('test mode uses the official iOS sample ids', () {
      final ids = AdsIds.resolve(mode: AdsMode.test, platform: AdPlatform.ios);
      expect(ids.banner, 'ca-app-pub-3940256099942544/2435281174');
      expect(ids.interstitial, 'ca-app-pub-3940256099942544/4411468910');
      expect(ids.rewarded, 'ca-app-pub-3940256099942544/1712485313');
    });

    test('sample app ids are the published Google ones', () {
      expect(AdsIds.androidSampleAppId, endsWith('~3347511713'));
      expect(AdsIds.iosSampleAppId, endsWith('~1458002511'));
    });

    test('live mode uses all six defines per platform', () {
      final android = AdsIds.resolve(
        mode: AdsMode.live,
        platform: AdPlatform.android,
        androidBanner: androidArgs['androidBanner'],
        androidInterstitial: androidArgs['androidInterstitial'],
        androidRewarded: androidArgs['androidRewarded'],
        iosBanner: androidArgs['iosBanner'],
        iosInterstitial: androidArgs['iosInterstitial'],
        iosRewarded: androidArgs['iosRewarded'],
      );
      expect(android.banner, 'b');
      expect(android.interstitial, 'i');
      expect(android.rewarded, 'r');

      final ios = AdsIds.resolve(
        mode: AdsMode.live,
        platform: AdPlatform.ios,
        androidBanner: androidArgs['androidBanner'],
        androidInterstitial: androidArgs['androidInterstitial'],
        androidRewarded: androidArgs['androidRewarded'],
        iosBanner: androidArgs['iosBanner'],
        iosInterstitial: androidArgs['iosInterstitial'],
        iosRewarded: androidArgs['iosRewarded'],
      );
      expect(ios.banner, 'ib');
      expect(ios.interstitial, 'ii');
      expect(ios.rewarded, 'ir');
    });

    test('live mode never falls back to sample ids', () {
      final ids = AdsIds.resolve(
        mode: AdsMode.live,
        platform: AdPlatform.android,
        androidBanner: '',
        androidInterstitial: '',
        androidRewarded: '',
        iosBanner: '',
        iosInterstitial: '',
        iosRewarded: '',
      );
      expect(ids.banner, isNull);
      expect(ids.interstitial, isNull);
      expect(ids.rewarded, isNull);
    });

    test('live mode keeps present ids and nulls only missing ones', () {
      final ids = AdsIds.resolve(
        mode: AdsMode.live,
        platform: AdPlatform.android,
        androidBanner: ' real-banner ',
        androidInterstitial: '  ',
        androidRewarded: '',
        iosBanner: '',
        iosInterstitial: '',
        iosRewarded: '',
      );
      expect(ids.banner, 'real-banner');
      expect(ids.interstitial, isNull);
      expect(ids.rewarded, isNull);
    });

    test('missingLiveIds lists missing formats only in live mode', () {
      const ids = AdUnitIds(banner: 'b', rewarded: 'r');
      expect(AdsIds.missingLiveIds(AdsMode.live, ids), [AdFormat.interstitial]);
      expect(AdsIds.missingLiveIds(AdsMode.test, ids), isEmpty);
      expect(AdsIds.missingLiveIds(AdsMode.fake, ids), isEmpty);
    });

    test('missingLiveIds is empty when all ids exist', () {
      const ids = AdUnitIds(banner: 'b', interstitial: 'i', rewarded: 'r');
      expect(AdsIds.missingLiveIds(AdsMode.live, ids), isEmpty);
    });

    test('forFormat reads each id', () {
      const ids = AdUnitIds(banner: 'b', interstitial: 'i', rewarded: 'r');
      expect(ids.forFormat(AdFormat.banner), 'b');
      expect(ids.forFormat(AdFormat.interstitial), 'i');
      expect(ids.forFormat(AdFormat.rewarded), 'r');
    });
  });

  group('parseTestDevices', () {
    test('empty string gives an empty list', () {
      expect(parseTestDevices(''), isEmpty);
    });
    test('splits on commas and trims spaces', () {
      expect(parseTestDevices(' a, b ,,c '), ['a', 'b', 'c']);
    });
    test('keeps single ids', () {
      expect(parseTestDevices('abc123'), ['abc123']);
    });
  });
}
