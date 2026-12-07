// The account signed in in this browser tab, so a refresh keeps it even
// when another tab signed in with a different account. On phones and
// desktop there are no tabs: nothing is kept here.
export 'tab_store_stub.dart' if (dart.library.js_interop) 'tab_store_web.dart';
