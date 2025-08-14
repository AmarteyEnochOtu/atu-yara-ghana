import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 12.w),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF4CAF50)
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isSelected 
                  ? const Color(0xFF4CAF50)
                  : Colors.grey.shade300,
              width: 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isSelected) ...[
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: FaIcon(
                    _getCategoryIcon(label),
                    color: const Color(0xFF4CAF50),
                    size: 10.w,
                  ),
                ),
                SizedBox(width: 6.w),
              ],
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: isSelected 
                      ? Colors.white 
                      : Colors.grey.shade700,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13.sp,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'all products':
      case 'all':
        return FontAwesomeIcons.layerGroup;
      case 'vegetables':
        return FontAwesomeIcons.carrot;
      case 'fruits':
        return FontAwesomeIcons.apple;
      case 'dairy':
        return FontAwesomeIcons.cow;
      case 'grains':
        return FontAwesomeIcons.seedling;
      case 'meat':
        return FontAwesomeIcons.drumstickBite;
      case 'organic':
        return FontAwesomeIcons.leaf;
      default:
        return FontAwesomeIcons.seedling;
    }
  }
}