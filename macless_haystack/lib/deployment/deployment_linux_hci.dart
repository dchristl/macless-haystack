import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/deployment/code_block.dart';
import 'package:macless_haystack/deployment/deployment_details.dart';
import 'package:macless_haystack/deployment/hyperlink.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class DeploymentInstructionsLinux extends StatelessWidget {
  final String advertisementKey;

  /// Displays a deployment guide for the generic Linux HCI platform.
  const DeploymentInstructionsLinux({
    super.key,
    this.advertisementKey = '<ADVERTISEMENT_KEY>',
  });

  @override
  Widget build(BuildContext context) {
    return DeploymentDetails(
      title: AppLocalizations.of(context).deploymentLinuxTitle,
      steps: [
        Step(
          title: Text(AppLocalizations.of(context).requirements),
          content: Text(AppLocalizations.of(context).firmwareLinuxRequirements),
        ),
        Step(
          title: Text(AppLocalizations.of(context).download),
          content: Column(
            children: [
              Text(AppLocalizations.of(context).firmwareLinuxDownload),
              Hyperlink(
                  target:
                      'https://raw.githubusercontent.com/seemoo-lab/openhaystack/main/Firmware/Linux_HCI/HCI.py'),
              CodeBlock(
                  text:
                      'curl -o HCI.py https://raw.githubusercontent.com/seemoo-lab/openhaystack/main/Firmware/Linux_HCI/HCI.py'),
            ],
          ),
        ),
        Step(
          title: Text(AppLocalizations.of(context).usage),
          content: Column(
            children: [
              Text(AppLocalizations.of(context).firmwareLinuxUsage),
              CodeBlock(text: 'sudo python3 HCI.py --key $advertisementKey'),
            ],
          ),
        ),
      ],
    );
  }
}
