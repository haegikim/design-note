import 'package:dio/dio.dart';

class ExportRepository {
  final Dio dio;

  ExportRepository(this.dio);

  Future<String> downloadCsv() async {
    final response = await dio.get(
      '/export/csv',
      options: Options(
        responseType: ResponseType.plain,
        headers: {'Accept': 'text/csv'},
      ),
    );
    return response.data as String;
  }
}

