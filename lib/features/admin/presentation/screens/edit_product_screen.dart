import 'dart:io';

import 'package:el_nada_market/features/products/domian/entities/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:el_nada_market/core/theme/app_colors.dart';

import 'package:el_nada_market/features/products/presentation/manager/products_cubit.dart';
import 'package:el_nada_market/features/products/presentation/manager/products_state.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameArController;
  late final TextEditingController _nameEnController;
  late final TextEditingController _unitPoController;
  late final TextEditingController _unitSoController;

  XFile? _selectedImage;

  late String _category;
  late bool _inStock;

  String? _photoUrl;

  bool _isSaving = false;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _nameArController = TextEditingController(text: product.nameAr);

    _nameEnController = TextEditingController(text: product.nameEn);

    _unitPoController = TextEditingController(text: product.unitOfMsrPo);

    _unitSoController = TextEditingController(text: product.unitOfMsrSo);

    _category = product.category;
    _inStock = product.inStock;
    _photoUrl = product.imageUrl;
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _unitPoController.dispose();
    _unitSoController.dispose();

    super.dispose();
  }

  // =================================
  // PICK IMAGE
  // =================================

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      if (mounted) {
        _showMessage('تعذر اختيار الصورة: $e');
      }
    }
  }

  // =================================
  // IMAGE OPTIONS
  // =================================

  void _showImageOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('فتح الكاميرا'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('اختيار من المعرض'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // =================================
  // SAVE PRODUCT
  // =================================

  Future<void> _save() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final cubit = context.read<ProductsCubit>();

    setState(() {
      _isSaving = true;
    });

    try {
      // UPLOAD NEW IMAGE IF SELECTED

      if (_selectedImage != null) {
        setState(() {
          _isUploading = true;
        });

        final uploadedUrl = await cubit.uploadProductImage(
          _selectedImage!.path,
        );

        if (!mounted) return;

        _photoUrl = uploadedUrl;

        setState(() {
          _isUploading = false;
        });
      }

      // UPDATE PRODUCT

      await cubit.updateProduct(
        productId: widget.product.id,
        nameEn: _nameEnController.text.trim(),
        nameAr: _nameArController.text.trim(),
        category: _category,
        unitOfMsrPo: _unitPoController.text.trim(),
        unitOfMsrSo: _unitSoController.text.trim(),
        photoUrl: _photoUrl,
        inStock: _inStock,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
        _isUploading = false;
      });

      _showMessage('حدث خطأ أثناء تعديل المنتج: $e');
    }
  }

  // =================================
  // SHOW MESSAGE
  // =================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // =================================
  // BUILD
  // =================================

  @override
  Widget build(BuildContext context) {
    final categories = <String>[
      'fruit',
      'vegetable',
      if (_category != 'fruit' && _category != 'vegetable') _category,
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocListener<ProductsCubit, ProductsState>(
        listener: (context, state) {
          if (state is ProductsActionSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));

            Navigator.pop(context, true);
          } else if (state is ProductsError) {
            setState(() {
              _isSaving = false;
              _isUploading = false;
            });

            _showMessage(state.message);
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,

          // APP BAR
          appBar: AppBar(
            title: const Text(
              'تعديل المنتج',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: AppColors.background,
          ),

          // BODY
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _sectionTitle('صورة المنتج'),

                _imageWidget(),

                const SizedBox(height: 20),

                _sectionTitle('بيانات المنتج'),

                _field(
                  controller: _nameArController,
                  label: 'اسم المنتج بالعربي',
                  maxLength: 100,
                ),

                _field(
                  controller: _nameEnController,
                  label: 'اسم المنتج بالإنجليزي',
                  maxLength: 100,
                ),

                const SizedBox(height: 12),

                _sectionTitle('القسم'),

                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: _decoration('القسم'),
                  items: categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(
                        category == 'fruit'
                            ? 'فاكهة'
                            : category == 'vegetable'
                            ? 'خضار'
                            : category,
                      ),
                    );
                  }).toList(),
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() {
                              _category = value;
                            });
                          }
                        },
                ),

                const SizedBox(height: 20),

                _sectionTitle('وحدات القياس'),

                _field(
                  controller: _unitPoController,
                  label: 'وحدة الشراء',
                  maxLength: 10,
                ),

                _field(
                  controller: _unitSoController,
                  label: 'وحدة البيع',
                  maxLength: 10,
                ),

                const SizedBox(height: 12),

                _sectionTitle('حالة المنتج'),

                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SwitchListTile(
                    value: _inStock,
                    activeColor: AppColors.primaryGreen,
                    title: const Text(
                      'متاح للبيع',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      _inStock
                          ? 'المنتج متاح للعملاء'
                          : 'المنتج غير متاح للعملاء',
                    ),
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() {
                              _inStock = value;
                            });
                          },
                  ),
                ),

                const SizedBox(height: 25),

                // SAVE BUTTON
                SizedBox(
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.border,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _isUploading
                          ? 'جاري رفع الصورة...'
                          : _isSaving
                          ? 'جاري الحفظ...'
                          : 'حفظ التعديلات',
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =================================
  // IMAGE WIDGET
  // =================================

  Widget _imageWidget() {
    return Column(
      children: [
        GestureDetector(
          onTap: _isSaving ? null : _showImageOptions,
          child: Container(
            height: 190,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _selectedImage != null
                  ? Image.file(File(_selectedImage!.path), fit: BoxFit.cover)
                  : _photoUrl != null && _photoUrl!.isNotEmpty
                  ? Image.network(
                      _photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return _placeholder();
                      },
                    )
                  : _placeholder(),
            ),
          ),
        ),

        TextButton.icon(
          onPressed: _isSaving ? null : _showImageOptions,
          icon: const Icon(Icons.camera_alt_outlined),
          label: const Text('تغيير صورة المنتج'),
        ),
      ],
    );
  }

  // =================================
  // IMAGE PLACEHOLDER
  // =================================

  Widget _placeholder() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_a_photo_outlined,
            size: 45,
            color: AppColors.primaryGreen,
          ),
          SizedBox(height: 8),
          Text('اختاري صورة المنتج'),
        ],
      ),
    );
  }

  // =================================
  // SECTION TITLE
  // =================================

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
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

  // =================================
  // INPUT DECORATION
  // =================================

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryGreen, width: 1.5),
      ),
    );
  }

  // =================================
  // TEXT FIELD
  // =================================

  Widget _field({
    required TextEditingController controller,
    required String label,
    required int maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        enabled: !_isSaving,
        maxLength: maxLength,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'يرجى إدخال $label';
          }

          return null;
        },
        decoration: _decoration(label).copyWith(counterText: ''),
      ),
    );
  }
}
