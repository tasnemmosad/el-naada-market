import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../manager/products_cubit.dart';
import '../manager/products_state.dart';
import '../widgets/product_form_fields.dart';
import '../widgets/product_image_picker.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameArController = TextEditingController();
  final _nameEnController = TextEditingController();
  final _unitPoController = TextEditingController(text: 'Carton');
  final _unitSoController = TextEditingController(text: 'Kg');
  final _priceController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  XFile? _selectedImage;

  String _category = 'fruit';

  bool _inStock = true;
  bool _isUploadingImage = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _unitPoController.dispose();
    _unitSoController.dispose();
    _priceController.dispose();

    super.dispose();
  }

  // PICK IMAGE
  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(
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

  // IMAGE OPTIONS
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

  // SAVE PRODUCT
  Future<void> _saveProduct() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final price = double.tryParse(_priceController.text.trim());

    if (price == null || !price.isFinite || price <= 0) {
      _showMessage('يرجى إدخال سعر صحيح');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
    });

    try {
      String? uploadedPhotoUrl;

      // UPLOAD IMAGE
      if (_selectedImage != null) {
        setState(() {
          _isUploadingImage = true;
        });

        uploadedPhotoUrl = await context
            .read<ProductsCubit>()
            .uploadProductImage(_selectedImage!.path);

        if (!mounted) return;

        setState(() {
          _isUploadingImage = false;
        });
      }

      // ADD PRODUCT
      await context.read<ProductsCubit>().addProduct(
        nameEn: _nameEnController.text.trim(),
        nameAr: _nameArController.text.trim(),
        category: _category,
        unitOfMsrPo: _unitPoController.text.trim(),
        unitOfMsrSo: _unitSoController.text.trim(),
        photoUrl: uploadedPhotoUrl,
        inStock: _inStock,
        unitPrice: price,
      );
    } catch (e) {
      if (mounted) {
        _showMessage('حدث خطأ أثناء الحفظ: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isUploadingImage = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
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
            _showMessage(state.message);
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text(
              'إضافة منتج جديد',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: AppColors.background,
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 12, top: 8),
                  child: Text(
                    'صورة المنتج',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

                ProductImagePicker(
                  selectedImage: _selectedImage,
                  onTap: _showImageOptions,
                  onRemove: () {
                    setState(() {
                      _selectedImage = null;
                    });
                  },
                  isUploading: _isUploadingImage,
                ),

                const SizedBox(height: 20),

                ProductFormFields(
                  nameArController: _nameArController,
                  nameEnController: _nameEnController,
                  unitPoController: _unitPoController,
                  unitSoController: _unitSoController,
                  priceController: _priceController,
                  category: _category,
                  inStock: _inStock,
                  onCategoryChanged: (value) {
                    setState(() {
                      _category = value;
                    });
                  },
                  onStockChanged: (value) {
                    setState(() {
                      _inStock = value;
                    });
                  },
                ),

                const SizedBox(height: 24),

                BlocBuilder<ProductsCubit, ProductsState>(
                  builder: (context, state) {
                    final isLoading =
                        _isSubmitting || state is ProductsActionLoading;

                    return SizedBox(
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : _saveProduct,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.border,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: isLoading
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
                          _isUploadingImage
                              ? 'جاري رفع الصورة...'
                              : isLoading
                              ? 'جاري الحفظ...'
                              : 'حفظ المنتج',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
