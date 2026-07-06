import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../models/vpn_profile_model.dart';
import '../../models/vpn_server_model.dart';

class SyncService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<VpnProfileModel>> getProfiles() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await _supabase
        .from('vpn_profiles')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return response.map((json) => VpnProfileModel.fromJson(json)).toList();
  }

  Future<VpnProfileModel?> createProfile({
    required String name,
    String? serverId,
    String protocol = 'wireguard',
    Map<String, dynamic> configData = const {},
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;

    final response = await _supabase
        .from('vpn_profiles')
        .insert({
          'id': const Uuid().v4(),
          'user_id': userId,
          'name': name,
          'server_id': serverId,
          'protocol': protocol,
          'config_data': configData,
          'is_favorite': false,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .select()
        .maybeSingle();

    if (response == null) return null;
    return VpnProfileModel.fromJson(response);
  }

  Future<VpnProfileModel?> updateProfile(VpnProfileModel profile) async {
    final response = await _supabase
        .from('vpn_profiles')
        .update({
          'name': profile.name,
          'server_id': profile.serverId,
          'protocol': profile.protocol,
          'config_data': profile.configData,
          'is_favorite': profile.isFavorite,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', profile.id)
        .select()
        .maybeSingle();

    if (response == null) return null;
    return VpnProfileModel.fromJson(response);
  }

  Future<void> deleteProfile(String profileId) async {
    await _supabase.from('vpn_profiles').delete().eq('id', profileId);
  }

  Future<void> duplicateProfile(String profileId) async {
    final original = await _supabase
        .from('vpn_profiles')
        .select()
        .eq('id', profileId)
        .maybeSingle();

    if (original == null) return;

    await createProfile(
      name: '${original['name']} (Copy)',
      serverId: original['server_id'],
      protocol: original['protocol'],
      configData: Map<String, dynamic>.from(original['config_data']),
    );
  }

  Future<String> exportProfile(VpnProfileModel profile) async {
    final exportData = {
      'version': '1.0',
      'type': 'monvpn',
      'profile': {
        'name': profile.name,
        'protocol': profile.protocol,
        'config': profile.configData,
      },
      'exported_at': DateTime.now().toIso8601String(),
    };

    return jsonEncode(exportData);
  }

  Future<String> exportProfileToFile(VpnProfileModel profile) async {
    final jsonData = await exportProfile(profile);
    final directory = await getApplicationDocumentsDirectory();
    final fileName = '${profile.name.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.monvpn';
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(jsonData);
    return file.path;
  }

  Future<VpnProfileModel?> importProfile(String jsonData) async {
    try {
      final data = jsonDecode(jsonData) as Map<String, dynamic>;

      if (data['type'] != 'monvpn') {
        throw Exception('Invalid profile format');
      }

      final profileData = data['profile'] as Map<String, dynamic>;

      return await createProfile(
        name: profileData['name'] as String,
        protocol: profileData['protocol'] as String? ?? 'wireguard',
        configData: Map<String, dynamic>.from(profileData['config'] as Map),
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> toggleFavorite(String profileId, bool isFavorite) async {
    await _supabase.from('vpn_profiles').update({
      'is_favorite': isFavorite,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', profileId);
  }

  Future<List<VpnServerModel>> getServers() async {
    final response = await _supabase
        .from('vpn_servers')
        .select()
        .eq('is_active', true)
        .order('country', ascending: true);

    return response.map((json) => VpnServerModel.fromJson(json)).toList();
  }

  Future<List<VpnServerModel>> searchServers(String query) async {
    final response = await _supabase
        .from('vpn_servers')
        .select()
        .eq('is_active', true)
        .or('name.ilike.%$query%,country.ilike.%$query%,city.ilike.%$query%')
        .order('country', ascending: true);

    return response.map((json) => VpnServerModel.fromJson(json)).toList();
  }

  Future<List<VpnServerModel>> getFavoriteServers() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return [];

    final favorites = await _supabase
        .from('user_favorites')
        .select('server_id')
        .eq('user_id', userId);

    if (favorites.isEmpty) return [];

    final serverIds = favorites.map((f) => f['server_id']).toList();

    final response = await _supabase
        .from('vpn_servers')
        .select()
        .inFilter('id', serverIds)
        .eq('is_active', true);

    return response.map((json) => VpnServerModel.fromJson(json)).toList();
  }

  Future<void> addFavoriteServer(String serverId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    await _supabase.from('user_favorites').insert({
      'id': const Uuid().v4(),
      'user_id': userId,
      'server_id': serverId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> removeFavoriteServer(String serverId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    await _supabase
        .from('user_favorites')
        .delete()
        .eq('user_id', userId)
        .eq('server_id', serverId);
  }

  Future<bool> isServerFavorite(String serverId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return false;

    final response = await _supabase
        .from('user_favorites')
        .select()
        .eq('user_id', userId)
        .eq('server_id', serverId)
        .maybeSingle();

    return response != null;
  }
}

final syncServiceProvider = Provider<SyncService>((ref) => SyncService());

final profilesProvider = FutureProvider<List<VpnProfileModel>>((ref) async {
  return ref.watch(syncServiceProvider).getProfiles();
});

final serversProvider = FutureProvider<List<VpnServerModel>>((ref) async {
  return ref.watch(syncServiceProvider).getServers();
});

final favoriteServersProvider = FutureProvider<List<VpnServerModel>>((ref) async {
  return ref.watch(syncServiceProvider).getFavoriteServers();
});
