import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/deployment/code_block.dart';
import 'package:macless_haystack/deployment/deployment_details.dart';
import 'package:macless_haystack/deployment/hyperlink.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class DeploymentInstructionsESP32 extends StatelessWidget {
  final String advertisementKey;

  /// Displays a deployment guide for the ESP32 platform.
  const DeploymentInstructionsESP32({
    super.key,
    this.advertisementKey = '<ADVERTISEMENT_KEY>',
  });

  @override
  Widget build(BuildContext context) {
    return DeploymentDetails(
      title: AppLocalizations.of(context).deploymentEsp32Title,
      steps: [
        Step(
          title: Text(AppLocalizations.of(context).requirements),
          content: Text(AppLocalizations.of(context).firmwareEsp32Requirements),
        ),
        Step(
          title: Text(AppLocalizations.of(context).download),
          content: Column(
            children: [
              Text(AppLocalizations.of(context).firmwareDownload),
              Hyperlink(target: 'https://github.com/seemoo-lab/openhaystack'),
              CodeBlock(
                  text:
                      'git clone https://github.com/seemoo-lab/openhaystack.git && cd openhaystack/Firmware/ESP32'),
            ],
          ),
        ),
        Step(
          title: Text(AppLocalizations.of(context).build),
          content: Column(
            children: [
              Text(AppLocalizations.of(context).firmwareEsp32Build),
              CodeBlock(text: 'idf.py build'),
            ],
          ),
        ),
        Step(
          title: Text(AppLocalizations.of(context).firmwareDeployment),
          content: Column(
            children: [
              Text(AppLocalizations.of(context).firmwareEsp32Deployment),
              Text(
                AppLocalizations.of(context).fillSerialPort,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              CodeBlock(
                  text:
                      './flash_esp32.sh -p /dev/yourSerialPort "$advertisementKey"'),
            ],
          ),
        ),
      ],
    );
  }
}
