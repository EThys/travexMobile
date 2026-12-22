import 'package:travex/utils/Constantes.dart';

class Routes {
  static const String splashRoute = "splashscreen";
  static const String onboardingRoute = "onboarding";
  static const String interestsRoute = "interests";
  static const String loginRoute = "login";
  static const String registerRoute = "register";
  static const String homeRoute = "home";
  static const String bottomPageRoute = "bottomPage";

  static const String productDetailRoute = "productDetail";
  static const String favoritesRoute = "favorites";
  static const String cartRoute = "cart";
  static const String checkoutRoute = "checkout";
  static const String myListingsRoute = "myListings";
  static const String createListingRoute = "createListing";
  static const String editListingRoute = "editListing";
  static const String searchRoute = "search";
  static const String categoryRoute = "category";
  static const String profileRoute = "profile";
  static const String notificationPageRoute = "notificationPage";
  static const String helpSupportRoute = "helpSupport";

  static const String forgotPasswordRoute = "forgotPassword";
  static const String otpVerificationRoute = "otpVerification";
  static const String resetPasswordRoute = "resetPassword";

  static const String chatConversationsRoute = "chatConversations";
  static const String chatRoomRoute = "chatRoom";
  static const String addressesRoute = "addresses";
  static const String addressFormRoute = "addressForm";
  static const String editProfileRoute = "editProfile";
  static const String becomeSellerRoute = "becomeSeller";
  static const String shopsRoute = "shops";
  static const String catalogShopsRoute = "catalogShops";
  static const String catalogShopRoute = "catalogShop";
  static const String shopFormRoute = "shopForm";
  static const String productsRoute = "products";
  static const String productFormRoute = "productForm";
  static const String productManageRoute = "productManage";

  /// Chemins API, relatifs à [Constantes.BASE_URL] (`http://<ip>:8000/api/`).
  /// La version vient de [Constantes.apiVersion].
  static const String apiAuthRegister = '${Constantes.apiVersion}/auth/register';
  static const String apiAuthLogin = '${Constantes.apiVersion}/auth/login';
  static const String apiAuthVerifyPhone = '${Constantes.apiVersion}/auth/verify-phone';
  static const String apiAuthResendOtp = '${Constantes.apiVersion}/auth/resend-otp';
  static const String apiAuthLogout = '${Constantes.apiVersion}/auth/logout';
  static const String apiAuthMe = '${Constantes.apiVersion}/auth/me';
  static const String apiAuthForgotPassword = '${Constantes.apiVersion}/auth/forgot-password';
  static const String apiAuthResetPassword = '${Constantes.apiVersion}/auth/reset-password';
  static const String apiAddresses = '${Constantes.apiVersion}/addresses';
  static const String apiCountries = '${Constantes.apiVersion}/countries';
  static const String apiProfile = '${Constantes.apiVersion}/profile';
  static const String apiProfileAvatar = '${Constantes.apiVersion}/profile/avatar';
  static const String apiSellerProfile = '${Constantes.apiVersion}/seller-profile';
  static const String apiShops = '${Constantes.apiVersion}/shops';
  static const String apiProducts = '${Constantes.apiVersion}/products';
  static const String apiCategories = '${Constantes.apiVersion}/categories';
  static const String apiCurrencies = '${Constantes.apiVersion}/currencies';
  static const String apiMarketplaceProducts = '${Constantes.apiVersion}/marketplace/products';
  static const String apiCart = '${Constantes.apiVersion}/cart';
  static const String apiCartItems = '$apiCart/items';
  static const String apiCatalogProducts = '${Constantes.apiVersion}/catalog/products';
  static const String apiCatalogShops = '${Constantes.apiVersion}/catalog/shops';
  static const String apiCatalogCategories = '${Constantes.apiVersion}/catalog/categories';

  static String apiMarketplaceProduct(int id) => '$apiMarketplaceProducts/$id';
  static String apiCartItem(int id) => '$apiCartItems/$id';
  static String apiCatalogProduct(int id) => '$apiCatalogProducts/$id';
  static String apiCatalogShop(int id) => '$apiCatalogShops/$id';

  static String apiShop(int id) => '$apiShops/$id';
  static String apiProduct(int id) => '$apiProducts/$id';
  static String apiProductPublish(int id) => '${apiProduct(id)}/publish';
  static String apiProductUnpublish(int id) => '${apiProduct(id)}/unpublish';
  static String apiProductMedia(int productId) => '${apiProduct(productId)}/media';
  static String apiProductMediaItem(int productId, int mediaId) =>
      '${apiProductMedia(productId)}/$mediaId';
  static String apiProductMediaPrimary(int productId, int mediaId) =>
      '${apiProductMediaItem(productId, mediaId)}/primary';
  static String apiProductVariants(int productId) => '${apiProduct(productId)}/variants';
  static String apiProductVariant(int productId, int variantId) =>
      '${apiProductVariants(productId)}/$variantId';

  static String apiAddress(int id) => '$apiAddresses/$id';
  static String apiAddressDefault(int id) => '$apiAddresses/$id/default';
}
