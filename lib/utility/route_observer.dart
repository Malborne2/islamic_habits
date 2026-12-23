import 'package:flutter/material.dart';

// Lets a screen rebuild itself when a route pushed on top of it (e.g.
// Settings) is popped back to it, so changes made there (like prayer time
// corrections) show up immediately instead of needing an unrelated
// navigation to force a rebuild.
final RouteObserver<ModalRoute<void>> appRouteObserver =
    RouteObserver<ModalRoute<void>>();

// Like [appRouteObserver], but silent when a dialog or sheet closes. A screen
// that re-reads the database on return needs this one: an input dialog is
// popped before the value typed into it has been saved, so reloading then would
// put the old value back on screen.
final RouteObserver<PageRoute<dynamic>> appPageObserver =
    RouteObserver<PageRoute<dynamic>>();
