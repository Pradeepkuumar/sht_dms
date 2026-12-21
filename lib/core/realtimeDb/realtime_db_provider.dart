import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';

class RealtimeDbProvider extends GetxService {
  late FirebaseDatabase _database;

  static const String clientConfigNode = "SHT_DMS";

  Future<RealtimeDbProvider> init() async {
    _database = FirebaseDatabase.instance;
    return this;
  }

  /// Looks up the base URL configured for [clientCode] under [clientConfigNode].
  /// Returns null if the client code does not exist in Firebase.
  Future<String?> getBaseUrlForClientCode(String clientCode) async {
    final snapshot = await ref("$clientConfigNode/$clientCode").get();
    if (snapshot.exists && snapshot.value is String) {
      return snapshot.value as String;
    }
    return null;
  }

  DatabaseReference ref(String path) => _database.ref(path);
  Future<void> write(String path, Object? value) => ref(path).set(value);

  Future<void> update(String path, Map<String, Object?> value) =>
      ref(path).update(value);

  Future<DataSnapshot> read(String path) async => (await ref(path).get());

  Stream<DatabaseEvent> onValue(String path) => ref(path).onValue;

  Future<void> remove(String path) => ref(path).remove();
}