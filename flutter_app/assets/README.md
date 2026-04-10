# Flutter App Assets

This folder contains all assets for the SmartSign & SmartBuy Flutter application.

## Folder Structure

```
assets/
├── images/         # App images (logos, backgrounds, illustrations)
├── icons/          # Custom icon assets (SVG format preferred)
└── fonts/          # Custom font files (TTF format)
```

## Required Assets

### 1. Images (`assets/images/`)

#### Logos
| File | Description | Size |
|------|-------------|------|
| `logo.png` | Main app logo | 256x256 |
| `logo_dark.png` | Logo for dark backgrounds | 256x256 |
| `logo_small.png` | Small logo for headers | 64x64 |
| `smart_sign_logo.png` | SmartSign brand logo | 256x256 |

#### Backgrounds
| File | Description | Size |
|------|-------------|------|
| `hero_background.png` | Hero section background | 1080x1920 |
| `splash_background.png` | Splash screen background | 1080x1920 |
| `gradient_overlay.png` | Gradient overlay for images | 1080x1920 |

#### Onboarding
| File | Description | Size |
|------|-------------|------|
| `onboarding_1.png` | First onboarding illustration | 512x512 |
| `onboarding_2.png` | Second onboarding illustration | 512x512 |
| `onboarding_3.png` | Third onboarding illustration | 512x512 |

#### Feature Illustrations
| File | Description | Size |
|------|-------------|------|
| `vin_scan_guide.png` | VIN scanning guide | 512x512 |
| `document_scan_guide.png` | Document scanning guide | 512x512 |
| `consultation_illustration.png` | Consultation feature | 512x512 |
| `premium_illustration.png` | Premium upgrade | 512x512 |

#### Status Illustrations
| File | Description | Size |
|------|-------------|------|
| `success_check.png` | Success state | 256x256 |
| `error_illustration.png` | Error state | 256x256 |
| `empty_state.png` | Empty list state | 256x256 |
| `loading_animation.gif` | Loading animation | 128x128 |

#### Placeholders
| File | Description | Size |
|------|-------------|------|
| `placeholder_car.png` | Default car image | 512x512 |
| `placeholder_document.png` | Default document | 256x256 |
| `placeholder_user.png` | Default user image | 256x256 |
| `placeholder_avatar.png` | Default avatar | 128x128 |

#### Testimonials (optional)
| File | Description | Size |
|------|-------------|------|
| `testimonial_1.png` | User testimonial photo | 128x128 |
| `testimonial_2.png` | User testimonial photo | 128x128 |
| `testimonial_3.png` | User testimonial photo | 128x128 |
| `testimonial_4.png` | User testimonial photo | 128x128 |

### 2. Icons (`assets/icons/`)

We use **Material Icons** built into Flutter, but you can add custom SVG icons here.

Common icons needed (if using custom SVGs):
- `home.svg`, `history.svg`, `settings.svg`, `profile.svg`
- `scan.svg`, `camera.svg`, `upload.svg`, `document.svg`
- `check.svg`, `warning.svg`, `error.svg`, `info.svg`
- `car.svg`, `shield.svg`, `star.svg`, `lock.svg`
- `google.svg`, `apple.svg` (for social login)

### 3. Fonts (`assets/fonts/`)

Download **Inter** font from [Google Fonts](https://fonts.google.com/specimen/Inter):

| File | Weight |
|------|--------|
| `Inter-Regular.ttf` | 400 |
| `Inter-Medium.ttf` | 500 |
| `Inter-SemiBold.ttf` | 600 |
| `Inter-Bold.ttf` | 700 |

## Usage in Code

### Images
```dart
import '../utils/asset_paths.dart';

Image.asset(AssetPaths.logo)
Image.asset(AssetPaths.placeholderCar)
```

### Icons (using built-in Material Icons)
```dart
import '../widgets/app_icon.dart';

// Using AppIcon helper
AppIcon(AppIcons.camera, size: 24, color: AppColors.primary)
AppIcon.primary(AppIcons.home)
AppIcon.accent(AppIcons.checkCircle)

// Using IconCircle container
IconCircle.success(AppIcons.check)
IconCircle.white(AppIcons.camera) // For gradient backgrounds
```

### Custom SVG Icons
```dart
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/asset_paths.dart';

SvgPicture.asset(
  AssetPaths.iconScan,
  width: 24,
  height: 24,
  colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
)
```

### Fonts (automatically applied via theme)
```dart
import '../theme/app_text_styles.dart';

Text('Hello', style: AppTextStyles.heading1)
Text('Body text', style: AppTextStyles.body)
Text('Caption', style: AppTextStyles.caption)
```

## Quick Start

1. Download Inter font from https://fonts.google.com/specimen/Inter
2. Extract and copy TTF files to `assets/fonts/`
3. Create placeholder images or use your brand assets
4. The app will use Material Icons by default (no SVGs needed)

## Notes

- PNG format preferred for images (good quality, transparency support)
- SVG format preferred for icons (scalable, color-adjustable)
- All paths are configured in `lib/utils/asset_paths.dart`
- Colors and text styles match the React web design in `lib/theme/`
