/// Параметри проєкту Supabase, де зберігаються файли (Supabase Storage).
/// Publishable-ключ призначений для клієнтських застосунків, як і
/// параметри у `firebase_options.dart`: доступ обмежують політики
/// Storage (див. `supabase/storage.sql`).
abstract final class SupabaseOptions {
  static const url = 'https://mkzbmhgdlpvsaqfonqno.supabase.co';
  static const publishableKey =
      'sb_publishable_jzd2VO5V4bz7x0M5CnZ1Qw_ZEy4JgUm';
  static const bucket = 'study-materials';
}
