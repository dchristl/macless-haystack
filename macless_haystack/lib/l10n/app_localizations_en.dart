// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Macless Haystack';

  @override
  String get locations => 'Locations';

  @override
  String get accessories => 'Accessories';

  @override
  String get updatingLocations => 'Updating locations...';

  @override
  String get noUpdateYet => 'No update yet';

  @override
  String newReportsAt(int count, String time) {
    return '$count new reports · $time';
  }

  @override
  String get noNewLocations => 'No new locations found.';

  @override
  String newLocationReportsFound(int count, String inactiveMessage) {
    return '$count new location report(s) found.$inactiveMessage';
  }

  @override
  String get couldNotUpdateLocations =>
      'Could not update locations. Check the endpoint and try again.';

  @override
  String get couldNotLoadAccessories =>
      'Could not load accessories from secure storage.';

  @override
  String get retry => 'Retry';

  @override
  String get noLocationData =>
      'No location data yet. Refresh to fetch the latest reports.';

  @override
  String get fitAllAccessories => 'Fit all accessories';

  @override
  String get fitAllAccessoriesOnMap => 'Fit all accessories on map';

  @override
  String get fitAllHistoryLocations => 'Show all filtered locations';

  @override
  String get fitAllHistoryLocationsOnMap =>
      'Show all filtered locations on map';

  @override
  String showAccessory(String name) {
    return 'Show $name';
  }

  @override
  String get swipeForActions => 'Swipe a device left or right for actions';

  @override
  String get noAccessories => 'No accessories yet';

  @override
  String get addAccessoryHint =>
      'Add or import an accessory to see its location here.';

  @override
  String get addAccessory => 'Add accessory';

  @override
  String get locationUnavailable => 'No location available';

  @override
  String get inactiveAccessories => 'Inactive accessories';

  @override
  String get refresh => 'Refresh';

  @override
  String get navigate => 'Navigate';

  @override
  String get history => 'History';

  @override
  String get activate => 'Activate';

  @override
  String get settings => 'Settings';

  @override
  String get endpointUrl => 'URL for Macless Haystack endpoint';

  @override
  String get endpointUsername => 'Username for endpoint';

  @override
  String get endpointPassword => 'Password for endpoint';

  @override
  String get daysToFetch => 'Number of days to fetch location';

  @override
  String get latestLocationOnly => 'Latest location only';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get about => 'About';

  @override
  String get supportDevelopment =>
      'If you like this project, you can support its development:';

  @override
  String get buyMeACoffee => 'Buy me a coffee';

  @override
  String get showDeviceLocation => 'Show this device\'s location';

  @override
  String get fetchLocationsOnStartup => 'Fetch locations on startup';

  @override
  String get isActive => 'Is Active';

  @override
  String get changesSaved => 'Changes saved!';

  @override
  String get resetAccessory => 'Reset Accessory';

  @override
  String get deleteAccessory => 'Delete Accessory';

  @override
  String get editAccessory => 'Edit';

  @override
  String get accessoryActions => 'Accessory actions';

  @override
  String get allAccessoryDataDeleted =>
      'All current and historical data deleted';

  @override
  String get pickAColor => 'Pick a color';

  @override
  String get color => 'Color';

  @override
  String get icon => 'Icon';

  @override
  String get change => 'Change';

  @override
  String get importAccessory => 'Import Accessory';

  @override
  String get importFromJson => 'Import from JSON File';

  @override
  String get selectAccessoryConfiguration => 'Select accessory configuration';

  @override
  String get createNewAccessory => 'Create new Accessory';

  @override
  String get create => 'Create';

  @override
  String lastSeen(String time) {
    return 'Last seen: $time';
  }

  @override
  String get never => 'Never';

  @override
  String get keyImportFailed =>
      'Key import failed. Check if private key is correct.';

  @override
  String get import => 'Import';

  @override
  String get exportAllAccessoriesJson => 'Export All Accessories (JSON)';

  @override
  String get exportAccessoryJson => 'Export Accessory (JSON)';

  @override
  String get exportHashedAdvertisementKey =>
      'Export Hashed Advertisement Key (Base64)';

  @override
  String get exportAdvertisementKey => 'Export Advertisement Key (Base64)';

  @override
  String get exportPrivateKey => 'Export Private Key (Base64)';

  @override
  String exportKeysForAccessory(String name) {
    return 'Export keys for $name';
  }

  @override
  String get keyOverview => 'Key Overview';

  @override
  String get privateKey => 'Private Key:';

  @override
  String get privateKeyDescription =>
      'Secret key used for location report decryption.';

  @override
  String get advertisementKey => 'Advertisement Key:';

  @override
  String get advertisementKeyDescription =>
      'Shortened public key sent out over Bluetooth.';

  @override
  String get hashedAdvertisementKey => 'Hashed Advertisement Key:';

  @override
  String get hashedAdvertisementKeyDescription =>
      'Used to retrieve location reports from the server';

  @override
  String get accessory => 'Accessory:';

  @override
  String get accessoryDescription =>
      'A file containing all information about the accessory.';

  @override
  String get close => 'Close';

  @override
  String get createOnly => 'Create only';

  @override
  String get createAndDeploy => 'Create and Deploy';

  @override
  String get secureKeyPairNotice =>
      'A secure key pair will be generated for you automatically.';

  @override
  String get selectAccessories => 'Select Accessories';

  @override
  String successfullyImported(int count) {
    return 'Successfully imported $count accessories.';
  }

  @override
  String get parseJsonError =>
      'Could not parse JSON file. Please check if the file is formatted correctly.';

  @override
  String get importError => 'An error occurred.';

  @override
  String get unknownImportError =>
      'An unknown error occurred. Please try again.';

  @override
  String get id => 'ID';

  @override
  String get name => 'Name';

  @override
  String get additionalKeys => 'Additional keys';

  @override
  String get privateKeyBase64 => 'Private Key (Base64)';

  @override
  String get privateKeyRequired => 'Private key must be provided.';

  @override
  String get invalidBase64Key => 'Value must be valid base64 key.';

  @override
  String get idRequired => 'ID must be provided.';

  @override
  String get idInteger => 'ID must be an integer value.';

  @override
  String get nameRequired => 'Name must be provided.';

  @override
  String get nameLength => 'Name must be a non-empty string of max length 30.';

  @override
  String get howToDeploy => 'How to Deploy';

  @override
  String get deploymentCongratulations =>
      'Congratulations, you successfully created your accessory!\nThe next step is to deploy the generated key to a Bluetooth device. OpenHaystack currently supports three different deployment targets:\nNordic nRF51, Espressif ESP32 and the generic Linux HCI platform.\nAdditional information about the deployment can be found on';

  @override
  String get github => 'GitHub';

  @override
  String get nordicNrf51 => 'Nordic nRF51';

  @override
  String get espressifEsp32 => 'Espressif ESP32';

  @override
  String get linuxHci => 'Linux HCI';

  @override
  String get deploymentRequirementNrf51 =>
      'For this firmware you need an nRF51822 platform microcontroller. The provided firmware will send out the created key so it can be found by Apple\'s Find My network.';

  @override
  String get deploymentRequirementEsp32 =>
      'For this firmware you need an ESP32 platform microcontroller. The provided firmware will send out the created key so it can be found by Apple\'s Find My network.';

  @override
  String get deploymentRequirementLinux =>
      'This method only requires a Bluetooth enabled Linux device. Using hcitool and a provided script, the device advertises the created key so it can be found by Apple\'s Find My network.';

  @override
  String get seeDeploymentGuide => 'See deployment guide on GitHub';

  @override
  String get sendByMail => 'Send by mail';

  @override
  String get continueLabel => 'Continue';

  @override
  String get requirements => 'Requirements';

  @override
  String get download => 'Download';

  @override
  String get build => 'Build';

  @override
  String get firmwareDeployment => 'Firmware Deployment';

  @override
  String get usage => 'Usage';

  @override
  String get stepContinue => 'CONTINUE';

  @override
  String get finish => 'FINISH';

  @override
  String get back => 'BACK';

  @override
  String get copy => 'Copy';

  @override
  String get refreshLocations => 'Refresh locations';

  @override
  String get updatingLocationsTooltip => 'Updating locations';

  @override
  String get howManyDaysBack => 'How many days back?';

  @override
  String get deploymentNrf51Title => 'nRF51822 Deployment';

  @override
  String get deploymentEsp32Title => 'ESP32 Deployment';

  @override
  String get deploymentLinuxTitle => 'Linux HCI Deployment';

  @override
  String get firmwareNrf51Requirements =>
      'To build the firmware the GNU Arm Embedded Toolchain is required.';

  @override
  String get firmwareDownload =>
      'Download the firmware source code from GitHub and navigate to the given folder.';

  @override
  String get firmwareNrf51Build =>
      'Replace the public_key in main.c (initially OFFLINEFINEINGPUBLICKEYHERE!) with the actual advertisement key. Then execute make to create the firmware.';

  @override
  String get firmwareNrf51Deployment =>
      'If the firmware is built successfully it can be deployed to the microcontroller with the following command.';

  @override
  String get fillMicrocontrollerVolume =>
      'Please fill in the volume of your microcontroller.';

  @override
  String get firmwareEsp32Requirements =>
      'To build the firmware for the ESP32 Espressif\'s IoT Development Framework (ESP-IDF) is required. Additionally Python 3 and the venv module need to be installed.';

  @override
  String get firmwareEsp32Build =>
      'Execute the ESP-IDF build command to create the ESP32 firmware.';

  @override
  String get firmwareEsp32Deployment =>
      'If the firmware is built successfully it can be flashed onto the ESP32. This action is performed by the flash_esp32.sh script that is provided with the advertisement key of the newly created accessory.';

  @override
  String get fillSerialPort =>
      'Please fill in the serial port of your microcontroller.';

  @override
  String get firmwareLinuxRequirements =>
      'Install the hcitool software on a Bluetooth Low Energy Linux device, for example a Raspberry Pi. Additionally Python 3 needs to be installed.';

  @override
  String get firmwareLinuxDownload =>
      'Next download the python script that configures the HCI tool to send out BLE advertisements.';

  @override
  String get firmwareLinuxUsage =>
      'To start the BLE advertisements run the script.';

  @override
  String get colorLabel => 'Color: ';

  @override
  String get iconLabel => 'Icon: ';

  @override
  String get nameLabel => 'Name';

  @override
  String get idLabel => 'ID';

  @override
  String get keyImportDescription =>
      'Please enter the accessory parameters. They can be found in the exported accessory file.';

  @override
  String get exportKeyExplanation => 'Key Overview';

  @override
  String get deploymentKeyPlaceholder => '<ADVERTISEMENT_KEY>';

  @override
  String inactiveAccessoriesSkipped(int count) {
    return ' $count inactive accessories skipped.';
  }

  @override
  String distanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String get justNow => ' · just now';

  @override
  String minutesAgo(int count) {
    return ' · $count min ago';
  }

  @override
  String hoursAgo(int count) {
    return ' · $count h ago';
  }

  @override
  String daysAgo(int count) {
    return ' · $count d ago';
  }

  @override
  String historyReports(String name, int count) {
    return '$name ($count history reports)';
  }

  @override
  String latitudeLongitude(String latitude, String longitude) {
    return 'Lat: $latitude, Lng: $longitude';
  }

  @override
  String get enableGeocoding => 'Enable address lookup';

  @override
  String get geocodingDescriptionWebPrefix =>
      'Coordinates are sent to the external service ';

  @override
  String get geocodingDescriptionWebSuffix => '.';

  @override
  String get geocodingDescriptionAndroid =>
      'Coordinates are sent to the Android system geocoder.';

  @override
  String get geocodingDescriptionSystem =>
      'Coordinates are sent to the system geocoder.';

  @override
  String get geocodingEnableHint => 'Address lookup is disabled in Settings';

  @override
  String get geocodingRateLimitExceeded => 'Photon request limit exceeded';

  @override
  String get historyOrder => 'No.';

  @override
  String get duration => 'Duration';

  @override
  String get location => 'Location';

  @override
  String get until => 'to';
}
