import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:ventura/core/presentation/widgets/adaptive_image.dart';
import 'package:ventura/core/presentation/widgets/ventura_app_bar/ventura_app_bar.dart';
import 'package:ventura/core/services/toast_service.dart';
import 'package:ventura/core/services/user_service.dart';
import 'package:ventura/features/sales/domain/entities/product_entity.dart';
import 'package:ventura/features/sales/presentation/bloc/product_bloc.dart';
import 'package:ventura/features/sales/presentation/pages/edit_product.dart';
import 'package:ventura/features/sales/presentation/widgets/delete_product_modal.dart';
import 'package:ventura/init_dependencies.dart';

class ViewProduct extends StatefulWidget {
  const ViewProduct({super.key, required this.product});
  final Product product;

  @override
  State<ViewProduct> createState() => _ViewProductState();
}

class _ViewProductState extends State<ViewProduct> {
  late String _selectedImage;
  late final List<String> _galleryImages;

  static const List<String> _placeholderImages = [
    'assets/images/headphones.jpeg',
    'assets/images/shampoo.webp',
    'assets/images/macbook.webp',
    'assets/images/sneakers.jpg',
  ];

  @override
  void initState() {
    super.initState();

    final hasPrimary =
        widget.product.primaryImage != null &&
        widget.product.primaryImage!.isNotEmpty;
    final hasSupporting =
        widget.product.supportingImages != null &&
        widget.product.supportingImages!.isNotEmpty;

    if (hasPrimary) {
      _selectedImage = widget.product.primaryImage!;
    } else {
      final int index = widget.product.name.length % _placeholderImages.length;
      _selectedImage = _placeholderImages[index];
    }

    _galleryImages = [
      if (hasPrimary) widget.product.primaryImage!,
      if (hasSupporting) ...widget.product.supportingImages!,
      if (!hasSupporting) ..._placeholderImages,
    ];
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy  h:mm a').format(date);
  }

  void _navigateToEdit() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProduct(product: widget.product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;
    final isOutOfStock = product.availableQuantity == 0;

    return BlocProvider(
      create: (context) => serviceLocator<ProductBloc>(),
      child: BlocListener<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductDeleteSuccessState) {
            ToastService.showSuccess('Product deleted successfully');
            Navigator.of(context).pop(true);
          } else if (state is ProductErrorState) {
            ToastService.showError('Error: ${state.message}');
          }
        },
        child: Scaffold(
          backgroundColor: theme.colorScheme.surface,
          appBar: VenturaAppBar(
            title: product.name.length > 20
                ? '${product.name.substring(0, 20)}...'
                : product.name,
            actions: [
              IconButton(
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedPencilEdit02,
                  color: theme.appBarTheme.foregroundColor,
                  size: 24,
                ),
                onPressed: _navigateToEdit,
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageCard(context),
                _buildGalleryStrip(context),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildOverviewCard(context, product, isOutOfStock),
                      const SizedBox(height: 12),
                      _buildDetailsCard(context, product),
                      const SizedBox(height: 12),
                      _buildMetaCard(context, product),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: _buildFab(context, product),
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    BuildContext context,
    Product product,
    bool isOutOfStock,
  ) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Unit Price',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withAlpha(153),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'GHS ${product.price.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isOutOfStock
                        ? Colors.red.withAlpha(26)
                        : Colors.green.withAlpha(26),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isOutOfStock ? Colors.red : Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isOutOfStock
                            ? 'Out of Stock'
                            : '${product.availableQuantity} in stock',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isOutOfStock ? Colors.red : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(BuildContext context, Product product) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Details',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface.withAlpha(153),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              label: 'Description',
              value: product.description ?? 'No description provided',
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
            _buildDetailRow(
              context,
              label: 'Notes',
              value: product.notes ?? 'No notes provided',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaCard(BuildContext context, Product product) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'History',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface.withAlpha(153),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              label: 'Last Updated',
              value: _formatDate(product.updatedAt),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha(153),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(color: valueColor),
        ),
      ],
    );
  }

  Widget _buildFab(BuildContext context, Product product) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FloatingActionButton.small(
          heroTag: 'delete',
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          onPressed: () {
            DeleteProductModal.show(
              context: context,
              productName: product.name,
              onDelete: () {
                context.read<ProductBloc>().add(
                  ProductDeleteEvent(
                    productId: product.id,
                    businessId: UserService().user!.businessId,
                  ),
                );
              },
            );
          },
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedDelete02,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(height: 8),
        FloatingActionButton(
          heroTag: 'edit',
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          onPressed: _navigateToEdit,
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedPencilEdit02,
            color: theme.colorScheme.onPrimary,
            size: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      height: 260,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AdaptiveImage(
          path: _selectedImage,
          fit: BoxFit.contain,
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildGalleryStrip(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SizedBox(
        height: 72,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _galleryImages.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final path = _galleryImages[index];
            final isSelected = path == _selectedImage;
            return GestureDetector(
              onTap: () => setState(() => _selectedImage = path),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    width: 2,
                  ),
                  image: DecorationImage(
                    image: AdaptiveImage.provider(path),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
