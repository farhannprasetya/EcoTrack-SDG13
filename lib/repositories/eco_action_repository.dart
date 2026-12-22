
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/eco_action.dart';

class EcoActionRepository {
  final SupabaseClient _supabase;

  EcoActionRepository(this._supabase);

  // READ
  Future<List<EcoAction>> getActions() async {
    final userId = _supabase.auth.currentUser!.id;

    final response = await _supabase
        .from('aksi_hijau')
        .select('id, nama_aksi, kategori, catatan, tanggal')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => EcoAction.fromMap(item))
        .toList();
  }

  // CREATE
  Future<void> addAction(
    String title,
    String category,
    String note,
  ) async {
    await _supabase.from('aksi_hijau').insert({
      'nama_aksi': title,
      'kategori': category,
      'catatan': note,
    });
  }

  // UPDATE
  Future<void> updateAction(
    int id,
    String title,
    String category,
    String note,
  ) async {
    final userId = _supabase.auth.currentUser!.id;

    await _supabase
        .from('aksi_hijau')
        .update({
          'nama_aksi': title,
          'kategori': category,
          'catatan': note,
        })
        .eq('id', id)
        .eq('user_id', userId);
  }

  // DELETE
  Future<void> deleteAction(int id) async {
    final userId = _supabase.auth.currentUser!.id;

    await _supabase
        .from('aksi_hijau')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
  }
  // LOGOUT
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
