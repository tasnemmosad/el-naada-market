
import 'package:el_nada_market/features/products/domian/entities/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';

import '../manager/products_cubit.dart';
import '../manager/products_state.dart';

class EditProductPriceDialog extends StatefulWidget {
  final Product product;

  const EditProductPriceDialog({
    super.key,
    required this.product,
  });

  static Future<void> show(
    BuildContext context,
    Product product,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) {
        return EditProductPriceDialog(
          product: product,
        );
      },
    );
  }

  @override
  State<EditProductPriceDialog> createState() =>
      _EditProductPriceDialogState();
}

class _EditProductPriceDialogState
    extends State<EditProductPriceDialog> {
  late final TextEditingController _priceController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _priceController = TextEditingController(
      text: widget.product.unitPrice.toString(),
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final price = double.tryParse(
      _priceController.text.trim(),
    );

    if (price == null ||
        !price.isFinite ||
        price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أدخلي سعرًا صحيحًا'),
        ),
      );
      return;
    }

    final cubit = context.read<ProductsCubit>();
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _isSaving = true;
    });

    await cubit.addProductPrice(
      productId: widget.product.id,
      unitPrice: price,
    );

    if (!mounted) return;

    final state = cubit.state;

    if (state is ProductsActionSuccess) {
      Navigator.of(context).pop();

      messenger.showSnackBar(
        SnackBar(
          content: Text(state.message),
        ),
      );
    } else if (state is ProductsError) {
      setState(() {
        _isSaving = false;
      });

      messenger.showSnackBar(
        SnackBar(
          content: Text(state.message),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(
          'تغيير سعر ${widget.product.nameAr}',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'السعر الحالي: '
              '${widget.product.unitPrice} جنيه',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _priceController,
              enabled: !_isSaving,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'السعر الجديد',
                suffixText: 'جنيه',
                border: OutlineInputBorder(),
              ),
            ),
            if (_isSaving) ...[
              const SizedBox(height: 16),
              const Center(
                child: CircularProgressIndicator(),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isSaving
                ? null
                : () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: _isSaving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('حفظ السعر'),
          ),
        ],
      ),
    );
  }
}
