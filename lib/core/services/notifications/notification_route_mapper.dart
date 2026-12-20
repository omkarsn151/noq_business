/// Turns the server's notification `route` into a route this app has.
///
/// | Server                    | App                 |
/// |---------------------------|---------------------|
/// | `/bookings/{bookingId}`   | `/bookings/{id}`    |
/// | `/reviews/{bookingId}`    | `/ratings`          |
/// | `/business/review-status` | `/review-status`    |
/// | `/dashboard`              | `/dashboard`        |
/// | anything else             | `/notifications`    |
///
/// `entity_type == 'booking'` + `entity_id` is used when `route` gives nothing usable.
/// Never throws: an app shipped today will meet routes added next year.
library;

const kNotificationsFallbackRoute = '/notifications';

/// Bottom-nav tabs of the main shell.
const _shellTabRoutes = {'/dashboard', '/bookings', '/walkin', '/stats', '/settings'};

String mapNotificationRoute({String? route, String? entityType, String? entityId}) {
  try {
    // A path, not a URL: split it directly (Uri.parse would read "//bookings" as a host).
    final path = (route ?? '').split(RegExp('[?#]')).first;
    final segments = path.split('/').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

    if (segments.length == 2 && segments.first == 'bookings') {
      return '/bookings/${Uri.encodeComponent(segments.last)}';
    }
    if (segments.isNotEmpty && segments.first == 'reviews') return '/ratings';
    if (segments.length == 2 && segments[0] == 'business' && segments[1] == 'review-status') {
      return '/review-status';
    }
    if (segments.length == 1 && segments.first == 'dashboard') return '/dashboard';

    final id = entityId?.trim() ?? '';
    if (entityType == 'booking' && id.isNotEmpty) {
      return '/bookings/${Uri.encodeComponent(id)}';
    }
  } catch (_) {
    // Fall through to the safe landing place.
  }
  return kNotificationsFallbackRoute;
}

/// Bottom-nav tabs: switched to with `go`, never stacked with `push`.
bool isShellTabRoute(String path) => _shellTabRoutes.contains(path);
