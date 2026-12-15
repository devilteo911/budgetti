import 'dart:convert';

import 'package:budgetti/core/services/pocketbase_sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocketbase/pocketbase.dart' as pb;

/// A pull reads a collection a page at a time, as `getFullList` does, and tells
/// the caller how many rows it has so far (the first-sync display's figure).
void main() {
  /// A server that holds [total] rows and answers pages of [cap] at most.
  ({PocketBaseSyncClient client, List<int> asked}) server(
    int total, {
    int cap = 500,
  }) {
    final asked = <int>[];
    final mock = MockClient((req) async {
      final page = int.parse(req.url.queryParameters['page']!);
      final perPage = int.parse(req.url.queryParameters['perPage']!);
      final size = perPage < cap ? perPage : cap;
      asked.add(page);
      final from = (page - 1) * size;
      final n = (total - from).clamp(0, size);
      return http.Response(
        jsonEncode({
          'page': page,
          'perPage': size,
          'totalItems': -1,
          'totalPages': -1,
          'items': [
            for (var i = from; i < from + n; i++)
              {'id': 'r$i', 'collectionName': 'transactions'},
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final client = PocketBaseSyncClient(
      pb.PocketBase('http://pb.test', httpClientFactory: () => mock),
    );
    return (client: client, asked: asked);
  }

  test('1201 rows come in three pages, counted as they arrive', () async {
    final s = server(1201);
    final seen = <int>[];
    final rows = await s.client.listChanges(
      'transactions',
      DateTime.utc(1970),
      onPage: seen.add,
    );
    expect(rows.length, 1201);
    expect(seen, [500, 1000, 1201]);
    expect(s.asked, [1, 2, 3]);
  });

  test('exactly one full page costs one empty page to be sure', () async {
    final s = server(500);
    final seen = <int>[];
    await s.client.listChanges(
      'transactions',
      DateTime.utc(1970),
      onPage: seen.add,
    );
    expect(seen, [500, 500]);
    expect(s.asked, [1, 2]);
  });

  test(
    'a server that caps the page below 500 is not read as the end',
    () async {
      final s = server(450, cap: 200);
      final rows = await s.client.listChanges(
        'transactions',
        DateTime.utc(1970),
      );
      expect(rows.length, 450);
      expect(s.asked, [1, 2, 3]);
    },
  );
}
