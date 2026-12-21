import 'package:get_storage/get_storage.dart';
import 'package:travex/data/profile_store.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/user_model.dart';
import 'package:travex/utils/Constantes.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/api_error_message.dart';
import 'package:travex/utils/requetes.dart';

class ProfileCall {
  final bool success;
  final String message;
  final UserModel? user;

  const ProfileCall({
    required this.success,
    required this.message,
    this.user,
  });
}

/// Profil de l’utilisateur connecté : lecture, mise à jour et photo.
class ProfileCtrl {
  ProfileCtrl({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  String? get _token {
    final raw = _storage.read(StockageKeys.tokenKey)?.toString().trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  UserModel? get currentUser {
    final map = asMap(_storage.read(StockageKeys.userKey));
    if (map == null) return null;
    return UserModel.fromJson(map);
  }

  /// L’API renvoie `/storage/...` ou parfois `http://localhost/...`.
  /// On ramène le chemin vers l’hôte actif, sans doubler `/storage/`.
  static String? mediaUrl(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return null;

    final uri = Uri.tryParse(value);
    if (uri != null && uri.hasScheme) {
      final base = Uri.tryParse(Constantes.activeServer);
      const localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
      if (base == null ||
          (!localHosts.contains(uri.host) && uri.host != base.host)) {
        return value;
      }
    }

    var path = (uri != null && uri.hasScheme) ? uri.path : value;
    path = path.replaceAll('\\', '/');
    while (path.startsWith('/')) {
      path = path.substring(1);
    }
    while (path.startsWith('storage/')) {
      path = path.substring(8);
    }
    if (path.isEmpty) return null;
    return '${Constantes.URL_IMAGES}$path';
  }

  /// Profil déjà enregistré sur l'appareil. L'API n'est pas appelée.
  Future<UserModel?> localUser() async {
    final stored = await ProfileStore.instance.read();
    if (stored != null) return stored;
    final legacy = currentUser;
    if (legacy != null) await ProfileStore.instance.save(legacy);
    return legacy;
  }

  /// [refresh] interroge l'API. Sinon le profil local est renvoyé tel quel.
  Future<ProfileCall> show({bool refresh = false}) async {
    final local = await localUser();
    if (!refresh && local != null) {
      return ProfileCall(
        success: true,
        message: 'Profil enregistré sur cet appareil.',
        user: local,
      );
    }

    final token = _token;
    if (token == null) {
      if (local != null) {
        return ProfileCall(
          success: true,
          message: 'Profil enregistré sur cet appareil.',
          user: local,
        );
      }
      return _guest();
    }

    final body = await getDataAllowErrorJson(Routes.apiProfile, token: token);
    final parsed = await _fromBody(body);
    if (parsed.success) return parsed;
    if (asMap(body) == null && local != null) {
      return ProfileCall(
        success: true,
        message: 'Profil enregistré sur cet appareil.',
        user: local,
      );
    }
    return parsed;
  }

  Future<ProfileCall> update(Map<String, dynamic> payload) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await putData(Routes.apiProfile, payload, token: token);
    return _fromHttp(response);
  }

  Future<ProfileCall> uploadAvatar(String filePath) async {
    final token = _token;
    print('[avatar] fichier=$filePath token=${token == null ? 'absent' : 'présent'}');
    if (token == null) return _guest();
    print('[avatar] POST ${Constantes.BASE_URL}${Routes.apiProfileAvatar} champ=avatar');
    final response = await postMultipart(
      Routes.apiProfileAvatar,
      fileField: 'avatar',
      filePath: filePath,
      token: token,
    );
    print(
      '[avatar] http=${response.httpStatus} status=${response.status} '
      'erreur=${response.errorMsg} corps=${response.data}',
    );
    final parsed = await _fromHttp(response);
    print(
      '[avatar] parsé success=${parsed.success} message=${parsed.message} '
      'userId=${parsed.user?.id} avatar=${parsed.user?.avatarUrl}',
    );
    return parsed;
  }

  Future<ProfileCall> deleteAvatar() async {
    final token = _token;
    if (token == null) return _guest();
    final response = await deleteData(Routes.apiProfileAvatar, token: token);
    return _fromHttp(response);
  }

  ProfileCall _guest() {
    return const ProfileCall(
      success: false,
      message: 'Connectez-vous pour modifier votre profil.',
    );
  }

  Future<void> _persist(UserModel user) async {
    await _storage.write(StockageKeys.userKey, user.toJson());
    await ProfileStore.instance.save(user);
  }

  Future<ProfileCall> _fromBody(dynamic body) async {
    final root = asMap(body);
    if (root == null) {
      return const ProfileCall(
        success: false,
        message: 'Impossible de joindre le serveur.',
      );
    }
    if (root['success'] == false) {
      return ProfileCall(success: false, message: _messageOf(root));
    }
    final user = _userOf(root);
    if (user == null) {
      return const ProfileCall(
        success: false,
        message: 'Profil introuvable.',
      );
    }
    await _persist(user);
    final message = root['message']?.toString().trim();
    return ProfileCall(
      success: true,
      message: message == null || message.isEmpty ? 'Profil à jour.' : message,
      user: user,
    );
  }

  Future<ProfileCall> _fromHttp(HttpResponse response) async {
    if (!response.status) {
      final root = asMap(response.data);
      final detailed = root == null ? null : _messageOf(root);
      return ProfileCall(
        success: false,
        message: detailed ?? ApiErrorMessages.fromResponse(response),
      );
    }
    return _fromBody(response.data);
  }

  UserModel? _userOf(Map<String, dynamic> root) {
    final data = asMap(root['data']);
    final user = asMap(data?['user']) ?? asMap(root['user']);
    if (user == null) return null;
    return UserModel.fromJson(user);
  }

  String _messageOf(Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      final text = first?.toString().trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    final message = body['message']?.toString().trim() ?? '';
    if (message.isNotEmpty) return message;
    return 'Action impossible pour le moment.';
  }
}
