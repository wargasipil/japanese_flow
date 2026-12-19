/// True in the preview build (`--dart-define=JF_PREVIEW=true`): the web
/// build used for screenshots, which opens screens from the URL and shows
/// the Android-only parts with a fake Android side.
const kPreview = bool.fromEnvironment('JF_PREVIEW');
