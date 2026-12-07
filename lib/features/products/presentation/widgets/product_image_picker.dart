
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';

class ProductImagePicker extends StatelessWidget {
  final XFile? selectedImage;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final bool isUploading;

  const ProductImagePicker({
    super.key,
    required this.selectedImage,
    required this.onTap,
    required this.onRemove,
    this.isUploading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: isUploading ? null : onTap,
          child: Container(
            width: double.infinity,
            height: 190,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: selectedImage == null
                ? const Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 45,
                        color: AppColors.primaryGreen,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'اضغطي لاختيار صورة المنتج',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'الكاميرا أو المعرض',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(selectedImage!.path),
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
        ),
        if (selectedImage != null)
          Row(
            children: [
              TextButton.icon(
                onPressed: isUploading ? null : onTap,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('تغيير الصورة'),
              ),
              TextButton.icon(
                onPressed: isUploading ? null : onRemove,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                label: const Text(
                  'حذف',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        if (isUploading)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }
}
