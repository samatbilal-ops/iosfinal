import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_api.dart';
import '../widgets/error_view.dart';
import 'product_detail_screen.dart';

enum _State { loading, success, error }

/// Target of the deep link `narxoz://store/product/<id>`.
/// Loads ONE product from the REST API (spinner -> detail | error + retry).
class DeepLinkProductScreen extends StatefulWidget {
  final int productId;
  final ProductApi? api; // injectable for tests

  const DeepLinkProductScreen({super.key, required this.productId, this.api});

  @override
  State<DeepLinkProductScreen> createState() => _DeepLinkProductScreenState();
}

class _DeepLinkProductScreenState extends State<DeepLinkProductScreen> {
  late final ProductApi _api = widget.api ?? ProductApi();

  _State _state = _State.loading;
  Product? _product;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _state = _State.loading;
      _error = null;
    });
    try {
      final product = await _api.fetchProduct(widget.productId);
      if (!mounted) return;
      setState(() {
        _product = product;
        _state = _State.success;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _state = _State.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    if (_state == _State.success && product != null) {
      return ProductDetailScreen(product: product);
    }

    return Scaffold(
      appBar: AppBar(title: Text('Product #${widget.productId}')),
      body: _state == _State.loading
          ? const Center(child: CircularProgressIndicator())
          : ErrorView(
              message: _error?.message ?? 'Unknown error',
              offline: _error?.isOffline ?? false,
              onRetry: _load,
            ),
    );
  }
}
