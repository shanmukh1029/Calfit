import 'package:calfit/data/models/models.dart';
import 'package:calfit/core/mongodb_config.dart';

class DailyEntryDao {
  final MongoDBClient mongoClient;
  DailyEntryDao(this.mongoClient);

  Future<List<DailyEntry>> getForDate(String date) async {
    final response = await mongoClient.get('/entries?date=$date');
    if (response != null && response['entries'] != null) {
      return (response['entries'] as List)
          .map((entry) => DailyEntry.fromMap(entry))
          .toList();
    }
    return [];
  }

  Future<List<DailyEntry>> getForDateAndUser(String date, String userId) async {
    final response = await mongoClient.get('/entries?date=$date&userId=$userId');
    if (response != null && response['entries'] != null) {
      return (response['entries'] as List)
          .map((entry) => DailyEntry.fromMap(entry))
          .toList();
    }
    return [];
  }

  Future<String?> insert(DailyEntry entry) async {
    final response = await mongoClient.post('/entries', entry.toMap());
    if (response != null && response['entry'] != null) {
      return response['entry']['_id'];
    }
    return null;
  }

  Future<bool> update(DailyEntry entry) async {
    if (entry.id == null) return false;
    final response = await mongoClient.put('/entries/${entry.id}', entry.toMap());
    return response != null;
  }

  Future<bool> delete(String id) async {
    return await mongoClient.delete('/entries/$id');
  }
}
