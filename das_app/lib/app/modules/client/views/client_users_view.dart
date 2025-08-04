import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:das_app/app/data/models/user_model.dart';
import 'package:das_app/app/modules/client/controllers/client_users_controller.dart';
import 'package:das_app/app/routes/app_pages.dart';
import 'package:das_app/app/modules/client/views/user_detail_view.dart';

class ClientUsersView extends GetView<ClientUsersController> {
  const ClientUsersView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchUsers,
            tooltip: 'Refresh users list',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.all(16.r),
            child: TextField(
              controller: controller.searchController,
              decoration: InputDecoration(
                hintText: 'Search users...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 0.h),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
          ),
          
          // Users list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (controller.filteredUsers.isEmpty) {
                return _buildEmptyState();
              }
              
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                itemCount: controller.filteredUsers.length,
                itemBuilder: (context, index) {
                  final user = controller.filteredUsers[index];
                  return _buildUserCard(user);
                },
              );
            }),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_alt_outlined,
            size: 80.r,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: 16.h),
          Text(
            'No users found',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Users of your business will appear here',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 16.h),
          Obx(() => controller.searchQuery.value.isNotEmpty
            ? ElevatedButton.icon(
                onPressed: () => controller.searchController.clear(),
                icon: const Icon(Icons.close),
                label: const Text('Clear Search'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                ),
              )
            : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildUserCard(UserModel user) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(16.r),
        leading: CircleAvatar(
          child: Text(
            user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          radius: 25.r,
        ),
        title: Text(
          user.name,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.h),
            Row(
              children: [
                Icon(Icons.email, size: 14.sp, color: Colors.grey),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    user.email,
                    style: TextStyle(fontSize: 14.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (user.phone != null && user.phone!.isNotEmpty) ...[
              SizedBox(height: 4.h),
              Row(
                children: [
                  Icon(Icons.phone, size: 14.sp, color: Colors.grey),
                  SizedBox(width: 4.w),
                  Text(
                    user.phone!,
                    style: TextStyle(fontSize: 14.sp),
                  ),
                ],
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.visibility),
              tooltip: 'View profile',
              onPressed: () => _navigateToUserDetail(user),
            ),
            IconButton(
              icon: const Icon(Icons.calendar_month),
              tooltip: 'View appointments',
              onPressed: () {
                Get.toNamed(
                  Routes.USER_APPOINTMENTS,
                  arguments: {
                    'userId': user.id,
                    'userName': user.name
                  }
                );
              },
            ),
          ],
        ),
        onTap: () => _navigateToUserDetail(user),
      ),
    );
  }
  
  void _navigateToUserDetail(UserModel user) {
    Get.to(() => UserDetailView(user: user));
  }
} 