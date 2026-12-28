/// Links handed to other apps: WhatsApp, UPI and maps.
library;

/// A 10-digit Indian number gets the 91 prefix.
String _international(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  return digits.length == 10 ? '91$digits' : digits;
}

/// Without [phone], WhatsApp asks which chat or group to send to.
Uri whatsAppUri(String message, {String? phone}) => Uri.parse(
  'https://wa.me/${phone == null ? '' : _international(phone)}'
  '?text=${Uri.encodeComponent(message)}',
);

/// `upi://pay` link understood by UPI apps.
Uri upiPayUri({
  required String upiId,
  required String payeeName,
  required int amountPaise,
  required String note,
  required String reference,
}) {
  final query = {
    'pa': upiId,
    'pn': payeeName,
    'am': (amountPaise / 100).toStringAsFixed(2),
    'cu': 'INR',
    'tn': note,
    'tr': reference,
  }.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
  return Uri.parse('upi://pay?$query');
}

/// The pasted map link if it is a web link, else a map search for [place].
Uri directionsUri({required String mapLink, required String place}) {
  final link = Uri.tryParse(mapLink.trim());
  if (link != null && (link.scheme == 'https' || link.scheme == 'http')) {
    return link;
  }
  return Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(place)}',
  );
}
