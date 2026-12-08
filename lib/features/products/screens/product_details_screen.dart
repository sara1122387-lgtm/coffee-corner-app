import 'package:flutter/material.dart';

import 'package:coffee_corner_app/core/theme/app_colors.dart';

import '../models/product.dart';
import '../models/customized_product.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  ProductSize? _size;
  SugarLevel _sugar = SugarLevel.regular;
  final Set<ProductAddOn> _addOns = {};
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    if (widget.product.sizes.isNotEmpty) {
      _size = widget.product.sizes.first;
    }
  }

  CustomizedProduct get _current => CustomizedProduct(
        product: widget.product,
        size: _size,
        sugar: _sugar,
        addOns: _addOns.toList(),
        quantity: _quantity,
      );

  int get _total => _current.finalUnitPrice * _quantity;

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      appBar: AppBar(title: Text(p.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _BigImage(url: p.imageUrl),
          const SizedBox(height: 16),
          if (p.category != null && p.category!.isNotEmpty)
            Text(
              p.category!.toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            p.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (p.description != null && p.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              p.description!,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            '${p.price} IQD',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          if (p.sizes.isNotEmpty) ...[
            _sectionTitle('Size'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in p.sizes)
                  _OptionChip(
                    label: s.priceDelta == 0
                        ? s.name
                        : '${s.name} (+${s.priceDelta})',
                    selected: _size == s,
                    onTap: () => setState(() => _size = s),
                  ),
              ],
            ),
          ],
          _sectionTitle('Sugar'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final level in SugarLevel.values)
                _OptionChip(
                  label: CustomizedProduct(
                          product: p, sugar: level, addOns: const [])
                      .sugarLabel,
                  selected: _sugar == level,
                  onTap: () => setState(() => _sugar = level),
                ),
            ],
          ),
          if (p.addOns.isNotEmpty) ...[
            _sectionTitle('Add-ons'),
            for (final a in p.addOns)
              _AddOnTile(
                label: a.name,
                price: a.price,
                selected: _addOns.contains(a),
                onTap: () => setState(() {
                  if (!_addOns.remove(a)) _addOns.add(a);
                }),
              ),
          ],
          _sectionTitle('Quantity'),
          Row(
            children: [
              _QtyButton(
                icon: Icons.remove,
                onPressed:
                    _quantity > 1 ? () => setState(() => _quantity--) : null,
              ),
              SizedBox(
                width: 56,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Text(
                      '$_quantity',
                      key: ValueKey(_quantity),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              _QtyButton(
                icon: Icons.add,
                onPressed: () => setState(() => _quantity++),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () =>
                  Navigator.pop(context, _current.toCartItem()),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Text(
                  'Add to Cart — $_total IQD',
                  key: ValueKey(_total),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BigImage extends StatelessWidget {
  final String? url;
  const _BigImage({required this.url});

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: Icon(Icons.local_cafe, size: 64, color: AppColors.secondary),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 240,
        width: double.infinity,
        child: url == null
            ? placeholder
            : Image.network(
                url!,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : placeholder,
                errorBuilder: (_, __, ___) => placeholder,
              ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _AddOnTile extends StatelessWidget {
  final String label;
  final int price;
  final bool selected;
  final VoidCallback onTap;

  const _AddOnTile({
    required this.label,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.secondary : AppColors.divider,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              '+$price IQD',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 10),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                key: ValueKey(selected),
                size: 22,
                color: selected ? AppColors.success : AppColors.divider,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _QtyButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.divider),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? AppColors.primary : AppColors.divider,
        ),
      ),
    );
  }
}