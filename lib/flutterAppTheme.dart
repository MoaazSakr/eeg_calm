import 'package:EEG_Calm/flutterAppColors.dart';
import 'package:flutter/material.dart';

class AppTheme {
  // هذا الكلاس غير مخصص للإنشاء المباشر
  AppTheme._();

  /// السمة الفاتحة (Light Theme) للتطبيق
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      
      // استخدام الألوان من ملف app_colors.dart
      primaryColor: AppColors.primary,
      // ❗️ التعديل الأهم: مطابقة خلفية التطبيق للتصميم
      scaffoldBackgroundColor: AppColors.background, 
      
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: AppColors.primaryForeground,
        secondary: AppColors.secondary,
        onSecondary: AppColors.secondaryForeground,
        error: AppColors.destructive,
        onError: AppColors.destructiveForeground,
        surface: AppColors.card, // لون البطاقات
        onSurface: AppColors.cardForeground,
        tertiary: AppColors.accent,
        onTertiary: AppColors.accentForeground,
      ),

      // سمة البطاقات (Cards)
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        // ❗️ تعديل: استخدام ظل خفيف بدلاً من بوردر
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), // زيادة الانحناء
          // side: BorderSide(color: AppColors.light.border, width: 1.5), // إزالة البوردر
        ),
      ),

      // سمة الأزرار (Buttons)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          // ❗️ تعديل: استخدام اللونين الأزرق والوردي للأزرار الرئيسية
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.primaryForeground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      
      // سمة حقول الإدخال (Input Fields)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputBackground,
        // ❗️ تعديل: مطابقة شكل حقول الإدخال للتصميم
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        labelStyle: const TextStyle(color: AppColors.textPrimary),
        hintStyle: TextStyle(color: Colors.grey.shade400),
      ),

      // سمة خطوط العناوين والنصوص
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.foreground,
          fontWeight: FontWeight.w500, // --font-weight-medium
          fontSize: 24,
        ),
        bodyLarge: TextStyle(
          color: AppColors.foreground,
          fontWeight: FontWeight.w400, // --font-weight-normal
          fontSize: 14, // --font-size
        ),
        labelMedium: TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 12,
        ),
      ),
      
      // سمة شريط التطبيق (AppBar)
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.foreground,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),

      // ❗️ إضافة: سمة شريط التنقل السفلي
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.card, // لون الخلفية أبيض
        selectedItemColor: AppColors.primary, // لون الأيقونة المحددة
        unselectedItemColor: Colors.grey.shade400, // لون الأيقونات غير المحددة
        type: BottomNavigationBarType.fixed, // لإظهار كل العناوين
        elevation: 2.0, // ظل خفيف
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),
    );
  }

  // ... (darkTheme remains) ...
}
