---
trigger: always_on
description: "Design system widget usage, ScreenUtil responsiveness, spacing, colors, and typography rules for Serv5 Hub UI."
---

# Design System & UI Implementation Rules

## 1. Widget Usage
Use existing design system components from `lib/core/widgets/`:
- **Buttons:** `AppButton` (`AppButtonVariant.primary`, `outlined`, `text`) or `CustomButton` / `CustomIconButton` / `CustomTextButton`.
- **Text:** Standard `Text('key'.tr(), style: FontStyles.*)` or `CustomText`.
- **Cards & Containers:** `Container` with `BoxDecoration` using `context.colors.*`, border radii with `.r`, and subtle shadows.
- **Card/Item Interaction:** Wrap interactive cards and tiles with `BounceWidget` (`lib/core/widgets/animation/bounce_widget.dart`) for responsive touch feedback.
- **Loading & Shimmer:** `CustomCircleProgressIndicator`, `ButtonLoadingIndicator`, `CustomShimmer` (powered by `shimmer` package), or `CustomLoadingOverlay`.
- **Empty State:** `CustomEmptyWidget` (`lib/core/widgets/feedback/custom_empty_widget.dart`).
- **Error State & Feedback:** `CustomErrorWidget`, `CustomErrorDialog`, `CustomSnackBar`.

## 2. Responsiveness & Spacing
- Use `flutter_screenutil_plus` extensions strictly on all dimensions:
  - Width: `.w` (e.g. `16.w`)
  - Height: `.h` (e.g. `24.h`)
  - Radius: `.r` (e.g. `14.r`)
  - Font & Icon sizes: `.sp` or `.r` (e.g. `15.sp`, `20.r`)
- Spacing between widgets must use `context.gapH(h)`, `context.gapW(w)`, or `SizedBox(height: h.h, width: w.w)`. Never use raw, unscaled integer padding or spacing.

## 3. Colors & Typography
- **Colors:** Access theme colors primarily via `context.colors.*` (`AppColorsExtension` supporting light & dark modes: `lapis`, `gold`, `parchment`, `parchmentLight`, `parchmentDeep`, `ink`, `inkSoft`) or `AppColors.*` static constants.
- **Typography:** Use `FontStyles.*(context)` (e.g. `brandTitle`, `screenTitle`, `sectionTitle`, `cardTitle`, `buttonText`, `kufiBold`, `sansRegular`, `naskhMedium`) or `AppTextStyles.*(isArabic: ...)`.
- Never write hardcoded `Color(0xFF...)` or inline `TextStyle()` inside feature widgets without design tokens.