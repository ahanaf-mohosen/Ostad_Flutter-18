import 'package:cartify/app/app_colors.dart';
import 'package:cartify/data/models/slide_model.dart';
import 'package:cartify/ui/widgets/network_image_box.dart';
import 'package:flutter/material.dart';

/// Home hero banner carousel matching the CraftyBay/Cartify promotional slider.
class HomeCarouselSlider extends StatefulWidget {
  const HomeCarouselSlider({
    super.key,
    required this.slides,
    required this.isLoading,
    this.onBuyNow,
  });

  final List<SlideModel> slides;
  final bool isLoading;
  final void Function(SlideModel slide)? onBuyNow;

  @override
  State<HomeCarouselSlider> createState() => _HomeCarouselSliderState();
}

class _HomeCarouselSliderState extends State<HomeCarouselSlider> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.slides.isEmpty) {
      return Container(
        height: 165,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: const CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final displaySlides = widget.slides.isNotEmpty
        ? widget.slides
        : const [
            SlideModel(
              id: 'default-promo',
              photoUrl: '',
              description: 'Happy New Year Special Deal\nSave 30%',
            ),
          ];

    return Column(
      children: [
        SizedBox(
          height: 165,
          child: PageView.builder(
            controller: _controller,
            itemCount: displaySlides.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final slide = displaySlides[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.bannerTeal, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 118,
                        height: double.infinity,
                        child: slide.photoUrl.isNotEmpty
                            ? NetworkImageBox(
                                imageUrl: slide.photoUrl,
                                fit: BoxFit.cover,
                                backgroundColor: Colors.white.withValues(alpha: 0.18),
                                fallbackIcon: Icons.local_offer_rounded,
                                fallbackColor: Colors.white,
                              )
                            : Container(
                                color: Colors.white.withValues(alpha: 0.16),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.shopping_bag_rounded,
                                  color: Colors.white,
                                  size: 46,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            slide.description.isNotEmpty
                                ? slide.description
                                : 'Special Season Deal',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => widget.onBuyNow?.call(slide),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              minimumSize: const Size(104, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Text('Buy Now'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(displaySlides.length, (index) {
            final isActive = index == _currentPage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isActive ? 16 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primary
                    : AppColors.textMuted.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}
