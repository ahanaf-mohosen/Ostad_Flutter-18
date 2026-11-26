# Cartify

**Shop Smart. Shop Easy.**

Cartify is a Flutter e-commerce app built with a clean layered architecture — UI → Provider → Service → REST API. It features product browsing, search, cart, wishlist, authentication with OTP verification, reviews, and a simulated checkout flow.

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/home.png" width="240" alt="Home screen"/><br/><sub><b>Home</b></sub></td>
    <td align="center"><img src="screenshots/categories.png" width="240" alt="Categories screen"/><br/><sub><b>Categories</b></sub></td>
    <td align="center"><img src="screenshots/product_details.png" width="240" alt="Product details screen"/><br/><sub><b>Product Details</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/cart.png" width="240" alt="Cart sign-in screen"/><br/><sub><b>Cart (Sign-in required)</b></sub></td>
    <td align="center"><img src="screenshots/login.png" width="240" alt="Login screen"/><br/><sub><b>Sign In</b></sub></td>
    <td align="center"><img src="screenshots/home_products.png" width="240" alt="Home products section"/><br/><sub><b>Home – Products</b></sub></td>
  </tr>
</table>

---

## Features

- **Home** – promotional banner carousel, category & brand strips, popular products, live search, pull-to-refresh.
- **Catalog** – browse products by category or brand in a responsive grid.
- **Product Details** – image gallery, color/size selection, quantity stepper, pricing, brand info, and reviews.
- **Authentication** – sign up, sign in, email OTP verification with resend timer, persisted session, and profile screen.
- **Cart & Wishlist** – server-synced per account, protected behind sign-in with a reusable auth-required view and a live cart badge.
- **Reviews** – read reviews and submit your own star rating + comment.
- **Checkout** – shipping details, order summary, delivery fee, and a simulated payment gateway (mobile banking, cards, net banking, cash on delivery).
- **Polished UI** – Material 3 theme with the Cartify teal/amber palette, reusable widgets, loading states, and error fallbacks.

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| Framework | Flutter (Dart SDK `^3.13.4`) |
| State management | `provider` |
| Networking | `http` |
| Local storage | `shared_preferences` |
| UI | Material 3 |

---

## Project Structure

```
lib/
├── main.dart                 # MultiProvider setup + MaterialApp
├── app/                      # Colors, theme, and API endpoints
├── core/
│   ├── network/              # NetworkCaller, NetworkResponse, JSON helpers
│   └── services/             # CacheService (token & user persistence)
├── data/
│   ├── models/               # Product, CartItem, User, Review, Brand, Category, Slide, WishlistItem
│   └── services/             # Auth, Product, Cart, Wishlist, Review, Brand, Category, Slide
├── providers/                # ChangeNotifier state for each feature + navigation
└── ui/
    ├── screens/              # Splash, home, catalog, cart, wishlist, reviews, auth, checkout
    └── widgets/              # Product/brand/category cards, carousel, stepper, image box, etc.
```

### Request flow

1. **UI** triggers an action through a `Provider`.
2. The provider calls a **Service**, which builds the request.
3. `NetworkCaller` adds the stored `token` header and normalizes the response.
4. Services unwrap the `{ "data": { "results": [...] } }` envelope into `ServiceResult<T>`.
5. The provider updates its state and notifies the UI.

---

## API

The app uses the Ostad CraftyBay-style REST API:

```
https://ecom-rs8e.onrender.com/api
```

Public endpoints cover slides, brands, categories, products, and reviews. Cart, wishlist, and profile endpoints require the `token` header obtained after sign-in.

---

## Getting Started

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on a connected device or emulator
flutter run

# 3. Run the tests
flutter test
```

> **Note:** The backend is hosted on Render's free tier, so the first request may take a few seconds while the server wakes up. The network layer uses a 30-second timeout to handle this.

---

## Tests

`test/widget_test.dart` covers the service/provider layer with a mocked HTTP client (brands, categories, product search, cart auth handling and totals) plus a widget test for home rendering, navigation, product details, the add-to-cart sign-in redirect, and the cart auth gate.

---

## Known Limitations

- Cart quantity changes are applied locally only (no PATCH request), so they reset on refresh.
- Checkout and payment are simulated — no order is created on the server; the cart is cleared client-side after a successful payment.
- Product ratings default to `4.8` because the API does not provide a rating field.
