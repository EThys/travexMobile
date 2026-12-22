import 'package:flutter/material.dart';
import 'package:travex/screens/account/AddressFormPage.dart';
import 'package:travex/screens/account/BecomeSellerPage.dart';
import 'package:travex/screens/account/EditProfilePage.dart';
import 'package:travex/screens/account/ProductFormPage.dart';
import 'package:travex/screens/account/ProductManagePage.dart';
import 'package:travex/screens/account/ProductsPage.dart';
import 'package:travex/screens/account/ShopFormPage.dart';
import 'package:travex/screens/account/ShopsPage.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/screens/account/AddressesPage.dart';
import 'package:travex/screens/BottomNavBar.dart';
import 'package:travex/screens/HomePage.dart';
import 'package:travex/screens/OnboardingPage.dart';
import 'package:travex/screens/SplashScreen.dart';
import 'package:travex/screens/auth/ForgotPasswordScreen.dart';
import 'package:travex/screens/auth/InterestsPage.dart';
import 'package:travex/screens/auth/LoginScreen.dart';
import 'package:travex/screens/auth/OtpVerificationScreen.dart';
import 'package:travex/screens/auth/RegisterScreen.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/screens/product/ProductDetailPage.dart';
import 'package:travex/screens/profile/ProfilePage.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/travex_page_route.dart';
import 'package:travex/utils/login_route_args.dart';
import 'package:travex/utils/otp_route_args.dart';
import 'package:travex/data/demo_listings.dart';
import 'package:travex/data/home_categories.dart';
import 'package:travex/screens/commerce/CartPage.dart';
import 'package:travex/screens/market/CatalogShopPage.dart';
import 'package:travex/screens/market/CatalogShopsPage.dart';
import 'package:travex/screens/market/CategoryPage.dart';
import 'package:travex/screens/market/SearchPage.dart';

class RoutesManager {
  static Route route(RouteSettings r) {
    switch (r.name) {
      case Routes.splashRoute:
        return TravexPageRoute(settings: r, builder: (_) => const SplashScreen());
      case Routes.onboardingRoute:
        return TravexPageRoute(settings: r, builder: (_) => const OnboardingPage());
      case Routes.interestsRoute:
        return TravexPageRoute(settings: r, builder: (_) => const InterestsPage());
      case Routes.loginRoute:
        final loginArgs = r.arguments;
        if (loginArgs is LoginRouteArgs) {
          return TravexPageRoute(settings: r, 
            builder: (_) => LoginScreen(
              prefillContact: loginArgs.contact,
              prefillCountryCode: loginArgs.countryCode,
              prefillIsPhone: loginArgs.isPhone,
            ),
          );
        }
        return TravexPageRoute(settings: r, builder: (_) => const LoginScreen());
      case Routes.registerRoute:
        return TravexPageRoute(settings: r, builder: (_) => const RegisterScreen());
      case Routes.otpVerificationRoute:
        final otpArgs = r.arguments;
        if (otpArgs is OtpRouteArgs) {
          return TravexPageRoute(
            settings: r,
            builder: (_) => OtpVerificationScreen(args: otpArgs),
          );
        }
        return TravexPageRoute(settings: r, builder: (_) => const LoginScreen());
      case Routes.forgotPasswordRoute:
        return TravexPageRoute(settings: r, builder: (_) => const ForgotPasswordScreen());
      case Routes.homeRoute:
        return TravexPageRoute(settings: r, builder: (_) => const HomePage());
      case Routes.bottomPageRoute:
        return TravexPageRoute(settings: r, builder: (_) => const BottomNavBar());
      case Routes.profileRoute:
        return TravexPageRoute(settings: r, builder: (_) => const ProfilePage());
      case Routes.addressesRoute:
        return TravexPageRoute(settings: r, builder: (_) => const AddressesPage());
      case Routes.editProfileRoute:
        return TravexPageRoute(settings: r, builder: (_) => const EditProfilePage());
      case Routes.becomeSellerRoute:
        return TravexPageRoute(settings: r, builder: (_) => const BecomeSellerPage());
      case Routes.shopsRoute:
        return TravexPageRoute(settings: r, builder: (_) => const ShopsPage());
      case Routes.shopFormRoute:
        final shopArgs = r.arguments;
        if (shopArgs is ShopFormArgs) {
          return TravexPageRoute(
            settings: r,
            builder: (_) => ShopFormPage(
              shop: shopArgs.shop,
              existingNames: shopArgs.existingNames,
            ),
          );
        }
        return TravexPageRoute(settings: r, builder: (_) => const ShopFormPage());
      case Routes.productsRoute:
        return TravexPageRoute(settings: r, builder: (_) => const ProductsPage());
      case Routes.productFormRoute:
        final product = r.arguments is ProductModel ? r.arguments as ProductModel : null;
        return TravexPageRoute(
          settings: r,
          builder: (_) => ProductFormPage(product: product),
        );
      case Routes.productManageRoute:
        final productId = r.arguments is int ? r.arguments as int : 0;
        return TravexPageRoute(
          settings: r,
          builder: (_) => ProductManagePage(productId: productId),
        );
      case Routes.addressFormRoute:
        final formArgs = r.arguments;
        if (formArgs is AddressFormArgs) {
          return TravexPageRoute(settings: r, 
            builder: (_) => AddressFormPage(
              address: formArgs.address,
              isFirstAddress: formArgs.isFirstAddress,
            ),
          );
        }
        return TravexPageRoute(settings: r, builder: (_) => const AddressFormPage());
      case Routes.productDetailRoute:
        final args = r.arguments;
        if (args is ProductDetailArgs) {
          return TravexPageRoute(settings: r, 
            builder: (_) => ProductDetailPage(
              listing: args.listing,
              similar: args.similar,
            ),
          );
        }
        if (args is TravexListing) {
          return TravexPageRoute(settings: r, 
            builder: (_) => ProductDetailPage(
              listing: args,
              similar: similarListingsFor(args),
            ),
          );
        }
        final fallback = demoListings.first;
        return TravexPageRoute(settings: r, 
          builder: (_) => ProductDetailPage(
            listing: fallback,
            similar: similarListingsFor(fallback),
          ),
        );
      case Routes.catalogShopsRoute:
        return TravexPageRoute(
          settings: r,
          builder: (_) => const CatalogShopsPage(),
        );
      case Routes.catalogShopRoute:
        final shopId = r.arguments is int ? r.arguments as int : 0;
        return TravexPageRoute(
          settings: r,
          builder: (_) => CatalogShopPage(shopId: shopId),
        );
      case Routes.categoryRoute:
        final category = r.arguments is HomeCategory
            ? r.arguments as HomeCategory
            : homeCategories.first;
        return TravexPageRoute(
          settings: r,
          builder: (_) => CategoryPage(category: category),
        );
      case Routes.cartRoute:
        return TravexPageRoute(settings: r, builder: (_) => const CartPage());
      case Routes.searchRoute:
        final query = r.arguments is String ? r.arguments as String : '';
        return TravexPageRoute(
          settings: r,
          builder: (_) => SearchPage(initialQuery: query),
        );
      case Routes.favoritesRoute:
      case Routes.createListingRoute:
      case Routes.helpSupportRoute:
      case Routes.notificationPageRoute:
      case Routes.checkoutRoute:
      case Routes.chatConversationsRoute:
        return TravexPageRoute(settings: r, 
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(r.name ?? 'Travex')),
            body: Center(child: Text('Route ${r.name} — à brancher')),
          ),
        );
      default:
        return TravexPageRoute(settings: r, builder: (_) => const SplashScreen());
    }
  }
}
