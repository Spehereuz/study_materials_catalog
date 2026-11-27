/// Готові зображення для фото профілю (FR-06). Власні файли у Firebase
/// Storage з'являться в ЛР6, а поки фото задається HTTPS-посиланням.
abstract final class AppAvatars {
  static const _base = 'https://api.dicebear.com/9.x';

  static const presets = [
    '$_base/notionists/png?seed=Felix&size=256',
    '$_base/notionists/png?seed=Oliver&size=256',
    '$_base/lorelei/png?seed=Sasha&size=256',
    '$_base/lorelei/png?seed=Maria&size=256',
    '$_base/thumbs/png?seed=Aneka&size=256',
    '$_base/thumbs/png?seed=Leo&size=256',
    '$_base/shapes/png?seed=Lviv&size=256',
    '$_base/shapes/png?seed=Kyiv&size=256',
  ];
}
