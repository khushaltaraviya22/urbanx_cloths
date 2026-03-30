import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_typography.dart';

class AppCachedImage extends StatelessWidget {
  final String imageUrl;
  final double? width, height;
  final BoxFit fit;
  final double borderRadius;

  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.lightGrey,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: const Icon(Icons.image_not_supported_outlined,
            color: AppColors.mediumGrey),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: const LinearGradient(colors: [
              Color(0xFFEEEEEE),
              Color(0xFFF8F8F8),
              Color(0xFFEEEEEE)
            ]),
          ),
        ),
        errorWidget: (_, __, ___) => Container(
          width: width,
          height: height,
          color: AppColors.lightGrey,
          child: const Icon(Icons.image_not_supported_outlined,
              color: AppColors.mediumGrey),
        ),
      ),
    );
  }
}

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading, isOutlined;
  final double? width;
  final IconData? icon;

  const AppButton(
      {super.key,
      required this.text,
      this.onPressed,
      this.isLoading = false,
      this.isOutlined = false,
      this.width,
      this.icon});

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: isOutlined ? AppColors.primary : AppColors.white))
        else ...[
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Text(text.toUpperCase(),
              style: AppTypography.button.copyWith(
                  color: isOutlined ? AppColors.primary : AppColors.white)),
        ],
      ],
    );
    if (isOutlined) {
      return SizedBox(
          width: width,
          child: OutlinedButton(
              onPressed: isLoading ? null : onPressed, child: child));
    }
    return SizedBox(
        width: width,
        child: ElevatedButton(
            onPressed: isLoading ? null : onPressed, child: child));
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label, hint;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final void Function(String)? onChanged;

  const AppTextField(
      {super.key,
      this.controller,
      this.label,
      this.hint,
      this.validator,
      this.obscureText = false,
      this.keyboardType,
      this.prefixIcon,
      this.suffixIcon,
      this.maxLines = 1,
      this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      onChanged: onChanged,
      style: AppTypography.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, size: 20, color: AppColors.darkGrey)
            : null,
        suffixIcon: suffixIcon,
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onViewAll;

  const SectionHeader(
      {super.key, required this.title, this.subtitle, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (subtitle != null)
              Text(subtitle!.toUpperCase(),
                  style: AppTypography.sectionHeader
                      .copyWith(color: AppColors.accent)),
            const SizedBox(height: 4),
            Text(title, style: AppTypography.h3),
          ]),
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Row(children: [
                Text('View All',
                    style: AppTypography.labelMedium.copyWith(
                        color: AppColors.primary, fontWeight: FontWeight.w600)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_ios,
                    size: 12, color: AppColors.primary),
              ]),
            ),
        ],
      ),
    );
  }
}

class PriceDisplay extends StatelessWidget {
  final double price;
  final double? salePrice;
  final int? discount;
  final bool large;
  final bool isDetailsScreen;

  const PriceDisplay({
    super.key,
    required this.price,
    this.salePrice,
    this.discount,
    this.large = false,
    this.isDetailsScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasDiscount = salePrice != null && salePrice! < price;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '₹${(hasDiscount ? salePrice! : price).toStringAsFixed(0)}',
          style: large
              ? (hasDiscount
                  ? AppTypography.salePrice.copyWith(fontSize: 22)
                  : AppTypography.price.copyWith(fontSize: 22))
              : (hasDiscount ? AppTypography.salePrice : AppTypography.price),
          maxLines: 1,
        ),
        if (hasDiscount) ...[
          const SizedBox(width: 8),
          Text('₹${price.toStringAsFixed(0)}',
              style: large
                  ? AppTypography.priceStrikethrough.copyWith(fontSize: 16)
                  : AppTypography.priceStrikethrough),
          if (discount != null && discount! > 0) ...[
            const SizedBox(width: 4),
            isDetailsScreen ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                  color: AppColors.saleBackground,
                  borderRadius: BorderRadius.circular(4)),
              child: Text(
                '$discount% OFF',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.saleBadge,
                  fontWeight: FontWeight.w700,
                  fontSize: large ? 12 : 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ) :
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: AppColors.saleBackground,
                    borderRadius: BorderRadius.circular(4)),
                child: Text(
                  '$discount% OFF',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.saleBadge,
                    fontWeight: FontWeight.w700,
                    fontSize: large ? 12 : 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle, actionText;
  final VoidCallback? onAction;

  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      this.subtitle,
      this.actionText,
      this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
                color: AppColors.lightGrey.withValues(alpha: 0.5),
                shape: BoxShape.circle),
            child: Icon(icon, size: 48, color: AppColors.mediumGrey),
          ),
          const SizedBox(height: 24),
          Text(title, style: AppTypography.h3, textAlign: TextAlign.center),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle!,
                style: AppTypography.bodyMedium, textAlign: TextAlign.center),
          ],
          if (actionText != null && onAction != null) ...[
            const SizedBox(height: 24),
            AppButton(text: actionText!, onPressed: onAction),
          ],
        ]),
      ),
    );
  }
}

class SaleBadge extends StatelessWidget {
  final int discount;

  const SaleBadge({super.key, required this.discount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: AppColors.saleBadge, borderRadius: BorderRadius.circular(6)),
      child: Text('-$discount%',
          style: AppTypography.labelSmall
              .copyWith(color: AppColors.white, fontWeight: FontWeight.w700)),
    );
  }
}

class ShimmerBox extends StatelessWidget {
  final double width, height, borderRadius;

  const ShimmerBox(
      {super.key,
      required this.width,
      required this.height,
      this.borderRadius = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
            colors: [Color(0xFFEEEEEE), Color(0xFFF8F8F8), Color(0xFFEEEEEE)]),
      ),
    );
  }
}
