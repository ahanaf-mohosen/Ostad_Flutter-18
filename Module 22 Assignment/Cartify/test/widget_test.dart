import 'dart:convert';

import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/core/services/cache_service.dart';
import 'package:cartify/data/services/brand_service.dart';
import 'package:cartify/data/services/cart_service.dart';
import 'package:cartify/data/services/category_service.dart';
import 'package:cartify/data/services/product_service.dart';
import 'package:cartify/main.dart';
import 'package:cartify/providers/brand_provider.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:cartify/providers/category_provider.dart';
import 'package:cartify/providers/product_provider.dart';
import 'package:cartify/ui/screens/main_bottom_nav_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _jsonResponse(Object data, {int statusCode = 200}) {
  return http.Response(
    jsonEncode(data),
    statusCode,
    headers: {'content-type': 'application/json'},
  );
}

NetworkCaller _createMockNetworkCaller({bool authorized = false}) {
  final mockClient = MockClient((request) async {
    final path = request.url.path;

    if (path.endsWith('/api/slides')) {
      return _jsonResponse({
        'code': 200,
        'status': 'success',
        'data': {
          'results': [
            {
              '_id': 's1',
              'photo_url': '',
              'description': 'Happy New Year Special Deal Save 30%',
              'brand': 'b1',
            },
          ],
        },
      });
    }

    if (path.endsWith('/api/categories')) {
      return _jsonResponse({
        'code': 200,
        'status': 'success',
        'data': {
          'results': [
            {
              '_id': 'c1',
              'title': 'Electronics',
              'slug': 'electronics',
              'description': 'Electronic devices',
              'icon': '',
            },
            {
              '_id': 'c2',
              'title': 'Books',
              'slug': 'books',
              'description': 'Programming books',
              'icon': '',
            },
          ],
        },
      });
    }

    if (path.endsWith('/api/brands')) {
      return _jsonResponse({
        'code': 200,
        'status': 'success',
        'data': {
          'results': [
            {
              '_id': 'b1',
              'title': 'Apple',
              'slug': 'apple',
              'description': 'Apple devices',
              'icon': '',
            },
            {
              '_id': 'b2',
              'title': 'Xiaomi',
              'slug': 'xiaomi',
              'description': 'Xiaomi devices',
              'icon': '',
            },
          ],
        },
      });
    }

    if (path.endsWith('/api/products')) {
      return _jsonResponse({
        'code': 200,
        'status': 'success',
        'data': {
          'results': [
            {
              '_id': 'p1',
              'title': 'Mac mini m4',
              'slug': 'mac-mini-m4',
              'description': 'Mac mini m4 16GB Ram',
              'photos': <String>[],
              'colors': <String>[],
              'sizes': <String>[],
              'tags': <String>[],
              'current_price': 70000,
              'quantity': 5,
              'brand': {
                '_id': 'b1',
                'title': 'Apple',
                'slug': 'apple',
                'description': '',
                'icon': '',
              },
              'categories': [
                {
                  '_id': 'c1',
                  'title': 'Electronics',
                  'slug': 'electronics',
                  'description': '',
                  'icon': '',
                },
              ],
            },
            {
              '_id': 'p2',
              'title': 'Java Programming',
              'slug': 'java-programming',
              'description': 'Core Java book',
              'photos': <String>[],
              'colors': <String>[],
              'sizes': <String>[],
              'tags': <String>[],
              'current_price': 450,
              'quantity': 12,
            },
          ],
        },
      });
    }

    if (path.contains('/api/products/id/')) {
      return _jsonResponse({
        'code': 200,
        'status': 'success',
        'data': {
          '_id': 'p1',
          'title': 'Mac mini m4',
          'slug': 'mac-mini-m4',
          'description': 'Mac mini m4 16GB Ram',
          'photos': <String>[],
          'colors': <String>['Silver', 'Space Gray'],
          'sizes': <String>[],
          'tags': <String>[],
          'current_price': 70000,
          'quantity': 5,
        },
      });
    }

    if (path.endsWith('/api/cart')) {
      if (!authorized && request.headers['token'] == null) {
        return _jsonResponse(
          {'code': 401, 'status': 'failed', 'msg': 'Access Denied. No token provided.'},
          statusCode: 401,
        );
      }
      if (request.method == 'POST') {
        return _jsonResponse({'code': 200, 'status': 'success', 'msg': 'Added'});
      }
      return _jsonResponse({
        'code': 200,
        'status': 'success',
        'data': {
          'results': [
            {
              '_id': 'cart1',
              'quantity': 2,
              'product': {
                '_id': 'p1',
                'title': 'Mac mini m4',
                'slug': 'mac-mini-m4',
                'description': 'Mac mini m4',
                'photos': <String>[],
                'colors': <String>[],
                'sizes': <String>[],
                'tags': <String>[],
                'current_price': 70000,
                'quantity': 5,
              },
            },
          ],
        },
      });
    }

    if (path.endsWith('/api/wishlist')) {
      return _jsonResponse(
        {'code': 401, 'status': 'failed', 'msg': 'Access Denied. No token provided.'},
        statusCode: 401,
      );
    }

    return _jsonResponse({'msg': 'Not found'}, statusCode: 404);
  });

  return NetworkCaller(client: mockClient);
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CacheService.instance.clearAccessToken();
  });

  group('Services & Providers', () {
    test('BrandProvider loads brands from BrandService', () async {
      final caller = _createMockNetworkCaller();
      final provider = BrandProvider(BrandService(caller));

      await provider.loadBrands();

      expect(provider.isLoading, isFalse);
      expect(provider.brands.length, 2);
      expect(provider.brands.first.title, 'Apple');
    });

    test('CategoryProvider loads categories from CategoryService', () async {
      final caller = _createMockNetworkCaller();
      final provider = CategoryProvider(CategoryService(caller));

      await provider.loadCategories();

      expect(provider.categories.length, 2);
      expect(provider.categories.last.title, 'Books');
    });

    test('ProductProvider loads products and filters by search query', () async {
      final caller = _createMockNetworkCaller();
      final provider = ProductProvider(ProductService(caller));

      await provider.loadProducts();
      expect(provider.products.length, 2);

      provider.setSearchQuery('Java');
      expect(provider.products.length, 1);
      expect(provider.products.first.title, 'Java Programming');
    });

    test('CartProvider surfaces requiresAuth on 401 and computes totals when authorized',
        () async {
      final unauthCaller = _createMockNetworkCaller(authorized: false);
      final unauthCart = CartProvider(CartService(unauthCaller));
      final feedback = await unauthCart.addToCart(productId: 'p1');
      expect(feedback.isSuccess, isFalse);
      expect(feedback.requiresAuth, isTrue);

      final authCaller = _createMockNetworkCaller(authorized: true);
      final authCart = CartProvider(CartService(authCaller));
      await authCart.loadCart();
      expect(authCart.items.length, 1);
      expect(authCart.totalCount, 2);
      expect(authCart.totalPrice, 140000);
    });
  });

  group('Cartify UI Widget Tests', () {
    testWidgets('Home renders sections, navigates tabs, and opens product details',
        (tester) async {
      final caller = _createMockNetworkCaller();
      await tester.pumpWidget(
        CartifyApp(
          networkCaller: caller,
          home: const MainBottomNavScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify core UI chrome is rendered
      expect(find.text('All Categories'), findsOneWidget);
      expect(find.text('Brands'), findsOneWidget);
      expect(find.text('Buy Now'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Cart'), findsOneWidget);
      expect(find.text('Wish'), findsOneWidget);

      // Scroll down inside Home ListView so Popular section & products build
      await tester.scrollUntilVisible(
        find.text('Popular'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Mac mini m4'), findsWidgets);

      // Open Product Details from a product card
      await tester.tap(find.text('Mac mini m4').first);
      await tester.pumpAndSettle();

      expect(find.text('Product Details'), findsOneWidget);
      expect(find.text('Add To Cart'), findsOneWidget);
      expect(find.text('Silver'), findsOneWidget);

      // Tapping Add To Cart without token navigates to Sign In
      await tester.tap(find.text('Add To Cart'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome Back'), findsOneWidget);

      // Go back to MainBottomNavScreen and switch to Cart tab
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cart'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to view your Cart'), findsOneWidget);
    });
  });
}
