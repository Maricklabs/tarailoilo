class ContentfulConfig {
  static const spaceId = String.fromEnvironment('CONTENTFUL_SPACE_ID');

  static const accessToken = String.fromEnvironment('CONTENTFUL_TOKEN');
  static const environment = String.fromEnvironment(
    'CONTENTFUL_ENV',
    defaultValue: 'master',
  );

  static const placeContentType = String.fromEnvironment(
    'CONTENTFUL_PLACE_TYPE',
    defaultValue: 'landmark',
  );

  static bool get isConfigured => spaceId.isNotEmpty && accessToken.isNotEmpty;
}
