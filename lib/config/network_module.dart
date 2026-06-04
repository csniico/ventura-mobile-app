import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ventura/config/auth_interceptor.dart';

class NetworkModule {
  static final NetworkModule _instance = NetworkModule._internal();
  static NetworkModule get instance => _instance;

  late final Dio dio;

  PersistCookieJar? _cookieJar;

  /// Completes once the cookie jar and interceptors are wired up.
  late final Future<void> _ready;

  NetworkModule._internal() {
    dio = Dio();

    //   add connect and receive timeouts
    dio.options.connectTimeout = const Duration(seconds: 100);
    dio.options.receiveTimeout = const Duration(seconds: 100);

    _ready = _init();
  }

  Future<void> _init() async {
    //   initialize cookieJar for persistent login (requires path_provider)
    final appDocDir = await getApplicationDocumentsDirectory();
    final cookieJar = PersistCookieJar(
      storage: FileStorage("${appDocDir.path}/.cookies"),
    );
    _cookieJar = cookieJar;

    //   add cookieManager interceptor (must be before AuthInterceptor)
    dio.interceptors.add(CookieManager(cookieJar));

    //   add auth interceptor for automatic token refresh
    dio.interceptors.add(AuthInterceptor(dio));
  }

  /// Clears all persisted auth cookies (access/refresh tokens). Call on sign-out
  /// so stale session cookies don't leak into the next sign-in.
  Future<void> clearCookies() async {
    await _ready;
    await _cookieJar?.deleteAll();
  }
}
