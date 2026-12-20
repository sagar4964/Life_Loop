import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../posts/post.dart';
import 'plan.dart';

abstract class PlanStore {
  Future<List<LearningPlan>?> read();
  Future<void> write(List<LearningPlan> plans);
}

class FilePlanStore implements PlanStore {
  FilePlanStore(this.directory, {required this.currentUser});

  final Directory directory;
  final PostAuthor currentUser;

  static Future<FilePlanStore> open({
    required PostAuthor currentUser,
  }) async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/lifeloop');
    await directory.create(recursive: true);
    return FilePlanStore(directory, currentUser: currentUser);
  }

  File get _file => File('${directory.path}/plans.json');

  @override
  Future<List<LearningPlan>?> read() async {
    if (await _file.exists()) {
      final data = jsonDecode(await _file.readAsString()) as Map;
      if (data['schemaVersion'] != 1) {
        throw const FormatException('Unsupported plans format');
      }
      return (data['plans'] as List)
          .map((p) => LearningPlan.fromJson(Map<String, dynamic>.from(p as Map)))
          .toList();
    }
    return null;
  }

  @override
  Future<void> write(List<LearningPlan> plans) async {
    await directory.create(recursive: true);
    final temporary = File('${_file.path}.tmp');
    await temporary.writeAsString(
      jsonEncode({
        'schemaVersion': 1,
        'plans': plans.map((p) => p.toJson()).toList(),
      }),
      flush: true,
    );
    await temporary.rename(_file.path);
  }
}

class MemoryPlanStore implements PlanStore {
  MemoryPlanStore({this.fail = false});

  List<dynamic>? data;
  bool fail;
  Completer<void>? gate;

  @override
  Future<List<LearningPlan>?> read() async => data
      ?.map((p) => LearningPlan.fromJson(Map<String, dynamic>.from(p as Map)))
      .toList();

  @override
  Future<void> write(List<LearningPlan> plans) async {
    if (gate != null) await gate!.future;
    if (fail) throw Exception('Simulated full disk');
    data = jsonDecode(jsonEncode(plans.map((p) => p.toJson()).toList())) as List;
  }
}
