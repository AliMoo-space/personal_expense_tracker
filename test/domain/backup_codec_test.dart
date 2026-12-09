import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/core/errors/failures.dart';
import 'package:personal_expense_tracker/domain/services/backup_codec.dart';

/// A minimal but complete valid backup document, as plain JSON maps.
Map<String, dynamic> sampleBackupJson() => <String, dynamic>{
  'app': 'personal_expense_tracker',
  'schemaVersion': 1,
  'exportedAt': '2026-12-09T10:00:00.000',
  'settings': <String, dynamic>{
    'currencyCode': 'EGP',
    'languageCode': 'ar',
    'themeMode': 'system',
    'biometricLockEnabled': false,
  },
  'periods': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'name': 'Jan',
      'startDate': '2026-01-05T00:00:00.000',
      'endDate': '2026-02-11T00:00:00.000',
      'openingBalanceMinor': 1000000,
      'closingBalanceMinor': 1600000,
      'status': 'closed',
      'notes': null,
      'createdAt': '2026-01-05T00:00:00.000',
      'closedAt': '2026-02-11T00:00:00.000',
    },
    <String, dynamic>{
      'id': 2,
      'name': 'Feb',
      'startDate': '2026-02-12T00:00:00.000',
      'endDate': null,
      'openingBalanceMinor': 1600000,
      'closingBalanceMinor': null,
      'status': 'active',
      'notes': null,
      'createdAt': '2026-02-12T00:00:00.000',
      'closedAt': null,
    },
  ],
  'transactions': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'type': 'income',
      'amountMinor': 1000000,
      'categoryId': 11,
      'periodId': 1,
      'title': 'Salary',
      'description': null,
      'date': '2026-01-06T00:00:00.000',
      'time': null,
      'paymentMethodId': 1,
      'notes': null,
      'createdAt': '2026-01-06T00:00:00.000',
      'updatedAt': '2026-01-06T00:00:00.000',
    },
    <String, dynamic>{
      'id': 2,
      'type': 'expense',
      'amountMinor': 400000,
      'categoryId': 1,
      'periodId': 1,
      'title': 'Groceries',
      'description': 'Weekly shop',
      'date': '2026-01-07T00:00:00.000',
      'time': '18:30',
      'paymentMethodId': null,
      'notes': null,
      'createdAt': '2026-01-07T00:00:00.000',
      'updatedAt': '2026-01-07T00:00:00.000',
    },
  ],
  'categories': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'name': 'Food',
      'type': 'expense',
      'icon': 'food',
      'color': 123,
      'isDefault': true,
      'createdAt': '2026-01-05T00:00:00.000',
    },
    <String, dynamic>{
      'id': 11,
      'name': 'Salary',
      'type': 'income',
      'icon': 'work',
      'color': 456,
      'isDefault': true,
      'createdAt': '2026-01-05T00:00:00.000',
    },
  ],
  'budgets': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'periodId': 1,
      'categoryId': 1,
      'limitMinor': 500000,
      'createdAt': '2026-01-05T00:00:00.000',
    },
  ],
  'savingsGoals': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'name': 'Phone',
      'targetMinor': 2000000,
      'savedMinor': 500000,
      'targetDate': null,
      'icon': null,
      'createdAt': '2026-01-05T00:00:00.000',
    },
  ],
  'goalMovements': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'goalId': 1,
      'type': 'deposit',
      'amountMinor': 500000,
      'note': null,
      'createdAt': '2026-01-06T00:00:00.000',
    },
  ],
  'recurringTransactions': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'type': 'expense',
      'title': 'Rent',
      'amountMinor': 300000,
      'categoryId': 1,
      'paymentMethodId': null,
      'frequency': 'monthly',
      'startDate': '2026-01-05T00:00:00.000',
      'endDate': null,
      'isActive': true,
      'lastGeneratedDate': '2026-01-05T00:00:00.000',
      'createdAt': '2026-01-05T00:00:00.000',
    },
  ],
  'recurringOccurrences': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'recurringId': 1,
      'dueDate': '2026-01-05T00:00:00.000',
      'transactionId': null,
    },
  ],
  'paymentMethods': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'name': 'Cash',
      'type': 'cash',
      'isActive': true,
      'createdAt': '2026-01-05T00:00:00.000',
    },
  ],
  'appSettings': <Map<String, dynamic>>[],
};

void main() {
  test('round trip preserves every section and value', () {
    final decoded = BackupCodec.decode(jsonEncode(sampleBackupJson()));
    expect(decoded.schemaVersion, 1);
    expect(decoded.periods.length, 2);
    expect(decoded.transactions.length, 2);
    expect(decoded.categories.length, 2);
    expect(decoded.budgets.length, 1);
    expect(decoded.savingsGoals.length, 1);
    expect(decoded.goalMovements.length, 1);
    expect(decoded.recurringTransactions.length, 1);
    expect(decoded.recurringOccurrences.length, 1);
    expect(decoded.paymentMethods.length, 1);
    expect(decoded.settings['currencyCode'], 'EGP');
    expect(decoded.periods.first['openingBalanceMinor'], 1000000);
    expect(decoded.transactions[1]['title'], 'Groceries');
    // Re-encoding the decoded document is stable.
    final again = BackupCodec.decode(BackupCodec.encode(decoded));
    expect(again.transactions.length, 2);
    expect(again.periods.first['status'], 'closed');
  });

  test('not JSON is rejected', () {
    expect(
      () => BackupCodec.decode('this is not json'),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'backup_invalid',
        ),
      ),
    );
  });

  test('a newer schema version is rejected', () {
    final json = sampleBackupJson()..['schemaVersion'] = 2;
    expect(
      () => BackupCodec.decode(jsonEncode(json)),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'backup_unsupported_version',
        ),
      ),
    );
  });

  test('a missing section is rejected', () {
    final json = sampleBackupJson()..remove('categories');
    expect(
      () => BackupCodec.decode(jsonEncode(json)),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'backup_invalid',
        ),
      ),
    );
  });

  test('a transaction pointing at a missing category is rejected', () {
    final json = sampleBackupJson();
    (json['transactions'] as List)[0]['categoryId'] = 999;
    expect(
      () => BackupCodec.decode(jsonEncode(json)),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'backup_broken_reference',
        ),
      ),
    );
  });

  test('a zero amount is rejected', () {
    final json = sampleBackupJson();
    (json['transactions'] as List)[0]['amountMinor'] = 0;
    expect(
      () => BackupCodec.decode(jsonEncode(json)),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'backup_invalid',
        ),
      ),
    );
  });

  test('an unknown transaction type is rejected', () {
    final json = sampleBackupJson();
    (json['transactions'] as List)[0]['type'] = 'gift';
    expect(
      () => BackupCodec.decode(jsonEncode(json)),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'backup_invalid',
        ),
      ),
    );
  });

  test('two active periods are rejected', () {
    final json = sampleBackupJson();
    (json['periods'] as List)[0]['status'] = 'active';
    expect(
      () => BackupCodec.decode(jsonEncode(json)),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'backup_invalid',
        ),
      ),
    );
  });

  test('a bad date is rejected', () {
    final json = sampleBackupJson();
    (json['periods'] as List)[0]['startDate'] = 'not-a-date';
    expect(
      () => BackupCodec.decode(jsonEncode(json)),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'backup_invalid',
        ),
      ),
    );
  });

  test('duplicate ids are rejected', () {
    final json = sampleBackupJson();
    (json['categories'] as List).add(
      Map<String, dynamic>.from(
        (json['categories'] as List)[0] as Map<String, dynamic>,
      ),
    );
    expect(
      () => BackupCodec.decode(jsonEncode(json)),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'backup_invalid',
        ),
      ),
    );
  });
}
