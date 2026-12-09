import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/reading_item_model.dart';
import 'collection_repository.dart';

/// The shelf on MockAPI: https://{Env.host}{Env.apiBasePath}/books (R8).
///
/// GET    /books        200 + list
/// GET    /books/{id}   200 + item
/// POST   /books        201 + created item   (Content-Type: application/json)
/// PUT    /books/{id}   200 + updated item
/// DELETE /books/{id}   200 or 204
class HttpCollectionRepository implements CollectionRepository {
  HttpCollectionRepository(this._apiClient, {required String basePath})
    : _resource = '$basePath/books';

  final ApiClient _apiClient;
  final String _resource;

  ReadingItemModel _parseItem(Object? json, String operation) {
    try {
      if (json is! Map) {
        throw const FormatException('expected an object');
      }

      return ReadingItemModel.fromJson(Map<String, dynamic>.from(json));
    } on FormatException catch (error) {
      // R15: resource + field in the message, e.g.
      // "books (getAll): Invalid field: pagesRead".
      throw BadResponseException('books ($operation): ${error.message}');
    }
  }

  @override
  Future<List<ReadingItemModel>> getAll() async {
    final response = await _apiClient.get(_resource, authenticated: true);

    if (response is! List) {
      throw const BadResponseException('books (getAll): expected a list');
    }

    return List<ReadingItemModel>.unmodifiable(
      response.map((item) => _parseItem(item, 'getAll')),
    );
  }

  @override
  Future<ReadingItemModel> getById(String id) async {
    final response = await _apiClient.get(
      '$_resource/$id',
      authenticated: true,
    );

    return _parseItem(response, 'getById');
  }

  @override
  Future<ReadingItemModel> create(ReadingItemModel item) async {
    final response = await _apiClient.post(
      _resource,
      body: item.toApiJson(),
      authenticated: true,
    );

    return _parseItem(response, 'create');
  }

  @override
  Future<ReadingItemModel> update(ReadingItemModel item) async {
    final response = await _apiClient.put(
      '$_resource/${item.id}',
      body: item.toApiJson(),
      authenticated: true,
    );

    return _parseItem(response, 'update');
  }

  @override
  Future<void> delete(String id) async {
    await _apiClient.delete('$_resource/$id', authenticated: true);
  }
}
