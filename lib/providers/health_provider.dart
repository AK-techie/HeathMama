import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HealthProvider extends ChangeNotifier {
  final String userId;

  List<Map<String, String>> records = [];
  List<Map<String, String>> appointments = [];

  late final CollectionReference<Map<String, dynamic>> recordCollection;
  late final CollectionReference<Map<String, dynamic>> appointmentCollection;

  late final StreamSubscription recordSubscription;
  late final StreamSubscription appointmentSubscription;

  bool recordsLoading = true;
  bool appointmentsLoading = true;
  bool recordsFromCache = true;
  bool appointmentsFromCache = true;
  bool recordsPending = false;
  bool appointmentsPending = false;
  bool disposed = false;

  int pendingWrites = 0;
  String? errorMessage;

  HealthProvider(this.userId) {
    final user = FirebaseFirestore.instance
        .collection('users')
        .doc(userId);

    recordCollection = user.collection('records');
    appointmentCollection = user.collection('appointments');

    loadRecords();
    loadAppointments();
  }

  bool get isLoading =>
      recordsLoading || appointmentsLoading;

  String get syncStatus {
    if (errorMessage != null) {
      return 'Sync error';
    }

    if (isLoading) {
      return 'Loading data';
    }

    if (pendingWrites > 0 ||
        recordsPending ||
        appointmentsPending) {
      return 'Pending sync';
    }

    if (recordsFromCache || appointmentsFromCache) {
      return 'Showing cached data';
    }

    return 'Synced';
  }

  List<Map<String, String>> convertData(
      QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs.map((doc) {
      return {
        ...doc.data().map(
          (key, value) => MapEntry(key, value.toString()),
        ),
        'id': doc.id,
      };
    }).toList();
  }

  void loadRecords() {
    recordSubscription = recordCollection
        .snapshots(includeMetadataChanges: true)
        .listen((snapshot) {
      records = convertData(snapshot);
      recordsLoading = false;
      recordsFromCache = snapshot.metadata.isFromCache;
      recordsPending = snapshot.metadata.hasPendingWrites;
      refresh();
    }, onError: (Object error) {
      recordsLoading = false;
      errorMessage = 'Unable to load health records';
      refresh();
    });
  }

  void loadAppointments() {
    appointmentSubscription = appointmentCollection
        .snapshots(includeMetadataChanges: true)
        .listen((snapshot) {
      appointments = convertData(snapshot);
      appointmentsLoading = false;
      appointmentsFromCache = snapshot.metadata.isFromCache;
      appointmentsPending = snapshot.metadata.hasPendingWrites;
      refresh();
    }, onError: (Object error) {
      appointmentsLoading = false;
      errorMessage = 'Unable to load appointments';
      refresh();
    });
  }

  Map<String, String> cleanData(Map<String, String> data) {
    return Map<String, String>.from(data)..remove('id');
  }

  Future<void> saveChange(
      Future<void> Function() operation) async {
    pendingWrites++;
    errorMessage = null;
    refresh();

    try {
      await operation();
    } catch (e) {
      errorMessage = 'Unable to save changes';
    } finally {
      pendingWrites--;
      refresh();
    }
  }

  Future<void> addRecord(Map<String, String> record) {
    return saveChange(() async {
      await recordCollection.add(cleanData(record));
    });
  }

  Future<void> updateRecord(
      String id, Map<String, String> record) {
    return saveChange(() async {
      await recordCollection.doc(id).update(cleanData(record));
    });
  }

  Future<void> deleteRecord(String id) {
    return saveChange(() async {
      await recordCollection.doc(id).delete();
    });
  }

  Future<void> addAppointment(
      Map<String, String> appointment) {
    return saveChange(() async {
      await appointmentCollection.add(cleanData(appointment));
    });
  }

  Future<void> updateAppointment(
      String id, Map<String, String> appointment) {
    return saveChange(() async {
      await appointmentCollection
          .doc(id)
          .update(cleanData(appointment));
    });
  }

  Future<void> deleteAppointment(String id) {
    return saveChange(() async {
      await appointmentCollection.doc(id).delete();
    });
  }

  void refresh() {
    if (!disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    disposed = true;
    recordSubscription.cancel();
    appointmentSubscription.cancel();
    super.dispose();
  }
}