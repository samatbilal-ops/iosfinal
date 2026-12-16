/// Deep links of the app:
///   narxoz://store/product/12   (full link, Android/iOS intent)
///   /product/12  or  /store/product/12   (route name, also works on Web)
///
/// Returns the product id or null if [link] is not a product link.
int? parseProductId(String link) {
  final text = link.trim();
  if (text.isEmpty) return null;

  String path;
  if (text.contains('://')) {
    final uri = Uri.tryParse(text);
    if (uri == null || uri.scheme != 'narxoz') return null;
    // narxoz://store/product/12 -> host "store" + path "/product/12"
    path = '/${uri.host}${uri.path}';
  } else {
    path = text.startsWith('/') ? text : '/$text';
  }

  final match = RegExp(r'^/(?:store/)?product/(\d+)/?$').firstMatch(path);
  if (match == null) return null;
  return int.tryParse(match.group(1)!);
}
