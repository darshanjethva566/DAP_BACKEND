import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:das_app/app/core/values/app_colors.dart';

class AnalyticsView extends GetView {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              Get.snackbar('Calendar', 'Calendar filter coming soon');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            Row(
              children: [
                _buildSummaryCard(
                  'Total Appointments',
                  '45',
                  Icons.calendar_month,
                  AppColors.primary,
                ),
                SizedBox(width: 16.w),
                _buildSummaryCard(
                  'Revenue',
                  '\$3,250',
                  Icons.attach_money,
                  AppColors.success,
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                _buildSummaryCard(
                  'New Clients',
                  '12',
                  Icons.person_add,
                  AppColors.accent,
                ),
                SizedBox(width: 16.w),
                _buildSummaryCard(
                  'Avg. Rating',
                  '4.7',
                  Icons.star,
                  Colors.amber,
                ),
              ],
            ),
            
            SizedBox(height: 24.h),
            
            // Chart section (placeholder)
            Text(
              'Monthly Overview',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            Card(
              child: Container(
                height: 200.h,
                width: double.infinity,
                padding: EdgeInsets.all(16.r),
                child: Center(
                  child: Text(
                    'Charts coming soon',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Recent activity section
            Text(
              'Recent Activity',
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
              itemCount: 5,
              itemBuilder: (context, index) {
                return _buildActivityItem(
                  title: 'Appointment #${10045 + index}',
                  subtitle: 'Client: John Doe',
                  amount: '\$${70 + (index * 5)}',
                  time: '${index + 1} days ago',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(icon, size: 20.sp, color: color),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildActivityItem({
    required String title,
    required String subtitle,
    required String amount,
    required String time,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.h),
            Text(subtitle),
            SizedBox(height: 4.h),
            Text(
              time,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
        trailing: Text(
          amount,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.success,
          ),
        ),
      ),
    );
  }
} 