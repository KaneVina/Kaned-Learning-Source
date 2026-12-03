import 'package:flutter/material.dart';

import '../../config.dart';

/// Banner đầu trang Home: ảnh bo góc + dòng chữ "Welcome..." đè lên ảnh.
///
/// ╔══════════════════════ ĐỔI ẢNH BANNER Ở ĐÂU? ══════════════════════╗
/// ║ KHÔNG sửa file này. Ảnh được lấy từ hằng số kBannerAsset trong      ║
/// ║ config.dart (mục 1). Làm 3 bước:                                    ║
/// ║  1. Copy ảnh của đề vào thư mục  assets/images/                     ║
/// ║  2. Sửa  kBannerAsset  trong config.dart cho đúng tên file          ║
/// ║     (đề cho banner.jpg: chép đè lên assets/images/banner.jpg là xong)║
/// ║  3. DỪNG app rồi Run lại (hot reload không nhận ảnh mới)            ║
/// ║ Thư mục assets/images/ đã được khai báo sẵn trong pubspec.yaml.     ║
/// ╚═════════════════════════════════════════════════════════════════════╝
///
/// Chữ trên banner: kBannerText / kShowBannerText (config.dart).
/// Nếu không tìm thấy ảnh, banner hiện nền màu (app KHÔNG crash).
class BannerHeader extends StatelessWidget {
  const BannerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: double.infinity,
        height: kBannerHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ----- ẢNH BANNER (đường dẫn lấy từ kBannerAsset trong config.dart) -----
            Image.asset(
              kBannerAsset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                debugPrint(
                  '[Banner] Không tìm thấy ảnh "$kBannerAsset". '
                  'Kiểm tra: (1) file có nằm trong assets/images/ không, '
                  '(2) kBannerAsset trong config.dart đúng tên + đuôi file chưa, '
                  '(3) đã DỪNG app và Run lại chưa.',
                );
                return const _FallbackBackground();
              },
            ),
            // ----- Lớp tối nhẹ ở dưới để chữ trắng dễ đọc -----
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
            ),
            // ----- Dòng chữ trên banner -----
            if (kShowBannerText)
              const Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Row(
                  children: [
                    Icon(kBannerIcon, color: Colors.white, size: 22),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        kBannerText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nền màu hiển thị khi không load được ảnh banner
class _FallbackBackground extends StatelessWidget {
  const _FallbackBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.tertiary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
    );
  }
}
