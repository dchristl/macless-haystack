import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class DaysSelectionSlider extends StatefulWidget {
  /// The number of days currently selected.
  final double numberOfDays;

  /// A callback listening for value changes.
  final ValueChanged<double> onChanged;

  /// Display a slider that allows to define how many days to go back
  /// (range 1 to 7).
  const DaysSelectionSlider({
    super.key,
    required this.numberOfDays,
    required this.onChanged,
  });

  @override
  State<StatefulWidget> createState() {
    return _DaysSelectionSliderState();
  }
}

class _DaysSelectionSliderState extends State<DaysSelectionSlider> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Text(
              AppLocalizations.of(context).howManyDaysBack,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Row(
            children: [
              const Text('1', style: TextStyle(fontWeight: FontWeight.bold)),
              Expanded(
                child: Slider(
                  value: widget.numberOfDays,
                  min: 1,
                  max: 7,
                  label: '${widget.numberOfDays.round()}',
                  divisions: 6,
                  onChanged: widget.onChanged,
                ),
              ),
              const Text('7', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
