import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/route_observer.dart';

class _Home extends StatefulWidget {
  final void Function() onReturn;
  const _Home(this.onReturn);
  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) appPageObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    appPageObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() => widget.onReturn();

  @override
  Widget build(BuildContext context) => const Scaffold();
}

void main() {
  testWidgets('returning from a page reloads, closing a dialog does not',
      (tester) async {
    var returns = 0;
    await tester.pumpWidget(MaterialApp(
      navigatorObservers: [appPageObserver],
      home: _Home(() => returns++),
    ));
    final context = tester.element(find.byType(Scaffold));
    final navigator = Navigator.of(context);

    showDialog<void>(context: context, builder: (_) => const Dialog());
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();
    expect(returns, 0);

    navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();
    expect(returns, 1);
  });
}
