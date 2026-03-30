class ApiConstants {
  ApiConstants._();

  static const String cloudinaryCloudName = 'djzscqxfw';
  static const String cloudinaryUploadPreset = 'urbanx_unsigned';
  static const String cloudinaryApiKey = 'qVOS-SqXeq7bS2EAJQ4PD1xNr8c';

  static String get cloudinaryUploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload';

  static String thumbnailUrl(String url, {int w = 300, int h = 400}) =>
      url.replaceFirst('/upload/', '/upload/w_$w,h_$h,c_fill,q_auto,f_auto/');

  static String optimizedUrl(String url) =>
      url.replaceFirst('/upload/', '/upload/q_auto,f_auto/');

  static const String users = 'users';
  static const String products = 'products';
  static const String categories = 'categories';
  static const String orders = 'orders';
  static const String reviews = 'reviews';

  static const int productsPerPage = 20;
  static const int ordersPerPage = 15;
}
