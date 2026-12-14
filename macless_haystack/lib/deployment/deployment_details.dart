import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class DeploymentDetails extends StatefulWidget {
  /// The steps required to deploy on this target.
  final List<Step> steps;

  /// The name of the deployment target.
  final String title;

  /// Describes a generic step-by-step deployment for a special hardware target.
  ///
  /// The actual steps depend on the target platform and are provided in [steps].
  const DeploymentDetails({
    super.key,
    required this.title,
    required this.steps,
  });

  @override
  State<StatefulWidget> createState() {
    return _DeploymentDetailsState();
  }
}

class _DeploymentDetailsState extends State<DeploymentDetails> {
  /// The index of the currently displayed step.
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    var stepCount = widget.steps.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: SafeArea(
        child: Stepper(
          currentStep: _index,
          controlsBuilder: (BuildContext context, ControlsDetails details) {
            String continueText = _index < stepCount - 1
                ? AppLocalizations.of(context).stepContinue
                : AppLocalizations.of(context).finish;
            return Row(
              children: <Widget>[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(1))),
                  onPressed: details.onStepContinue,
                  child: Text(continueText),
                ),
                if (_index > 0)
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: Text(AppLocalizations.of(context).back),
                  ),
              ],
            );
          },
          onStepCancel: () {
            // Back button clicked
            if (_index == 0) {
              // Cancel deployment and return
              Navigator.pop(context);
            } else if (_index > 0) {
              setState(() {
                _index -= 1;
              });
            }
          },
          onStepContinue: () {
            // Continue button clicked
            if (_index == stepCount - 1) {
              // TODO: Mark accessory as deployed
              // Deployment finished
              Navigator.pop(context);
              Navigator.pop(context);
            } else {
              setState(() {
                _index += 1;
              });
            }
          },
          onStepTapped: (int index) {
            setState(() {
              _index = index;
            });
          },
          steps: widget.steps,
        ),
      ),
    );
  }
}
