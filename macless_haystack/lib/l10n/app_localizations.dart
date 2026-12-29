import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Macless Haystack'**
  String get appTitle;

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @accessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get accessories;

  /// No description provided for @updatingLocations.
  ///
  /// In en, this message translates to:
  /// **'Updating locations...'**
  String get updatingLocations;

  /// No description provided for @noUpdateYet.
  ///
  /// In en, this message translates to:
  /// **'No update yet'**
  String get noUpdateYet;

  /// No description provided for @newReportsAt.
  ///
  /// In en, this message translates to:
  /// **'{count} new reports · {time}'**
  String newReportsAt(int count, String time);

  /// No description provided for @noNewLocations.
  ///
  /// In en, this message translates to:
  /// **'No new locations found.'**
  String get noNewLocations;

  /// No description provided for @newLocationReportsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} new location report(s) found.{inactiveMessage}'**
  String newLocationReportsFound(int count, String inactiveMessage);

  /// No description provided for @couldNotUpdateLocations.
  ///
  /// In en, this message translates to:
  /// **'Could not update locations. Check the endpoint and try again.'**
  String get couldNotUpdateLocations;

  /// No description provided for @couldNotLoadAccessories.
  ///
  /// In en, this message translates to:
  /// **'Could not load accessories from secure storage.'**
  String get couldNotLoadAccessories;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noLocationData.
  ///
  /// In en, this message translates to:
  /// **'No location data yet. Refresh to fetch the latest reports.'**
  String get noLocationData;

  /// No description provided for @fitAllAccessories.
  ///
  /// In en, this message translates to:
  /// **'Fit all accessories'**
  String get fitAllAccessories;

  /// No description provided for @fitAllAccessoriesOnMap.
  ///
  /// In en, this message translates to:
  /// **'Fit all accessories on map'**
  String get fitAllAccessoriesOnMap;

  /// No description provided for @fitAllHistoryLocations.
  ///
  /// In en, this message translates to:
  /// **'Show all filtered locations'**
  String get fitAllHistoryLocations;

  /// No description provided for @fitAllHistoryLocationsOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show all filtered locations on map'**
  String get fitAllHistoryLocationsOnMap;

  /// No description provided for @showAccessory.
  ///
  /// In en, this message translates to:
  /// **'Show {name}'**
  String showAccessory(String name);

  /// No description provided for @swipeForActions.
  ///
  /// In en, this message translates to:
  /// **'Swipe a device left or right for actions'**
  String get swipeForActions;

  /// No description provided for @noAccessories.
  ///
  /// In en, this message translates to:
  /// **'No accessories yet'**
  String get noAccessories;

  /// No description provided for @addAccessoryHint.
  ///
  /// In en, this message translates to:
  /// **'Add or import an accessory to see its location here.'**
  String get addAccessoryHint;

  /// No description provided for @addAccessory.
  ///
  /// In en, this message translates to:
  /// **'Add accessory'**
  String get addAccessory;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No location available'**
  String get locationUnavailable;

  /// No description provided for @inactiveAccessories.
  ///
  /// In en, this message translates to:
  /// **'Inactive accessories'**
  String get inactiveAccessories;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigate;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @endpointUrl.
  ///
  /// In en, this message translates to:
  /// **'URL for Macless Haystack endpoint'**
  String get endpointUrl;

  /// No description provided for @endpointUsername.
  ///
  /// In en, this message translates to:
  /// **'Username for endpoint'**
  String get endpointUsername;

  /// No description provided for @endpointPassword.
  ///
  /// In en, this message translates to:
  /// **'Password for endpoint'**
  String get endpointPassword;

  /// No description provided for @daysToFetch.
  ///
  /// In en, this message translates to:
  /// **'Number of days to fetch location'**
  String get daysToFetch;

  /// No description provided for @latestLocationOnly.
  ///
  /// In en, this message translates to:
  /// **'Latest location only'**
  String get latestLocationOnly;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @supportDevelopment.
  ///
  /// In en, this message translates to:
  /// **'If you like this project, you can support its development:'**
  String get supportDevelopment;

  /// No description provided for @buyMeACoffee.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get buyMeACoffee;

  /// No description provided for @showDeviceLocation.
  ///
  /// In en, this message translates to:
  /// **'Show this device\'s location'**
  String get showDeviceLocation;

  /// No description provided for @fetchLocationsOnStartup.
  ///
  /// In en, this message translates to:
  /// **'Fetch locations on startup'**
  String get fetchLocationsOnStartup;

  /// No description provided for @isActive.
  ///
  /// In en, this message translates to:
  /// **'Is Active'**
  String get isActive;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved!'**
  String get changesSaved;

  /// No description provided for @resetAccessory.
  ///
  /// In en, this message translates to:
  /// **'Reset Accessory'**
  String get resetAccessory;

  /// No description provided for @deleteAccessory.
  ///
  /// In en, this message translates to:
  /// **'Delete Accessory'**
  String get deleteAccessory;

  /// No description provided for @editAccessory.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAccessory;

  /// No description provided for @accessoryActions.
  ///
  /// In en, this message translates to:
  /// **'Accessory actions'**
  String get accessoryActions;

  /// No description provided for @allAccessoryDataDeleted.
  ///
  /// In en, this message translates to:
  /// **'All current and historical data deleted'**
  String get allAccessoryDataDeleted;

  /// No description provided for @pickAColor.
  ///
  /// In en, this message translates to:
  /// **'Pick a color'**
  String get pickAColor;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @importAccessory.
  ///
  /// In en, this message translates to:
  /// **'Import Accessory'**
  String get importAccessory;

  /// No description provided for @importFromJson.
  ///
  /// In en, this message translates to:
  /// **'Import from JSON File'**
  String get importFromJson;

  /// No description provided for @selectAccessoryConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Select accessory configuration'**
  String get selectAccessoryConfiguration;

  /// No description provided for @createNewAccessory.
  ///
  /// In en, this message translates to:
  /// **'Create new Accessory'**
  String get createNewAccessory;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen: {time}'**
  String lastSeen(String time);

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @keyImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Key import failed. Check if private key is correct.'**
  String get keyImportFailed;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @exportAllAccessoriesJson.
  ///
  /// In en, this message translates to:
  /// **'Export All Accessories (JSON)'**
  String get exportAllAccessoriesJson;

  /// No description provided for @exportAccessoryJson.
  ///
  /// In en, this message translates to:
  /// **'Export Accessory (JSON)'**
  String get exportAccessoryJson;

  /// No description provided for @exportHashedAdvertisementKey.
  ///
  /// In en, this message translates to:
  /// **'Export Hashed Advertisement Key (Base64)'**
  String get exportHashedAdvertisementKey;

  /// No description provided for @exportAdvertisementKey.
  ///
  /// In en, this message translates to:
  /// **'Export Advertisement Key (Base64)'**
  String get exportAdvertisementKey;

  /// No description provided for @exportPrivateKey.
  ///
  /// In en, this message translates to:
  /// **'Export Private Key (Base64)'**
  String get exportPrivateKey;

  /// No description provided for @exportKeysForAccessory.
  ///
  /// In en, this message translates to:
  /// **'Export keys for {name}'**
  String exportKeysForAccessory(String name);

  /// No description provided for @keyOverview.
  ///
  /// In en, this message translates to:
  /// **'Key Overview'**
  String get keyOverview;

  /// No description provided for @privateKey.
  ///
  /// In en, this message translates to:
  /// **'Private Key:'**
  String get privateKey;

  /// No description provided for @privateKeyDescription.
  ///
  /// In en, this message translates to:
  /// **'Secret key used for location report decryption.'**
  String get privateKeyDescription;

  /// No description provided for @advertisementKey.
  ///
  /// In en, this message translates to:
  /// **'Advertisement Key:'**
  String get advertisementKey;

  /// No description provided for @advertisementKeyDescription.
  ///
  /// In en, this message translates to:
  /// **'Shortened public key sent out over Bluetooth.'**
  String get advertisementKeyDescription;

  /// No description provided for @hashedAdvertisementKey.
  ///
  /// In en, this message translates to:
  /// **'Hashed Advertisement Key:'**
  String get hashedAdvertisementKey;

  /// No description provided for @hashedAdvertisementKeyDescription.
  ///
  /// In en, this message translates to:
  /// **'Used to retrieve location reports from the server'**
  String get hashedAdvertisementKeyDescription;

  /// No description provided for @accessory.
  ///
  /// In en, this message translates to:
  /// **'Accessory:'**
  String get accessory;

  /// No description provided for @accessoryDescription.
  ///
  /// In en, this message translates to:
  /// **'A file containing all information about the accessory.'**
  String get accessoryDescription;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @createOnly.
  ///
  /// In en, this message translates to:
  /// **'Create only'**
  String get createOnly;

  /// No description provided for @createAndDeploy.
  ///
  /// In en, this message translates to:
  /// **'Create and Deploy'**
  String get createAndDeploy;

  /// No description provided for @secureKeyPairNotice.
  ///
  /// In en, this message translates to:
  /// **'A secure key pair will be generated for you automatically.'**
  String get secureKeyPairNotice;

  /// No description provided for @selectAccessories.
  ///
  /// In en, this message translates to:
  /// **'Select Accessories'**
  String get selectAccessories;

  /// No description provided for @successfullyImported.
  ///
  /// In en, this message translates to:
  /// **'Successfully imported {count} accessories.'**
  String successfullyImported(int count);

  /// No description provided for @parseJsonError.
  ///
  /// In en, this message translates to:
  /// **'Could not parse JSON file. Please check if the file is formatted correctly.'**
  String get parseJsonError;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred.'**
  String get importError;

  /// No description provided for @unknownImportError.
  ///
  /// In en, this message translates to:
  /// **'An unknown error occurred. Please try again.'**
  String get unknownImportError;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @additionalKeys.
  ///
  /// In en, this message translates to:
  /// **'Additional keys'**
  String get additionalKeys;

  /// No description provided for @privateKeyBase64.
  ///
  /// In en, this message translates to:
  /// **'Private Key (Base64)'**
  String get privateKeyBase64;

  /// No description provided for @privateKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Private key must be provided.'**
  String get privateKeyRequired;

  /// No description provided for @invalidBase64Key.
  ///
  /// In en, this message translates to:
  /// **'Value must be valid base64 key.'**
  String get invalidBase64Key;

  /// No description provided for @idRequired.
  ///
  /// In en, this message translates to:
  /// **'ID must be provided.'**
  String get idRequired;

  /// No description provided for @idInteger.
  ///
  /// In en, this message translates to:
  /// **'ID must be an integer value.'**
  String get idInteger;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name must be provided.'**
  String get nameRequired;

  /// No description provided for @nameLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be a non-empty string of max length 30.'**
  String get nameLength;

  /// No description provided for @howToDeploy.
  ///
  /// In en, this message translates to:
  /// **'How to Deploy'**
  String get howToDeploy;

  /// No description provided for @deploymentCongratulations.
  ///
  /// In en, this message translates to:
  /// **'Congratulations, you successfully created your accessory!\nThe next step is to deploy the generated key to a Bluetooth device. OpenHaystack currently supports three different deployment targets:\nNordic nRF51, Espressif ESP32 and the generic Linux HCI platform.\nAdditional information about the deployment can be found on'**
  String get deploymentCongratulations;

  /// No description provided for @github.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get github;

  /// No description provided for @nordicNrf51.
  ///
  /// In en, this message translates to:
  /// **'Nordic nRF51'**
  String get nordicNrf51;

  /// No description provided for @espressifEsp32.
  ///
  /// In en, this message translates to:
  /// **'Espressif ESP32'**
  String get espressifEsp32;

  /// No description provided for @linuxHci.
  ///
  /// In en, this message translates to:
  /// **'Linux HCI'**
  String get linuxHci;

  /// No description provided for @deploymentRequirementNrf51.
  ///
  /// In en, this message translates to:
  /// **'For this firmware you need an nRF51822 platform microcontroller. The provided firmware will send out the created key so it can be found by Apple\'s Find My network.'**
  String get deploymentRequirementNrf51;

  /// No description provided for @deploymentRequirementEsp32.
  ///
  /// In en, this message translates to:
  /// **'For this firmware you need an ESP32 platform microcontroller. The provided firmware will send out the created key so it can be found by Apple\'s Find My network.'**
  String get deploymentRequirementEsp32;

  /// No description provided for @deploymentRequirementLinux.
  ///
  /// In en, this message translates to:
  /// **'This method only requires a Bluetooth enabled Linux device. Using hcitool and a provided script, the device advertises the created key so it can be found by Apple\'s Find My network.'**
  String get deploymentRequirementLinux;

  /// No description provided for @seeDeploymentGuide.
  ///
  /// In en, this message translates to:
  /// **'See deployment guide on GitHub'**
  String get seeDeploymentGuide;

  /// No description provided for @sendByMail.
  ///
  /// In en, this message translates to:
  /// **'Send by mail'**
  String get sendByMail;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @requirements.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get requirements;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @build.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get build;

  /// No description provided for @firmwareDeployment.
  ///
  /// In en, this message translates to:
  /// **'Firmware Deployment'**
  String get firmwareDeployment;

  /// No description provided for @usage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get usage;

  /// No description provided for @stepContinue.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get stepContinue;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'FINISH'**
  String get finish;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'BACK'**
  String get back;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @refreshLocations.
  ///
  /// In en, this message translates to:
  /// **'Refresh locations'**
  String get refreshLocations;

  /// No description provided for @updatingLocationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Updating locations'**
  String get updatingLocationsTooltip;

  /// No description provided for @howManyDaysBack.
  ///
  /// In en, this message translates to:
  /// **'How many days back?'**
  String get howManyDaysBack;

  /// No description provided for @deploymentNrf51Title.
  ///
  /// In en, this message translates to:
  /// **'nRF51822 Deployment'**
  String get deploymentNrf51Title;

  /// No description provided for @deploymentEsp32Title.
  ///
  /// In en, this message translates to:
  /// **'ESP32 Deployment'**
  String get deploymentEsp32Title;

  /// No description provided for @deploymentLinuxTitle.
  ///
  /// In en, this message translates to:
  /// **'Linux HCI Deployment'**
  String get deploymentLinuxTitle;

  /// No description provided for @firmwareNrf51Requirements.
  ///
  /// In en, this message translates to:
  /// **'To build the firmware the GNU Arm Embedded Toolchain is required.'**
  String get firmwareNrf51Requirements;

  /// No description provided for @firmwareDownload.
  ///
  /// In en, this message translates to:
  /// **'Download the firmware source code from GitHub and navigate to the given folder.'**
  String get firmwareDownload;

  /// No description provided for @firmwareNrf51Build.
  ///
  /// In en, this message translates to:
  /// **'Replace the public_key in main.c (initially OFFLINEFINEINGPUBLICKEYHERE!) with the actual advertisement key. Then execute make to create the firmware.'**
  String get firmwareNrf51Build;

  /// No description provided for @firmwareNrf51Deployment.
  ///
  /// In en, this message translates to:
  /// **'If the firmware is built successfully it can be deployed to the microcontroller with the following command.'**
  String get firmwareNrf51Deployment;

  /// No description provided for @fillMicrocontrollerVolume.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the volume of your microcontroller.'**
  String get fillMicrocontrollerVolume;

  /// No description provided for @firmwareEsp32Requirements.
  ///
  /// In en, this message translates to:
  /// **'To build the firmware for the ESP32 Espressif\'s IoT Development Framework (ESP-IDF) is required. Additionally Python 3 and the venv module need to be installed.'**
  String get firmwareEsp32Requirements;

  /// No description provided for @firmwareEsp32Build.
  ///
  /// In en, this message translates to:
  /// **'Execute the ESP-IDF build command to create the ESP32 firmware.'**
  String get firmwareEsp32Build;

  /// No description provided for @firmwareEsp32Deployment.
  ///
  /// In en, this message translates to:
  /// **'If the firmware is built successfully it can be flashed onto the ESP32. This action is performed by the flash_esp32.sh script that is provided with the advertisement key of the newly created accessory.'**
  String get firmwareEsp32Deployment;

  /// No description provided for @fillSerialPort.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the serial port of your microcontroller.'**
  String get fillSerialPort;

  /// No description provided for @firmwareLinuxRequirements.
  ///
  /// In en, this message translates to:
  /// **'Install the hcitool software on a Bluetooth Low Energy Linux device, for example a Raspberry Pi. Additionally Python 3 needs to be installed.'**
  String get firmwareLinuxRequirements;

  /// No description provided for @firmwareLinuxDownload.
  ///
  /// In en, this message translates to:
  /// **'Next download the python script that configures the HCI tool to send out BLE advertisements.'**
  String get firmwareLinuxDownload;

  /// No description provided for @firmwareLinuxUsage.
  ///
  /// In en, this message translates to:
  /// **'To start the BLE advertisements run the script.'**
  String get firmwareLinuxUsage;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color: '**
  String get colorLabel;

  /// No description provided for @iconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon: '**
  String get iconLabel;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @idLabel.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get idLabel;

  /// No description provided for @keyImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter the accessory parameters. They can be found in the exported accessory file.'**
  String get keyImportDescription;

  /// No description provided for @exportKeyExplanation.
  ///
  /// In en, this message translates to:
  /// **'Key Overview'**
  String get exportKeyExplanation;

  /// No description provided for @deploymentKeyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'<ADVERTISEMENT_KEY>'**
  String get deploymentKeyPlaceholder;

  /// No description provided for @inactiveAccessoriesSkipped.
  ///
  /// In en, this message translates to:
  /// **' {count} inactive accessories skipped.'**
  String inactiveAccessoriesSkipped(int count);

  /// No description provided for @distanceKilometers.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String distanceKilometers(String distance);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **' · just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **' · {count} min ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **' · {count} h ago'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **' · {count} d ago'**
  String daysAgo(int count);

  /// No description provided for @historyReports.
  ///
  /// In en, this message translates to:
  /// **'{name} ({count} history reports)'**
  String historyReports(String name, int count);

  /// No description provided for @latitudeLongitude.
  ///
  /// In en, this message translates to:
  /// **'Lat: {latitude}, Lng: {longitude}'**
  String latitudeLongitude(String latitude, String longitude);

  /// No description provided for @enableGeocoding.
  ///
  /// In en, this message translates to:
  /// **'Enable address lookup'**
  String get enableGeocoding;

  /// No description provided for @geocodingDescriptionWebPrefix.
  ///
  /// In en, this message translates to:
  /// **'Coordinates are sent to the external service '**
  String get geocodingDescriptionWebPrefix;

  /// No description provided for @geocodingDescriptionWebSuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get geocodingDescriptionWebSuffix;

  /// No description provided for @geocodingDescriptionAndroid.
  ///
  /// In en, this message translates to:
  /// **'Coordinates are sent to the Android system geocoder.'**
  String get geocodingDescriptionAndroid;

  /// No description provided for @geocodingDescriptionSystem.
  ///
  /// In en, this message translates to:
  /// **'Coordinates are sent to the system geocoder.'**
  String get geocodingDescriptionSystem;

  /// No description provided for @geocodingEnableHint.
  ///
  /// In en, this message translates to:
  /// **'Address lookup is disabled in Settings'**
  String get geocodingEnableHint;

  /// No description provided for @geocodingRateLimitExceeded.
  ///
  /// In en, this message translates to:
  /// **'Photon request limit exceeded'**
  String get geocodingRateLimitExceeded;

  /// No description provided for @historyOrder.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get historyOrder;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @until.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get until;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'it',
        'pt'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
