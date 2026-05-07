// import 'package:cloud_firestore/cloud_firestore.dart';

// class RequestModel {
//   String id;
//   String name;
//   String method;
//   String url;
//   String collectionName;

//   Map<String, String> headers;
//   String body;

//   DateTime? timestamp;

//   RequestModel({
//     required this.id,
//     required this.name,
//     required this.method,
//     required this.url,
//     required this.collectionName,
//     required this.headers,
//     required this.body,
//     this.timestamp,
//   });

//   // TO MAP
//   Map<String, dynamic> toMap() {
//     return {
//       'id': id,
//       'name': name,
//       'method': method,
//       'url': url,
//       'collectionName': collectionName,
//       'headers': headers,
//       'body': body,
//       'timestamp': timestamp,
//     };
//   }

//   // FROM MAP
//   factory RequestModel.fromMap(Map<String, dynamic> map) {
//     return RequestModel(
//       id: map['id'] ?? '',
//       name: map['name'] ?? '',
//       method: map['method'] ?? 'GET',
//       url: map['url'] ?? '',
//       collectionName: map['collectionName'] ?? 'Default',
//       headers: Map<String, String>.from(map['headers'] ?? {}),
//       body: map['body'] ?? '',
//       timestamp: map['timestamp'] != null
//           ? (map['timestamp'] as Timestamp).toDate()
//           : null,
//     );
//   }

//   // EMPTY
//   factory RequestModel.empty() {
//     return RequestModel(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       name: 'New Request',
//       method: 'GET',
//       url: '',
//       collectionName: 'Default',
//       headers: {},
//       body: '',
//       timestamp: DateTime.now(),
//     );
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';

class RequestModel {
  String id;
  String name;
  String method;
  String url;
  String collectionName;
  Map<String, String> headers;
  String body;
  DateTime? timestamp;

  RequestModel({
    required this.id,
    required this.name,
    required this.method,
    required this.url,
    required this.collectionName,
    required this.headers,
    required this.body,
    this.timestamp,
  });

  // TO MAP (SAFE FIRESTORE FORMAT)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'method': method,
      'url': url,
      'collectionName': collectionName,
      'headers': headers,
      'body': body,
      'timestamp': timestamp != null
          ? Timestamp.fromDate(timestamp!)
          : FieldValue.serverTimestamp(),
    };
  }

  // FROM MAP
  factory RequestModel.fromMap(Map<String, dynamic> map) {
    return RequestModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      method: map['method'] ?? 'GET',
      url: map['url'] ?? '',
      collectionName: map['collectionName'] ?? 'Default',
      headers: Map<String, String>.from(map['headers'] ?? {}),
      body: map['body'] ?? '',
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] as Timestamp).toDate()
          : null,
    );
  }

  // EMPTY MODEL (SAFE FOR "CREATE NEW SERVICE")
  factory RequestModel.empty() {
    return RequestModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'New Request',
      method: 'GET',
      url: '',
      collectionName: 'Default',
      headers: {},
      body: '',
      timestamp: DateTime.now(),
    );
  }
}