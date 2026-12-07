
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ProductFormFields extends StatelessWidget {
  final TextEditingController nameArController;
  final TextEditingController nameEnController;
  final TextEditingController unitPoController;
  final TextEditingController unitSoController;
  final TextEditingController priceController;

  final String category;
  final bool inStock;

  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<bool> onStockChanged;

  const ProductFormFields({
    super.key,
    required this.nameArController,
    required this.nameEnController,
    required this.unitPoController,
    required this.unitSoController,
    required this.priceController,
    required this.category,
    required this.inStock,
    required this.onCategoryChanged,
    required this.onStockChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('بيانات المنتج'),

        _field(
          controller: nameArController,
          label: 'اسم المنتج بالعربي',
          maxLength: 100,
          validator: (v) => _required(
            v,
            'اسم المنتج بالعربي',
          ),
        ),

        _field(
          controller: nameEnController,
          label: 'اسم المنتج بالإنجليزي',
          maxLength: 100,
          validator: (v) => _required(
            v,
            'اسم المنتج بالإنجليزي',
          ),
        ),

        const SizedBox(height: 10),

        _sectionTitle('تصنيف المنتج'),

        DropdownButtonFormField<String>(
          value: category,
          decoration: _decoration('القسم'),
          items: const [
            DropdownMenuItem(
              value: 'fruit',
              child: Text('فاكهة'),
            ),
            DropdownMenuItem(
              value: 'vegetable',
              child: Text('خضار'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              onCategoryChanged(value);
            }
          },
        ),

        const SizedBox(height: 20),

        _sectionTitle('وحدات القياس'),

        _field(
          controller: unitPoController,
          label: 'وحدة الشراء',
          maxLength: 10,
          validator: (v) => _required(
            v,
            'وحدة الشراء',
          ),
        ),

        _field(
          controller: unitSoController,
          label: 'وحدة البيع',
          maxLength: 10,
          validator: (v) => _required(
            v,
            'وحدة البيع',
          ),
        ),

        const SizedBox(height: 10),

        _sectionTitle('السعر'),

        _field(
          controller: priceController,
          label: 'سعر الوحدة بالجنيه',
          keyboardType:
              const TextInputType.numberWithOptions(
            decimal: true,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'يرجى إدخال السعر';
            }

            final price = double.tryParse(
              value.trim(),
            );

            if (price == null ||
                !price.isFinite ||
                price <= 0) {
              return 'السعر غير صحيح';
            }

            return null;
          },
        ),

        const SizedBox(height: 10),

        _sectionTitle('حالة المنتج'),

        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: SwitchListTile(
            value: inStock,
            activeColor: AppColors.primaryGreen,
            title: const Text(
              'المنتج متاح للبيع',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              inStock
                  ? 'سيظهر المنتج للعملاء'
                  : 'لن يظهر المنتج للعملاء',
            ),
            onChanged: onStockChanged,
          ),
        ),
      ],
    );
  }

  String? _required(
    String? value,
    String field,
  ) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $field';
    }

    return null;
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
        top: 8,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int? maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        validator: validator,
        decoration: _decoration(label).copyWith(
          counterText: '',
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.primaryGreen,
          width: 1.5,
        ),
      ),
    );
  }
}
