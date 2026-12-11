import 'dart:convert';

import 'package:http/http.dart' as http;
import '../model/hero_item.dart';

class HeroApiService {
  HeroApiService({http.Client? client, String? projectUrl, String? publishableKey})
      : _client = client ?? http.Client(),
        projectUrl = projectUrl ?? const String.fromEnvironment('SUPABASE_URL'),
        publishableKey = publishableKey ??
            const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  final http.Client _client;
  final String projectUrl;
  final String publishableKey;

  // RETO UD3 A1: GET HTTPS, cabeceras, estado, lista JSON y HeroItem.fromJson.
  Future<List<HeroItem>> fetchCatalog() async {

    // Verificamos que la app se ejecuto con el comando requerido.
    if (projectUrl.isEmpty || publishableKey.isEmpty) {
      throw Exception('URL o clave no configurada');
    }

    // Construimos la URI de forma segura con el select(solo con los campos que usamos) y order(para ordenar alfabeticamente)
    final uri = Uri.parse(projectUrl).replace(
      path: '/rest/v1/hero_extras',
      queryParameters: const {
        'select': 'hero_id,nombre,imagen_url,estadisticas,team,extra_info',
        'order': 'nombre.asc,hero_id.asc',
      }
    );

    // Peticion GET HTTPS con clave y limite de 8 segundos.
    final response = await _client.get(
      uri,
      headers: {
        'apikey': publishableKey,
        'Accept': 'application/json',
      }
    ).timeout(const Duration(seconds: 8));

    // Comprobamos codigo HTTP 200; cualquier otro estado es un error.
    if (response.statusCode != 200) {
      throw Exception('No se pudo cargar el catálogo: ${response.statusCode}');
    }

    // Decodificamos bodyBytes como UTF-8, antes de parsear el JSON.
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw Exception('Se esperaba una lista JSON');
    }

    // Validamos y convertimos cada fila con HeroItem.fromJson; si llega [] devuelve lista vacía sin error.
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw Exception('Elemento JSON con formato inválido');
      }
      return HeroItem.fromJson(item);
    }).toList();

  }
  void close() => _client.close();

}
