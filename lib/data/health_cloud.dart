import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import 'local_store.dart';

abstract class HealthCloud {
  Future<String> connect();
  Future<HealthItem> push(HealthItem item);
  Future<List<HealthItem>> fetch();
}

class FirebaseCloud implements HealthCloud {
  FirebaseAuth? _auth;
  late DocumentReference<Map<String, dynamic>> _user;
  Future<String>? _connecting;

  @override
  Future<String> connect() =>
      _connecting ??= _connect().whenComplete(() => _connecting = null);

  Future<String> _connect() async {
    if (_auth == null) {
      final options = DefaultFirebaseOptions.currentPlatform;
      await Firebase.initializeApp(options: options);
      // Separate persistence keeps registered sessions out of anonymous sync.
      const name = 'healthmama-offline';
      final app = Firebase.apps.any((a) => a.name == name)
          ? Firebase.app(name)
          : await Firebase.initializeApp(name: name, options: options);
      _auth = FirebaseAuth.instanceFor(app: app);
    }
    final auth = _auth!;
    final user =
        await auth.authStateChanges().first ??
        (await auth.signInAnonymously()).user;
    if (user == null || !user.isAnonymous) {
      throw StateError('Anonymous session required');
    }
    _user = FirebaseFirestore.instanceFor(app: auth.app)
        .collection('users')
        .doc(user.uid);
    return user.uid;
  }

  @override
  Future<HealthItem> push(HealthItem item) {
    final ref = _user.collection(item.kind).doc(item.id);
    return ref.firestore.runTransaction((tx) async {
      final snapshot = await tx.get(ref);
      if (snapshot.exists) {
        final current = HealthItem.read(
          item.key,
          snapshot.data()!,
          remote: true,
        );
        if (current.revision != item.base) return current;
      } else if (item.base != null) {
        throw StateError('Cloud entry missing');
      }
      tx.set(ref, item.toJson());
      return item.withBase(item.revision);
    });
  }

  @override
  Future<List<HealthItem>> fetch() async {
    final items = <HealthItem>[];
    for (final kind in collections) {
      final result = await _user
          .collection(kind)
          .get(const GetOptions(source: Source.server));
      for (final doc in result.docs) {
        items.add(HealthItem.read('$kind/${doc.id}', doc.data(), remote: true));
      }
    }
    return items;
  }
}
