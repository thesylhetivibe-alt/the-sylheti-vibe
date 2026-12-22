import 'package:supabase_flutter/supabase_flutter.dart';

class ContentService {
  final SupabaseClient client;
  ContentService(this.client);

  Future<List<Map<String, dynamic>>> getArtists() async =>
      List<Map<String, dynamic>>.from(await client.from('artists').select().order('name_bn'));

  Future<List<Map<String, dynamic>>> getPublishedSongs({String? artistId}) async {
    var query = client.from('songs').select().eq('is_published', true);
    if (artistId != null) query = query.eq('artist_id', artistId);
    return List<Map<String, dynamic>>.from(await query.order('created_at', ascending: false));
  }

  Future<Map<String, dynamic>?> getRadio() async {
    final rows = await client.from('radio_settings').select().eq('id', 1).limit(1);
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }
}
