import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:das_app/app/core/values/app_colors.dart';

class ProvidersView extends GetView {
  const ProvidersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Providers'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Get.snackbar('Search', 'Search functionality coming soon');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Categories section
            Text(
              'Categories',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            SizedBox(
              height: 100.h,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildCategoryCard('Medical', Icons.medical_services),
                  _buildCategoryCard('Salon', Icons.cut),
                  _buildCategoryCard('Fitness', Icons.fitness_center),
                  _buildCategoryCard('Spa', Icons.spa),
                  _buildCategoryCard('Other', Icons.more_horiz),
                ],
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Popular providers section
            Text(
              'Popular Providers',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) {
                return _buildProviderCard(
                  name: 'Provider ${index + 1}',
                  category: _getRandomCategory(),
                  rating: 4.5,
                );
              },
            ),
            
            SizedBox(height: 24.h),
            
            // Nearby providers section
            Text(
              'Nearby Providers',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) {
                return _buildProviderCard(
                  name: 'Local Provider ${index + 1}',
                  category: _getRandomCategory(),
                  rating: 4.0 + (index * 0.2),
                  distance: '${index + 1}.${index * 3} km',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCategoryCard(String title, IconData icon) {
    return Card(
      margin: EdgeInsets.only(right: 12.w),
      child: InkWell(
        onTap: () {
          Get.snackbar('Category', '$title category selected');
        },
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: 100.w,
          padding: EdgeInsets.all(12.r),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32.sp, color: AppColors.primary),
              SizedBox(height: 8.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildProviderCard({
    required String name,
    required String category,
    required double rating,
    String? distance,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: () {
          Get.snackbar('Provider', '$name selected');
        },
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24.r,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(
                  name.substring(0, 1),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      category,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.star, size: 16.sp, color: Colors.amber),
                        SizedBox(width: 4.w),
                        Text(
                          rating.toString(),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (distance != null) ...[
                          SizedBox(width: 16.w),
                          Icon(Icons.location_on, size: 16.sp, color: AppColors.primary),
                          SizedBox(width: 4.w),
                          Text(
                            distance,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.textLight),
            ],
          ),
        ),
      ),
    );
  }
  
  String _getRandomCategory() {
    final categories = ['Medical', 'Salon', 'Fitness', 'Spa', 'Other'];
    return categories[DateTime.now().millisecond % categories.length];
  }
} 