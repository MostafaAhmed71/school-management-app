import 'package:flutter/material.dart';
import '../../utils/unified_design_system.dart';

/// مجموعة المكونات الموحدة لجميع شاشات المستخدمين
class UnifiedWidgets {
  /// بطاقة إحصائية موحدة
  static Widget buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: UnifiedDesignSystem.buildCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: iconColor ?? UnifiedDesignSystem.primaryColor,
                  size: 24,
                ),
                if (onTap != null)
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: UnifiedDesignSystem.textPrimary.withOpacity(0.5),
                  ),
              ],
            ),
            const SizedBox(height: UnifiedDesignSystem.paddingM),
            Text(
              value,
              style: UnifiedDesignSystem.headingLarge,
            ),
            const SizedBox(height: UnifiedDesignSystem.paddingXS),
            Text(
              title,
              style: UnifiedDesignSystem.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  /// عنصر قائمة موحد
  static Widget buildListItem({
    required String title,
    String? subtitle,
    IconData? leadingIcon,
    Widget? trailing,
    VoidCallback? onTap,
    Color? backgroundColor,
  }) {
    return UnifiedDesignSystem.buildCard(
      child: ListTile(
        leading: leadingIcon != null
            ? Icon(leadingIcon, color: UnifiedDesignSystem.primaryColor)
            : null,
        title: Text(
          title,
          style: UnifiedDesignSystem.labelLarge,
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: UnifiedDesignSystem.bodyMedium,
              )
            : null,
        trailing: trailing,
        onTap: onTap,
        tileColor: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(UnifiedDesignSystem.radiusM),
        ),
      ),
    );
  }

  /// شريط البحث الموحد
  static Widget buildSearchBar({
    required String hintText,
    required ValueChanged<String> onChanged,
    TextEditingController? controller,
  }) {
    return Container(
      margin: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: UnifiedDesignSystem.getInputDecoration(
          labelText: '',
          hintText: hintText,
          prefixIcon: Icons.search,
        ),
      ),
    );
  }

  /// قسم موحد مع عنوان
  static Widget buildSection({
    required String title,
    required Widget child,
    List<Widget>? actions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: UnifiedDesignSystem.paddingM,
            vertical: UnifiedDesignSystem.paddingS,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: UnifiedDesignSystem.headingSmall,
              ),
              if (actions != null) ...actions,
            ],
          ),
        ),
        child,
      ],
    );
  }

  /// شريط علوي للتبويبات
  static Widget buildTabBar({
    required List<String> tabs,
    required int selectedIndex,
    required ValueChanged<int> onTabSelected,
  }) {
    return Container(
      margin: const EdgeInsets.all(UnifiedDesignSystem.paddingM),
      decoration: UnifiedDesignSystem.containerDecoration,
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final tab = entry.value;
          final isSelected = index == selectedIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () => onTabSelected(index),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: UnifiedDesignSystem.paddingM,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? UnifiedDesignSystem.primaryColor
                      : Colors.transparent,
                  borderRadius:
                      BorderRadius.circular(UnifiedDesignSystem.radiusS),
                ),
                child: Text(
                  tab,
                  textAlign: TextAlign.center,
                  style: UnifiedDesignSystem.labelMedium.copyWith(
                    color: isSelected
                        ? Colors.white
                        : UnifiedDesignSystem.textPrimary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// بطاقة معلومات المستخدم
  static Widget buildUserInfoCard({
    required String name,
    required String email,
    required String role,
    String? avatarUrl,
  }) {
    return UnifiedDesignSystem.buildCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: UnifiedDesignSystem.primaryColor,
            backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
            child: avatarUrl == null
                ? Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: UnifiedDesignSystem.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: UnifiedDesignSystem.headingSmall,
                ),
                const SizedBox(height: UnifiedDesignSystem.paddingXS),
                Text(
                  email,
                  style: UnifiedDesignSystem.bodyMedium,
                ),
                const SizedBox(height: UnifiedDesignSystem.paddingXS),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: UnifiedDesignSystem.paddingS,
                    vertical: UnifiedDesignSystem.paddingXS,
                  ),
                  decoration: BoxDecoration(
                    color: UnifiedDesignSystem.primaryColor.withOpacity(0.1),
                    borderRadius:
                        BorderRadius.circular(UnifiedDesignSystem.radiusS),
                  ),
                  child: Text(
                    role,
                    style: UnifiedDesignSystem.bodySmall.copyWith(
                      color: UnifiedDesignSystem.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// شريط الحالة الموحد
  static Widget buildStatusChip({
    required String label,
    required Color color,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UnifiedDesignSystem.paddingS,
        vertical: UnifiedDesignSystem.paddingXS,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(UnifiedDesignSystem.radiusS),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: color),
            const SizedBox(width: UnifiedDesignSystem.paddingXS),
          ],
          Text(
            label,
            style: UnifiedDesignSystem.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// قائمة منسدلة موحدة
  static Widget buildDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    String? hint,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      decoration: UnifiedDesignSystem.getInputDecoration(
        labelText: label,
        hintText: hint,
      ),
      style: UnifiedDesignSystem.bodyLarge,
      dropdownColor: UnifiedDesignSystem.cardColor,
    );
  }

  /// زر عائم موحد
  static Widget buildFloatingActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    String? tooltip,
    String? heroTag,
  }) {
    return FloatingActionButton(
      heroTag: heroTag,
      onPressed: onPressed,
      backgroundColor: UnifiedDesignSystem.primaryColor,
      foregroundColor: Colors.white,
      tooltip: tooltip,
      child: Icon(icon),
    );
  }

  /// شبكة متجاوبة للبطاقات
  static Widget buildResponsiveGrid({
    required List<Widget> children,
    int? crossAxisCount,
    double? childAspectRatio,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columns;
        if (constraints.maxWidth > 1200) {
          columns = crossAxisCount ?? 4;
        } else if (constraints.maxWidth > 800) {
          columns = crossAxisCount ?? 3;
        } else if (constraints.maxWidth > 600) {
          columns = crossAxisCount ?? 2;
        } else {
          columns = 1;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            childAspectRatio: childAspectRatio ?? 1.2,
            crossAxisSpacing: UnifiedDesignSystem.paddingS,
            mainAxisSpacing: UnifiedDesignSystem.paddingS,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }

  /// بطاقة إدارية للمدير
  static Widget buildAdminCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
    Widget? badge,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: UnifiedDesignSystem.buildCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(UnifiedDesignSystem.paddingS),
                  decoration: BoxDecoration(
                    color: (iconColor ?? UnifiedDesignSystem.primaryColor)
                        .withOpacity(0.1),
                    borderRadius:
                        BorderRadius.circular(UnifiedDesignSystem.radiusS),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor ?? UnifiedDesignSystem.primaryColor,
                    size: 24,
                  ),
                ),
                if (badge != null) badge,
              ],
            ),
            const SizedBox(height: UnifiedDesignSystem.paddingM),
            Text(
              title,
              style: UnifiedDesignSystem.headingSmall,
            ),
            const SizedBox(height: UnifiedDesignSystem.paddingXS),
            Text(
              description,
              style: UnifiedDesignSystem.bodyMedium,
            ),
            const SizedBox(height: UnifiedDesignSystem.paddingS),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: UnifiedDesignSystem.textPrimary.withOpacity(0.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
