import 'package:dio/dio.dart';
import 'package:potyretiradasapp/data/helpers/api_helper.dart';
import 'package:potyretiradasapp/data/models/autenticacao_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/api_service.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';

class AutenticacaoService {
  final Dio _client = ApiService.dio;
  Future<ResponseModel<AutenticacaoModel>> autenticar({
    required String usuario,
    required String senha,
  }) async {
    final result = await ApiHelper.request<AutenticacaoModel>(
      () => _client.post(
        '/auth/login',
        data: {'usuario': usuario, 'senha': senha},
      ),
      fromJson: (data) {
        return AutenticacaoModel.fromJson(
          (data as Map).cast<String, dynamic>(),
        );
      },
    );
    if (result is Success<AutenticacaoModel>) {
      final auth = result.data;
      await Prefs.saveString('accessToken', auth.token);
      await Prefs.saveString('usuarioId', auth.usuario.usuarioId);
      await Prefs.saveString('nome', auth.usuario.nome);
      await Prefs.saveString('login', auth.usuario.login);
      await Prefs.saveBool('administrador', auth.usuario.administrador);
      await Prefs.saveInt('unidadeId', auth.usuario.unidadeId);
      if (auth.expiraEm != null) {
        await Prefs.saveString('expiraEm', auth.expiraEm!.toIso8601String());
      }
    }
    return result;
  }

  Future<ResponseModel<void>> deslogar() async {
    try {
      await Prefs.deleteAll();
      return Success<void>(null);
    } catch (e) {
      return Failure<void>(errorMessage: 'Falha ao deslogar: $e');
    }
  }
}
