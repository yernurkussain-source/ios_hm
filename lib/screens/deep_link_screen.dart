import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../models/product.dart';
import '../providers/shop_state.dart';
import '../services/product_api.dart';
import '../widgets/empty_state.dart';
import 'product_detail_screen.dart';

/// Bonus: narxoz://store/product/{id}.
///
/// Android/iOS hand the link's path ("/product/101") to Flutter as a route
/// name; [deepLinkRoute] turns it into a screen. Anything else → null.
Route<void>? deepLinkRoute(RouteSettings settings, {ProductApi? api}) {
  final id = productIdFromLink(settings.name);
  if (id == null) return null;
  return MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => DeepLinkScreen(productId: id, api: api),
  );
}

/// "/product/101" or "narxoz://store/product/101" → 101.
int? productIdFromLink(String? link) {
  if (link == null) return null;
  final segments = Uri.tryParse(link)?.pathSegments ?? const [];
  if (segments.length != 2 || segments.first != 'product') return null;
  return int.tryParse(segments.last);
}

class DeepLinkScreen extends StatefulWidget {
  final int productId;
  final ProductApi? api;

  const DeepLinkScreen({super.key, required this.productId, this.api});

  @override
  State<DeepLinkScreen> createState() => _DeepLinkScreenState();
}

class _DeepLinkScreenState extends State<DeepLinkScreen> {
  late Future<Product> product = _load();

  /// Local catalog first; otherwise it is a Cloud product: fetch it.
  Future<Product> _load() async {
    final local = allProducts.where((p) => p.id == widget.productId);
    if (local.isNotEmpty) return local.first;
    final fetched = await (widget.api ?? ProductApi()).fetchProduct(
      widget.productId,
    );
    registerProducts([fetched]); // so the cart can find it
    return fetched;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product>(
      future: product,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ProductDetailScreen(
            product: snapshot.requireData,
            shop: context.read<ShopState>(),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Opening link…')),
          body: snapshot.hasError
              ? EmptyState(
                  icon: Icons.link_off_rounded,
                  title: 'Could not open this product',
                  subtitle: snapshot.error is ApiException
                      ? '${snapshot.error}'
                      : 'Please try again.',
                  actionLabel: 'Retry',
                  onAction: () => setState(() => product = _load()),
                )
              : const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
