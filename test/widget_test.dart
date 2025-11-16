import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:weather_dashboard/main.dart';

void main() {
	testWidgets('App builds and shows WeatherDashboard', (WidgetTester tester) async {
		await tester.pumpWidget(const WeatherDashboard());
		expect(find.byType(WeatherDashboard), findsOneWidget);
	});
}
