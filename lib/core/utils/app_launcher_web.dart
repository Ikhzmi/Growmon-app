import 'dart:html' as html;

/// Membuka aplikasi Android/iOS native dari browser web menggunakan Android Intent URL / Custom Scheme
void launchNativeAppFromWeb([String path = '']) {
  try {
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    final isAndroid = userAgent.contains('android');
    final isIOS =
        userAgent.contains('iphone') ||
        userAgent.contains('ipad') ||
        userAgent.contains('ipod');

    final hostPath = path.isEmpty ? '' : path;

    if (isAndroid) {
      // 1. Android Intent URI resmi untuk Chrome / modern Android browser
      // Jika path kosong, Android akan me-resume aplikasi ke halaman aktif terakhir tanpa force routing
      final intentUrl =
          'intent://$hostPath#Intent;scheme=growmon;package=com.growmon.app;action=android.intent.action.VIEW;category=android.intent.category.BROWSABLE;end';

      try {
        final anchor = html.AnchorElement(href: intentUrl);
        html.document.body?.append(anchor);
        anchor.click();
        anchor.remove();
      } catch (_) {
        html.window.location.href = intentUrl;
      }

      // 2. Direct scheme fallback untuk browser Android alternatif
      Future.delayed(const Duration(milliseconds: 250), () {
        try {
          html.window.location.href = 'growmon://$hostPath';
        } catch (_) {}
      });
    } else if (isIOS) {
      // iOS Custom Scheme
      html.window.location.href = 'growmon://$hostPath';
    } else {
      // Browser Desktop / Laptop: coba scheme, fallback ke login web
      html.window.location.href = 'growmon://$hostPath';
      Future.delayed(const Duration(seconds: 1), () {
        html.window.location.href = '/login';
      });
    }
  } catch (e) {
    html.window.location.href = 'growmon://$path';
  }
}
