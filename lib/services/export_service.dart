import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:calfit/core/date.dart';
import 'package:calfit/data/db/app_database.dart';

final exportServiceProvider = Provider<ExportService>((ref) {
  return ExportService(ref);
});

class ExportService {
  final Ref _ref;
  ExportService(this._ref);

  Future<bool> exportCsv() async {
    try {
      final Database db = await _ref.read(databaseProvider.future);
      final dates = List.generate(
        60,
        (i) => isoDate(DateTime.now().subtract(Duration(days: i))),
      );
      final buffer = StringBuffer();
      buffer.writeln('id,date,timestamp,food_barcode,name,brand,qty,grams,calories_total,meal_type,notes,photo_path');

      for (final d in dates) {
        final rows = await db.query('daily_entry', where: 'date = ?', whereArgs: [d]);
        for (final r in rows) {
          buffer.writeln([
            r['id'],
            r['date'],
            r['timestamp'],
            r['food_barcode'] ?? '',
            _csvEscape(r['name']?.toString() ?? ''),
            _csvEscape(r['brand']?.toString() ?? ''),
            r['qty'],
            r['grams'] ?? '',
            r['calories_total'],
            r['meal_type'],
            _csvEscape(r['notes']?.toString() ?? ''),
            _csvEscape(r['photo_path']?.toString() ?? ''),
          ].join(','));
        }
      }

      final downloads = await getDownloadsDirectory();
      final dir = Directory(p.join(downloads!.path, 'CalFit'));
      if (!await dir.exists()) await dir.create(recursive: true);
      final file = File(p.join(dir.path, 'export-${DateTime.now().millisecondsSinceEpoch}.csv'));
      await file.writeAsString(buffer.toString());
      return true;
    } catch (_) {
      return false;
    }
  }

  String _csvEscape(String v) {
    if (v.contains(',') || v.contains('"') || v.contains('\n')) {
      final escaped = v.replaceAll('"', '""');
      return '"$escaped"';
    }
    return v;
  }
}
