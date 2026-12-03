import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';

void main() {
  group('detectInstallPlatform', () {
    InstallPlatform detect(
      String userAgent, {
      String platform = '',
      int maxTouchPoints = 0,
    }) => detectInstallPlatform(
      userAgent: userAgent,
      platform: platform,
      maxTouchPoints: maxTouchPoints,
    );

    test('recognizes Chrome and Edge on desktop and Android as Chromium', () {
      expect(
        detect(
          'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36',
        ),
        InstallPlatform.chromium,
      );
      expect(
        detect(
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36 Edg/130.0.0.0',
        ),
        InstallPlatform.chromium,
      );
      expect(
        detect(
          'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Mobile Safari/537.36',
        ),
        InstallPlatform.chromium,
      );
    });

    test('treats every browser on iPhone and iPad as iOS', () {
      expect(
        detect(
          'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
        ),
        InstallPlatform.ios,
      );
      expect(
        detect(
          'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/130.0.0.0 Mobile/15E148 Safari/604.1',
        ),
        InstallPlatform.ios,
      );
    });

    test('recognizes an iPad that reports a desktop Mac', () {
      const macUserAgent =
          'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15';

      expect(
        detect(macUserAgent, platform: 'MacIntel', maxTouchPoints: 5),
        InstallPlatform.ios,
      );
      expect(
        detect(macUserAgent, platform: 'MacIntel'),
        InstallPlatform.unsupported,
      );
    });

    test('leaves Firefox and Safari on macOS unsupported', () {
      expect(
        detect(
          'Mozilla/5.0 (X11; Linux x86_64; rv:130.0) Gecko/20100101 Firefox/130.0',
        ),
        InstallPlatform.unsupported,
      );
      expect(detect(''), InstallPlatform.unsupported);
    });
  });

  group('resolveInstallAction', () {
    InstallAction resolve(
      InstallPlatform platform, {
      bool isInstalled = false,
      bool hasNativePrompt = false,
    }) => resolveInstallAction(
      platform: platform,
      isInstalled: isInstalled,
      hasNativePrompt: hasNativePrompt,
    );

    test('uses the native prompt on Chromium when it was captured', () {
      expect(
        resolve(InstallPlatform.chromium, hasNativePrompt: true),
        InstallAction.nativePrompt,
      );
    });

    test('falls back to manual steps on Chromium without a prompt', () {
      expect(resolve(InstallPlatform.chromium), InstallAction.chromiumSteps);
    });

    test('shows the share-sheet steps on iOS', () {
      expect(resolve(InstallPlatform.ios), InstallAction.iosSteps);
    });

    test('offers nothing on unsupported platforms', () {
      expect(resolve(InstallPlatform.unsupported), InstallAction.none);
      expect(
        resolve(InstallPlatform.unsupported, hasNativePrompt: true),
        InstallAction.none,
      );
    });

    test('offers nothing once the app is installed', () {
      for (final platform in InstallPlatform.values) {
        expect(
          resolve(platform, isInstalled: true, hasNativePrompt: true),
          InstallAction.none,
        );
      }
    });
  });
}
