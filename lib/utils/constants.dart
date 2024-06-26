class Constants {
  static Duration otpExpirationDuration = const Duration(seconds: 30);
  static const screenTransitionDuration = Duration(milliseconds: 600);

  static const firstNameLimit = 30;
  static const lastNameLimit = 30;

  static const minImageAspectRatio = 0.5;
  static const maxImageAspectRatio = 1.5;

  // ignore: unused_field
  static const _devApiBaseUrl = '_devApiBaseUrl';

  // ignore: unused_field
  static const _productionApiBaseUrl = '_productionApiBaseUrl';

  static const apiBaseUrl = _productionApiBaseUrl;

  static const isDevApp = apiBaseUrl == _devApiBaseUrl;

  static const defaultDioConnectTimeout = Duration(seconds: 5);
  static const defaultDioSendTimeout = Duration(seconds: 10);
  static const defaultDioReceiveTimeout = Duration(seconds: 30);

  static const apiHealthCheckPath = '/app/health';
  static const appInstallPath = '/constants/update_count';

  static late bool checkMsgConditionForUnauthorizedStatusCode = true;
  static late Duration? dioSendTimeoutS3Upload = const Duration(seconds: 60000);
  static late Duration? dioReceiveTimeoutS3Upload = Duration(seconds: 60000);
  static late bool useS3UploadSuccessChecks = true;
  static late bool clearMemoryCacheOnImageLoadError = true;
  static late bool useCachedImage = true;
}
