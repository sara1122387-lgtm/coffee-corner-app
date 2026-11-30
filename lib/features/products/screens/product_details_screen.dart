import 'package:flutter/material.dart';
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
      );

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text(p.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${p.price} IQD',
              style: Theme.of(context).textTheme.titleLarge),
          if (p.sizes.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Size'),
            Wrap(spacing: 8, children: [
              for (final s in p.sizes)
                ChoiceChip(
                  label: Text('${s.name} (+${s.priceDelta})'),
                  selected: _size == s,
                  onSelected: (_) => setState(() => _size = s),
                ),
            ]),
          ],
          const SizedBox(height: 16),
          const Text('Sugar'),
          Wrap(spacing: 8, children: [
            for (final level in SugarLevel.values)
              ChoiceChip(
                label:Text(CustomizedProduct(product: p,sugar:s,add0ns:const[]).sugarLabel),
                selected: _sugar == level,
                onSelected: (_) => setState(() => _sugar = level),
              ),
          ]),
          if (p.addOns.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Add-ons'),
            for (final a in p.addOns)
              CheckboxListTile(
                title: Text('${a.name} (+${a.price})'),
                value: _addOns.contains(a),
                onChanged: (v) => setState(
                    () => v == true ? _addOns.add(a) : _addOns.remove(a)),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context, _current.toCartItem()),
            child: Text('Add to cart — ${_current.finalUnitPrice} IQD'),
          ),
        ),
      ),
    );
  }
}