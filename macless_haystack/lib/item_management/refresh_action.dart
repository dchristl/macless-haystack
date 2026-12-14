import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class RefreshAction extends StatefulWidget {
  final AsyncCallback callback;

  /// A new accessory can be created or an existing one imported manually.
  const RefreshAction({super.key, required this.callback});

  @override
  State<StatefulWidget> createState() {
    return _RefreshingWidgetState();
  }
}

class _RefreshingWidgetState extends State<RefreshAction> {
  bool _isRefreshing = false;

  Future<void> _refresh() async {
    if (_isRefreshing) {
      return;
    }

    setState(() {
      _isRefreshing = true;
    });
    try {
      await widget.callback();
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: null,
      onPressed: _isRefreshing ? null : _refresh,
      tooltip: _isRefreshing
          ? AppLocalizations.of(context).updatingLocationsTooltip
          : AppLocalizations.of(context).refreshLocations,
      child: _isRefreshing
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            )
          : const Icon(Icons.refresh),
    );
  }
}
