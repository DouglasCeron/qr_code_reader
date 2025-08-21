import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../blocs/product/product_bloc.dart';
import '../blocs/product/product_state.dart';
import '../presenters/product_details_presenter.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String barcode;

  const ProductDetailsScreen({
    super.key,
    required this.barcode,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    implements ProductDetailsView {
  late ProductDetailsPresenter _presenter;
  bool _isLoading = false;
  Product? _currentProduct;

  @override
  void initState() {
    super.initState();
    _presenter = ProductDetailsPresenter(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _presenter.init(context);
    // Check if product is already loaded, if not fetch it
    final currentState = context.read<ProductBloc>().state;
    if (currentState is! ProductLoaded) {
      _presenter.fetchProductInfo(widget.barcode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_currentProduct != null)
            IconButton(
              onPressed: () => _presenter.saveProduct(_currentProduct!),
              icon: const Icon(Icons.bookmark_add),
              tooltip: 'Save Product',
            ),
        ],
      ),
      body: BlocListener<ProductBloc, ProductState>(
        listener: (context, state) {
          _presenter.handleProductState(state);
        },
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading product information...'),
          ],
        ),
      );
    }

    if (_currentProduct == null) {
      return _buildEmptyState();
    }

    return _buildProductDetails(_currentProduct!);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.qr_code_scanner,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Barcode: ${widget.barcode}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'No product information available',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _presenter.fetchProductInfo(widget.barcode),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductDetails(Product product) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          if (product.imageUrl != null) ...[
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  product.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 64,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Product Information Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Product Information',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Name', product.name),
                  _buildInfoRow('Brand', product.brand),
                  _buildInfoRow('Barcode', product.barcode),
                  if (product.category != null)
                    _buildInfoRow('Category', product.category!),
                  if (product.price != null)
                    _buildInfoRow(
                      'Price',
                      '${product.currency ?? ''} ${product.price!.toStringAsFixed(2)}',
                    ),
                ],
              ),
            ),
          ),

          // Description Card
          if (product.description != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      product.description!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Additional Information Card
          if (product.additionalInfo != null &&
              product.additionalInfo!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Additional Information',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    ...product.additionalInfo!.entries
                        .where((entry) => 
                            entry.key != 'raw_data' && 
                            entry.value != null &&
                            entry.value.toString().isNotEmpty)
                        .map((entry) => _buildInfoRow(
                              _formatKey(entry.key),
                              entry.value.toString(),
                            )),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan Another'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _shareProduct(product),
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  String _formatKey(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isNotEmpty 
            ? word[0].toUpperCase() + word.substring(1).toLowerCase()
            : '')
        .join(' ');
  }

  void _shareProduct(Product product) {
    final text = '''
Product Information:
Name: ${product.name}
Brand: ${product.brand}
Barcode: ${product.barcode}
${product.description != null ? 'Description: ${product.description}' : ''}
''';
    
    // Here you could implement sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Share feature: $text'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void showLoading() {
    setState(() {
      _isLoading = true;
    });
  }

  @override
  void hideLoading() {
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void showProduct(Product product) {
    setState(() {
      _currentProduct = product;
    });
  }

  @override
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        action: SnackBarAction(
          label: 'Retry',
          onPressed: () => _presenter.fetchProductInfo(widget.barcode),
        ),
      ),
    );
  }

  @override
  void showProductSaved() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Product saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
