// views/categories/widget/category_tabbar.dart
import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/sizes.dart';

class TabBarWidget extends StatelessWidget {
  final List<String> tabTitles; // قائمة ديناميكية للعناوينk
  final int selectedIndex;
  final Function(int) onTabSelected;

  const TabBarWidget({
    super.key,
    required this.tabTitles,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, // إضافة التمرير الأفقي
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(tabTitles.length, (index) {
          return _buildTab(tabTitles[index], index);
        }),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    bool isSelected = index == selectedIndex;
    return TextButton(
      onPressed: () => onTabSelected(index),
      child: Text(
        title,
        style:
            isSelected
                ? TextStyle(color: TColors.primary, fontSize: TSizes.fontSizeX)
                : TextStyle(
                  color: TColors.gray2Color,
                  fontSize: TSizes.fontSizeMd,
                ),
      ),
    );
  }
}
