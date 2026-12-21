import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import '../models/country.dart';

class Atlas {
  final Dio client;
  Atlas(this.client);
  Future<List<Country>> read() async {
    final list =
        jsonDecode(await rootBundle.loadString('assets/atlas.json')) as List;
    return list.map((item) => Country.fromJson(item)).toList();
  }

  Future<Map<String, int>> population() async {
    try {
      final response = await client.get(
        'https://api.worldbank.org/v2/country/all/indicator/SP.POP.TOTL?format=json&date=2024&per_page=400',
      );
      final data = response.data is String
          ? jsonDecode(response.data)
          : response.data;
      final rows = data[1] as List;
      final entries = rows
          .where((row) => row['value'] is int)
          .map((row) => Population.fromJson(row));
      return {for (final item in entries) item.iso: item.count};
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError =>
          'No connection. Check your internet.',
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout => 'The request timed out.',
        DioExceptionType.badResponse =>
          'World Bank server error (${e.response?.statusCode}).',
        _ => 'Could not reach the World Bank.',
      };
    } catch (_) {
      throw 'Unexpected population data.';
    }
  }
}
