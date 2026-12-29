// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Macless Haystack';

  @override
  String get locations => 'Standorte';

  @override
  String get accessories => 'Zubehör';

  @override
  String get updatingLocations => 'Standorte werden aktualisiert...';

  @override
  String get noUpdateYet => 'Noch keine Aktualisierung';

  @override
  String newReportsAt(int count, String time) {
    return '$count neue Berichte · $time';
  }

  @override
  String get noNewLocations => 'Keine neuen Standorte gefunden.';

  @override
  String newLocationReportsFound(int count, String inactiveMessage) {
    return '$count neue Standortberichte gefunden.$inactiveMessage';
  }

  @override
  String get couldNotUpdateLocations =>
      'Standorte konnten nicht aktualisiert werden. Prüfe den Endpoint und versuche es erneut.';

  @override
  String get couldNotLoadAccessories =>
      'Zubehör konnte nicht aus dem sicheren Speicher geladen werden.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get noLocationData =>
      'Noch keine Standortdaten. Aktualisiere, um die neuesten Berichte abzurufen.';

  @override
  String get fitAllAccessories => 'Alle Zubehörteile anzeigen';

  @override
  String get fitAllAccessoriesOnMap =>
      'Alle Zubehörteile auf der Karte anzeigen';

  @override
  String get fitAllHistoryLocations => 'Alle gefilterten Positionen anzeigen';

  @override
  String get fitAllHistoryLocationsOnMap =>
      'Alle gefilterten Positionen auf der Karte anzeigen';

  @override
  String showAccessory(String name) {
    return '$name anzeigen';
  }

  @override
  String get swipeForActions =>
      'Wische auf einem Gerät nach links oder rechts für Aktionen';

  @override
  String get noAccessories => 'Noch kein Zubehör';

  @override
  String get addAccessoryHint =>
      'Füge Zubehör hinzu oder importiere es, um seinen Standort hier zu sehen.';

  @override
  String get addAccessory => 'Zubehör hinzufügen';

  @override
  String get locationUnavailable => 'Kein Standort verfügbar';

  @override
  String get inactiveAccessories => 'Inaktives Zubehör';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get navigate => 'Navigieren';

  @override
  String get history => 'Verlauf';

  @override
  String get activate => 'Aktivieren';

  @override
  String get settings => 'Einstellungen';

  @override
  String get endpointUrl => 'URL des Macless-Haystack-Endpoints';

  @override
  String get endpointUsername => 'Benutzername für den Endpoint';

  @override
  String get endpointPassword => 'Passwort für den Endpoint';

  @override
  String get daysToFetch => 'Anzahl der Tage für den Standortabruf';

  @override
  String get latestLocationOnly => 'Nur letzter Standort';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get about => 'Über';

  @override
  String get supportDevelopment =>
      'Wenn dir dieses Projekt gefällt, kannst du seine Entwicklung unterstützen:';

  @override
  String get buyMeACoffee => 'Spendiere mir einen Kaffee';

  @override
  String get showDeviceLocation => 'Standort dieses Geräts anzeigen';

  @override
  String get fetchLocationsOnStartup => 'Standorte beim Start abrufen';

  @override
  String get isActive => 'Ist aktiv';

  @override
  String get changesSaved => 'Änderungen gespeichert!';

  @override
  String get resetAccessory => 'Zubehör zurücksetzen';

  @override
  String get deleteAccessory => 'Zubehör löschen';

  @override
  String get editAccessory => 'Bearbeiten';

  @override
  String get accessoryActions => 'Zubehöraktionen';

  @override
  String get allAccessoryDataDeleted =>
      'Alle aktuellen und historischen Daten wurden gelöscht';

  @override
  String get pickAColor => 'Farbe auswählen';

  @override
  String get color => 'Farbe';

  @override
  String get icon => 'Symbol';

  @override
  String get change => 'Ändern';

  @override
  String get importAccessory => 'Zubehör importieren';

  @override
  String get importFromJson => 'Aus JSON-Datei importieren';

  @override
  String get selectAccessoryConfiguration => 'Zubehörkonfiguration auswählen';

  @override
  String get createNewAccessory => 'Neues Zubehör erstellen';

  @override
  String get create => 'Erstellen';

  @override
  String lastSeen(String time) {
    return 'Zuletzt gesehen: $time';
  }

  @override
  String get never => 'Nie';

  @override
  String get keyImportFailed =>
      'Schlüsselimport fehlgeschlagen. Prüfe den privaten Schlüssel.';

  @override
  String get import => 'Importieren';

  @override
  String get exportAllAccessoriesJson => 'Alle Zubehörteile exportieren (JSON)';

  @override
  String get exportAccessoryJson => 'Zubehör exportieren (JSON)';

  @override
  String get exportHashedAdvertisementKey =>
      'Gehashten Werbeschlüssel exportieren (Base64)';

  @override
  String get exportAdvertisementKey => 'Werbeschlüssel exportieren (Base64)';

  @override
  String get exportPrivateKey => 'Privaten Schlüssel exportieren (Base64)';

  @override
  String exportKeysForAccessory(String name) {
    return 'Schlüssel für $name exportieren';
  }

  @override
  String get keyOverview => 'Schlüsselübersicht';

  @override
  String get privateKey => 'Privater Schlüssel:';

  @override
  String get privateKeyDescription =>
      'Geheimer Schlüssel zur Entschlüsselung von Standortberichten.';

  @override
  String get advertisementKey => 'Werbeschlüssel:';

  @override
  String get advertisementKeyDescription =>
      'Gekürzter öffentlicher Schlüssel, der über Bluetooth gesendet wird.';

  @override
  String get hashedAdvertisementKey => 'Gehashter Werbeschlüssel:';

  @override
  String get hashedAdvertisementKeyDescription =>
      'Wird zum Abrufen von Standortberichten vom Server verwendet.';

  @override
  String get accessory => 'Zubehör:';

  @override
  String get accessoryDescription =>
      'Eine Datei mit allen Informationen zum Zubehör.';

  @override
  String get close => 'Schließen';

  @override
  String get createOnly => 'Nur erstellen';

  @override
  String get createAndDeploy => 'Erstellen und bereitstellen';

  @override
  String get secureKeyPairNotice =>
      'Ein sicheres Schlüsselpaar wird automatisch für dich erstellt.';

  @override
  String get selectAccessories => 'Zubehör auswählen';

  @override
  String successfullyImported(int count) {
    return '$count Zubehörteile erfolgreich importiert.';
  }

  @override
  String get parseJsonError =>
      'Die JSON-Datei konnte nicht gelesen werden. Prüfe, ob sie korrekt formatiert ist.';

  @override
  String get importError => 'Ein Fehler ist aufgetreten.';

  @override
  String get unknownImportError =>
      'Ein unbekannter Fehler ist aufgetreten. Bitte versuche es erneut.';

  @override
  String get id => 'ID';

  @override
  String get name => 'Name';

  @override
  String get additionalKeys => 'Zusätzliche Schlüssel';

  @override
  String get privateKeyBase64 => 'Privater Schlüssel (Base64)';

  @override
  String get privateKeyRequired =>
      'Der private Schlüssel muss angegeben werden.';

  @override
  String get invalidBase64Key =>
      'Der Wert muss ein gültiger Base64-Schlüssel sein.';

  @override
  String get idRequired => 'Die ID muss angegeben werden.';

  @override
  String get idInteger => 'Die ID muss eine Ganzzahl sein.';

  @override
  String get nameRequired => 'Der Name muss angegeben werden.';

  @override
  String get nameLength =>
      'Der Name muss eine nicht leere Zeichenfolge mit maximal 30 Zeichen sein.';

  @override
  String get howToDeploy => 'Bereitstellung';

  @override
  String get deploymentCongratulations =>
      'Herzlichen Glückwunsch, du hast dein Zubehör erfolgreich erstellt!\nAls Nächstes musst du den generierten Schlüssel auf einem Bluetooth-Gerät bereitstellen. OpenHaystack unterstützt derzeit drei verschiedene Bereitstellungsziele:\nNordic nRF51, Espressif ESP32 und die generische Linux-HCI-Plattform.\nWeitere Informationen zur Bereitstellung findest du auf';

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
      'Für diese Firmware benötigst du einen Mikrocontroller der nRF51822-Plattform. Die bereitgestellte Firmware sendet den erstellten Schlüssel aus, damit er im Apple-Find-My-Netzwerk gefunden werden kann.';

  @override
  String get deploymentRequirementEsp32 =>
      'Für diese Firmware benötigst du einen Mikrocontroller der ESP32-Plattform. Die bereitgestellte Firmware sendet den erstellten Schlüssel aus, damit er im Apple-Find-My-Netzwerk gefunden werden kann.';

  @override
  String get deploymentRequirementLinux =>
      'Diese Methode benötigt nur ein Bluetooth-fähiges Linux-Gerät. Mit hcitool und einem bereitgestellten Skript sendet das Gerät den erstellten Schlüssel aus, damit er im Apple-Find-My-Netzwerk gefunden werden kann.';

  @override
  String get seeDeploymentGuide =>
      'Bereitstellungsanleitung auf GitHub ansehen';

  @override
  String get sendByMail => 'Per E-Mail senden';

  @override
  String get continueLabel => 'Weiter';

  @override
  String get requirements => 'Voraussetzungen';

  @override
  String get download => 'Herunterladen';

  @override
  String get build => 'Erstellen';

  @override
  String get firmwareDeployment => 'Firmware-Bereitstellung';

  @override
  String get usage => 'Verwendung';

  @override
  String get stepContinue => 'WEITER';

  @override
  String get finish => 'FERTIG';

  @override
  String get back => 'ZURÜCK';

  @override
  String get copy => 'Kopieren';

  @override
  String get refreshLocations => 'Standorte aktualisieren';

  @override
  String get updatingLocationsTooltip => 'Standorte werden aktualisiert';

  @override
  String get howManyDaysBack => 'Wie viele Tage zurück?';

  @override
  String get deploymentNrf51Title => 'nRF51822-Bereitstellung';

  @override
  String get deploymentEsp32Title => 'ESP32-Bereitstellung';

  @override
  String get deploymentLinuxTitle => 'Linux-HCI-Bereitstellung';

  @override
  String get firmwareNrf51Requirements =>
      'Zum Erstellen der Firmware wird die GNU Arm Embedded Toolchain benötigt.';

  @override
  String get firmwareDownload =>
      'Lade den Firmware-Quellcode von GitHub herunter und wechsle in den angegebenen Ordner.';

  @override
  String get firmwareNrf51Build =>
      'Ersetze public_key in main.c (anfangs OFFLINEFINEINGPUBLICKEYHERE!) durch den tatsächlichen Werbeschlüssel. Führe anschließend make aus, um die Firmware zu erstellen.';

  @override
  String get firmwareNrf51Deployment =>
      'Wenn die Firmware erfolgreich erstellt wurde, kann sie mit dem folgenden Befehl auf den Mikrocontroller übertragen werden.';

  @override
  String get fillMicrocontrollerVolume =>
      'Gib das Laufwerk deines Mikrocontrollers an.';

  @override
  String get firmwareEsp32Requirements =>
      'Zum Erstellen der ESP32-Firmware werden Espressifs IoT Development Framework (ESP-IDF), Python 3 und das venv-Modul benötigt.';

  @override
  String get firmwareEsp32Build =>
      'Führe den ESP-IDF-Befehl zum Erstellen der ESP32-Firmware aus.';

  @override
  String get firmwareEsp32Deployment =>
      'Wenn die Firmware erfolgreich erstellt wurde, kann sie auf den ESP32 geflasht werden. Dies erfolgt mit dem Skript flash_esp32.sh, das mit dem Werbeschlüssel des neu erstellten Zubehörs verwendet wird.';

  @override
  String get fillSerialPort =>
      'Gib den seriellen Port deines Mikrocontrollers an.';

  @override
  String get firmwareLinuxRequirements =>
      'Installiere hcitool auf einem Bluetooth-Low-Energy-Linux-Gerät, zum Beispiel einem Raspberry Pi. Zusätzlich muss Python 3 installiert sein.';

  @override
  String get firmwareLinuxDownload =>
      'Lade als Nächstes das Python-Skript herunter, das das HCI-Tool für BLE-Werbung konfiguriert.';

  @override
  String get firmwareLinuxUsage =>
      'Starte das Skript, um die BLE-Werbung zu beginnen.';

  @override
  String get colorLabel => 'Farbe: ';

  @override
  String get iconLabel => 'Symbol: ';

  @override
  String get nameLabel => 'Name';

  @override
  String get idLabel => 'ID';

  @override
  String get keyImportDescription =>
      'Gib die Zubehörparameter ein. Du findest sie in der exportierten Zubehördatei.';

  @override
  String get exportKeyExplanation => 'Schlüsselübersicht';

  @override
  String get deploymentKeyPlaceholder => '<ADVERTISEMENT_KEY>';

  @override
  String inactiveAccessoriesSkipped(int count) {
    return ' $count inaktive Zubehörteile übersprungen.';
  }

  @override
  String distanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String get justNow => ' · gerade eben';

  @override
  String minutesAgo(int count) {
    return ' · vor $count Min.';
  }

  @override
  String hoursAgo(int count) {
    return ' · vor $count Std.';
  }

  @override
  String daysAgo(int count) {
    return ' · vor $count Tg.';
  }

  @override
  String historyReports(String name, int count) {
    return '$name ($count Verlaufsberichte)';
  }

  @override
  String latitudeLongitude(String latitude, String longitude) {
    return 'Breite: $latitude, Länge: $longitude';
  }

  @override
  String get enableGeocoding => 'Adressauflösung aktivieren';

  @override
  String get geocodingDescriptionWebPrefix =>
      'Koordinaten werden an den externen Dienst ';

  @override
  String get geocodingDescriptionWebSuffix => ' übertragen.';

  @override
  String get geocodingDescriptionAndroid =>
      'Koordinaten werden an den Android-System-Geocoder übertragen.';

  @override
  String get geocodingDescriptionSystem =>
      'Koordinaten werden an den System-Geocoder übertragen.';

  @override
  String get geocodingEnableHint =>
      'Adressauflösung in den Einstellungen deaktiviert';

  @override
  String get geocodingRateLimitExceeded => 'Photon-Anfragelimit überschritten';

  @override
  String get historyOrder => 'Nr.';

  @override
  String get duration => 'Dauer';

  @override
  String get location => 'Ort';

  @override
  String get until => 'bis';
}
