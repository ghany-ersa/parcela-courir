import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:parcela_courir/models/package.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/screens/package_detail_screen.dart';
import 'package:parcela_courir/screens/package_list_screen.dart';

import 'helpers/app_harness.dart';
import 'helpers/fakes.dart';

const _search = ValueKey('package-search');

Finder _card(String id) {
  return find.byKey(ValueKey('package-card-$id'));
}

Finder _filter(String value) {
  return find.byKey(ValueKey('package-filter-$value'));
}

// Controlled package data for widget testing.
const _packages = [
  Package(
    id: 'a1',
    trackingNo: 'PCL-101',
    recipientName: 'Aditya Pratama',
    address: 'Jl. Veteran, Malang',
    courierId: 'courier-1',
    status: PackageStatus.created,
  ),

  Package(
    id: 'a2',
    trackingNo: 'PCL-102',
    recipientName: 'Nabila Putri',
    address: 'Jl. Ijen, Malang',
    courierId: 'courier-1',
    status: PackageStatus.delivered,
  ),

  Package(
    id: 'a3',
    trackingNo: 'PCL-103',
    recipientName: 'Fajar Nugroho',
    address: 'Jl. Veteran, Malang',
    courierId: 'courier-1',
    status: PackageStatus.outForDelivery,
  ),

  Package(
    id: 'a4',
    trackingNo: 'PCL-104',
    recipientName: 'Rina Wulandari',
    address: 'Jl. Bandung, Malang',
    courierId: 'courier-1',
    status: PackageStatus.pickedUp,
  ),

  Package(
    id: 'a5',
    trackingNo: 'PCL-105',
    recipientName: 'Budi Santoso',
    address: 'Jl. Tidar, Malang',
    courierId: 'courier-1',
    status: PackageStatus.failed,
  ),
];

Widget _list(List<Package> packages) {
  return MaterialApp(home: PackageListScreen(packages: packages));
}

Future<void> _searchFor(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(_search), query);

  await tester.pumpAndSettle();
}

void main() {
  // Test 1: Search functionality.
  testWidgets('search matches tracking number, recipient and address', (
    tester,
  ) async {
    setWindow(tester, 1000, 2200);

    await tester.pumpWidget(_list(_packages));

    await tester.pumpAndSettle();

    // Search using tracking number.
    await _searchFor(tester, '  pcl-102  ');

    expect(_card('a2'), findsOneWidget);

    expect(_card('a1'), findsNothing);

    // Search using recipient name.
    await _searchFor(tester, 'ADITYA');

    expect(_card('a1'), findsOneWidget);

    expect(_card('a2'), findsNothing);

    // Search using delivery address.
    await _searchFor(tester, 'Veteran');

    expect(_card('a1'), findsOneWidget);

    expect(_card('a3'), findsOneWidget);

    expect(_card('a2'), findsNothing);

    // Clear search.
    await tester.tap(find.byTooltip('Clear search'));

    await tester.pumpAndSettle();

    expect(_card('a2'), findsOneWidget);
  });

  // Test 2: All package status filters.
  testWidgets('all five status filters show only matching packages', (
    tester,
  ) async {
    setWindow(tester, 1000, 2200);

    await tester.pumpWidget(_list(_packages));

    await tester.pumpAndSettle();

    for (final status in PackageStatus.values) {
      await tester.tap(_filter(status.value));

      await tester.pumpAndSettle();

      for (final package in _packages) {
        expect(
          _card(package.id),
          package.status == status ? findsOneWidget : findsNothing,
        );
      }
    }

    // Reset status filter.
    await tester.tap(_filter('all'));

    await tester.pumpAndSettle();

    for (final package in _packages) {
      expect(_card(package.id), findsOneWidget);
    }
  });

  // Test 3: Combined search and status filter.
  testWidgets('search and filter combine; clear filters resets both', (
    tester,
  ) async {
    setWindow(tester, 1000, 2200);

    await tester.pumpWidget(_list(_packages));

    await tester.pumpAndSettle();

    await _searchFor(tester, 'Veteran');

    await tester.tap(_filter('out_for_delivery'));

    await tester.pumpAndSettle();

    expect(_card('a3'), findsOneWidget);

    expect(_card('a1'), findsNothing);

    // Filter with no matching result.
    await tester.tap(_filter('delivered'));

    await tester.pumpAndSettle();

    expect(find.text('No packages found'), findsOneWidget);

    expect(_card('a2'), findsNothing);

    // Clear all active filters.
    await tester.tap(find.byKey(const ValueKey('package-clear-filters')));

    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byKey(_search)).controller!.text, '');

    expect(tester.widget<ChoiceChip>(_filter('all')).selected, isTrue);

    expect(_card('a1'), findsOneWidget);

    expect(_card('a2'), findsOneWidget);
  });

  // Test 4: Filter state after data changes.
  testWidgets('filters survive refresh but reset for a different courier', (
    tester,
  ) async {
    setWindow(tester, 1000, 2200);

    await tester.pumpWidget(_list(_packages));

    await tester.pumpAndSettle();

    await _searchFor(tester, 'Aditya');

    await tester.tap(_filter('created'));

    await tester.pumpAndSettle();

    // Refresh the same courier's packages.
    await tester.pumpWidget(_list(List.of(_packages)));

    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byKey(_search)).controller!.text,
      'Aditya',
    );

    expect(tester.widget<ChoiceChip>(_filter('created')).selected, isTrue);

    // Load packages from another courier.
    await tester.pumpWidget(
      _list([samplePackage(id: 'b1', courierId: 'courier-2')]),
    );

    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byKey(_search)).controller!.text, '');

    expect(tester.widget<ChoiceChip>(_filter('all')).selected, isTrue);

    expect(_card('b1'), findsOneWidget);
  });

  // Test 5: Package detail information.
  testWidgets('detail renders package data and handles missing ETA', (
    tester,
  ) async {
    setWindow(tester, 1000, 1600);

    await tester.pumpWidget(
      MaterialApp(home: PackageDetailScreen(package: _packages[1])),
    );

    await tester.pumpAndSettle();

    // Tracking number.
    expect(find.text('PCL-102'), findsOneWidget);

    // Recipient name.
    expect(find.text('Nabila Putri'), findsOneWidget);

    // Delivery address.
    expect(find.text('Jl. Ijen, Malang'), findsOneWidget);

    // Package status.
    expect(find.text('Delivered'), findsOneWidget);

    // Package ID.
    expect(find.text('a2'), findsOneWidget);

    // Courier ID.
    expect(find.text('courier-1'), findsOneWidget);

    // Missing estimated delivery.
    expect(find.text('Not scheduled'), findsOneWidget);

    // Ensure there are no widget exceptions.
    expect(tester.takeException(), isNull);
  });
}
