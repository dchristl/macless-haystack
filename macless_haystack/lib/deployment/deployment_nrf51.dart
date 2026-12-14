import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/deployment/code_block.dart';
import 'package:macless_haystack/deployment/deployment_details.dart';
import 'package:macless_haystack/deployment/hyperlink.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class DeploymentInstructionsNRF51 extends StatelessWidget {
  final String advertisementKey;

  /// Displays a deployment guide for the NRF51 platform.
  const DeploymentInstructionsNRF51({
    super.key,
    this.advertisementKey = '<ADVERTISEMENT_KEY>',
  });

  @override
  Widget build(BuildContext context) {
    return DeploymentDetails(
      title: AppLocalizations.of(context).deploymentNrf51Title,
      steps: [
        Step(
          title: Text(AppLocalizations.of(context).requirements),
          content: Text(AppLocalizations.of(context).firmwareNrf51Requirements),
        ),
        Step(
          title: Text(AppLocalizations.of(context).download),
          content: Column(
            children: [
              Text(AppLocalizations.of(context).firmwareDownload),
              Hyperlink(target: 'https://github.com/seemoo-lab/openhaystack'),
              CodeBlock(
                  text:
                      'git clone https://github.com/seemoo-lab/openhaystack.git && cd openhaystack/Firmware/Microbit_v1'),
            ],
          ),
        ),
        Step(
          title: Text(AppLocalizations.of(context).build),
          content: Column(
            children: [
              Text(AppLocalizations.of(context).firmwareNrf51Build),
              CodeBlock(
                  text: 'static char public_key[28] = "$advertisementKey";'),
              const CodeBlock(text: 'make'),
            ],
          ),
        ),
        Step(
          title: Text(AppLocalizations.of(context).firmwareDeployment),
          content: Column(
            children: [
              Text(AppLocalizations.of(context).firmwareNrf51Deployment),
              Text(
                AppLocalizations.of(context).fillMicrocontrollerVolume,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              CodeBlock(text: 'make install  DEPLOY_PATH=/Volumes/MICROBIT'),
            ],
          ),
        ),
      ],
    );
  }
}
