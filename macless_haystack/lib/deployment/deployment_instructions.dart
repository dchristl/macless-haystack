import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/deployment/deployment_email.dart';
import 'package:macless_haystack/deployment/deployment_esp32.dart';
import 'package:macless_haystack/deployment/deployment_linux_hci.dart';
import 'package:macless_haystack/deployment/deployment_nrf51.dart';
import 'package:macless_haystack/deployment/hyperlink.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class DeploymentInstructions extends StatefulWidget {
  final String advertisementKey;

  const DeploymentInstructions({
    super.key,
    this.advertisementKey = '<ADVERTISEMENT_KEY>',
  });

  @override
  State<StatefulWidget> createState() => _DeploymentInstructionsState();
}

class _DeploymentInstructionsState extends State<DeploymentInstructions> {
  final List<bool> _expanded = [false, false, false];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.howToDeploy)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              ListTile(
                title: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 18,
                    ),
                    children: [
                      TextSpan(text: '${l10n.deploymentCongratulations} '),
                      TextSpan(
                        text: l10n.github,
                        style: const TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                          fontSize: 18,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            launchUrl(Uri.parse(
                                'https://github.com/seemoo-lab/openhaystack/'));
                          },
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
              ExpansionPanelList(
                expansionCallback: (int index, bool isExpanded) {
                  setState(() {
                    _expanded[index] = !isExpanded;
                  });
                },
                children: [
                  _buildTargetPanel(
                    context,
                    index: 0,
                    title: l10n.nordicNrf51,
                    description: l10n.deploymentRequirementNrf51,
                    guide:
                        'https://github.com/seemoo-lab/openhaystack/tree/main/Firmware/Microbit_v1',
                    email: DeploymentEmail.getMicrobitDeploymentEmail(
                        widget.advertisementKey),
                    next: () => DeploymentInstructionsNRF51(
                        advertisementKey: widget.advertisementKey),
                  ),
                  _buildTargetPanel(
                    context,
                    index: 1,
                    title: l10n.espressifEsp32,
                    description: l10n.deploymentRequirementEsp32,
                    guide:
                        'https://github.com/seemoo-lab/openhaystack/tree/main/Firmware/ESP32',
                    email: DeploymentEmail.getESP32DeploymentEmail(
                        widget.advertisementKey),
                    next: () => DeploymentInstructionsESP32(
                        advertisementKey: widget.advertisementKey),
                  ),
                  _buildTargetPanel(
                    context,
                    index: 2,
                    title: l10n.linuxHci,
                    description: l10n.deploymentRequirementLinux,
                    guide:
                        'https://github.com/seemoo-lab/openhaystack/tree/main/Firmware/Linux_HCI',
                    email: DeploymentEmail.getLinuxHCIDeploymentEmail(
                        widget.advertisementKey),
                    next: () => DeploymentInstructionsLinux(
                        advertisementKey: widget.advertisementKey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  ExpansionPanel _buildTargetPanel(
    BuildContext context, {
    required int index,
    required String title,
    required String description,
    required String guide,
    required String email,
    required Widget Function() next,
  }) {
    final l10n = AppLocalizations.of(context);
    return ExpansionPanel(
      headerBuilder: (context, isExpanded) => ListTile(title: Text(title)),
      body: Column(
        children: <Widget>[
          ListTile(title: Text(description)),
          ListTile(
            title: Hyperlink(text: l10n.seeDeploymentGuide, target: guide),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OutlinedButton(
                onPressed: () async {
                  await launchUrl(Uri.parse(email));
                },
                child: Text(l10n.sendByMail),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => next()),
                  );
                },
                child: Text(l10n.continueLabel),
              ),
            ],
          ),
        ],
      ),
      isExpanded: _expanded[index],
    );
  }
}
