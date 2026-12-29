// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Macless Haystack';

  @override
  String get locations => 'Emplacements';

  @override
  String get accessories => 'Accessoires';

  @override
  String get updatingLocations => 'Mise à jour des emplacements...';

  @override
  String get noUpdateYet => 'Aucune mise à jour';

  @override
  String newReportsAt(int count, String time) {
    return '$count nouveaux rapports · $time';
  }

  @override
  String get noNewLocations => 'Aucun nouvel emplacement trouvé.';

  @override
  String newLocationReportsFound(int count, String inactiveMessage) {
    return '$count nouveaux rapports d\'emplacement trouvés.$inactiveMessage';
  }

  @override
  String get couldNotUpdateLocations =>
      'Impossible de mettre à jour les emplacements. Vérifiez le endpoint et réessayez.';

  @override
  String get couldNotLoadAccessories =>
      'Impossible de charger les accessoires depuis le stockage sécurisé.';

  @override
  String get retry => 'Réessayer';

  @override
  String get noLocationData =>
      'Aucune donnée d\'emplacement. Actualisez pour récupérer les derniers rapports.';

  @override
  String get fitAllAccessories => 'Afficher tous les accessoires';

  @override
  String get fitAllAccessoriesOnMap =>
      'Afficher tous les accessoires sur la carte';

  @override
  String get fitAllHistoryLocations => 'Afficher toutes les positions filtrées';

  @override
  String get fitAllHistoryLocationsOnMap =>
      'Afficher toutes les positions filtrées sur la carte';

  @override
  String showAccessory(String name) {
    return 'Afficher $name';
  }

  @override
  String get swipeForActions =>
      'Balayez un appareil vers la gauche ou la droite pour voir les actions';

  @override
  String get noAccessories => 'Aucun accessoire';

  @override
  String get addAccessoryHint =>
      'Ajoutez ou importez un accessoire pour voir son emplacement ici.';

  @override
  String get addAccessory => 'Ajouter un accessoire';

  @override
  String get locationUnavailable => 'Emplacement indisponible';

  @override
  String get inactiveAccessories => 'Accessoires inactifs';

  @override
  String get refresh => 'Actualiser';

  @override
  String get navigate => 'Naviguer';

  @override
  String get history => 'Historique';

  @override
  String get activate => 'Activer';

  @override
  String get settings => 'Paramètres';

  @override
  String get endpointUrl => 'URL de l\'endpoint Macless Haystack';

  @override
  String get endpointUsername => 'Nom d\'utilisateur de l\'endpoint';

  @override
  String get endpointPassword => 'Mot de passe de l\'endpoint';

  @override
  String get daysToFetch => 'Nombre de jours à récupérer';

  @override
  String get latestLocationOnly => 'Dernier emplacement uniquement';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get about => 'À propos';

  @override
  String get supportDevelopment =>
      'Si vous aimez ce projet, vous pouvez soutenir son développement :';

  @override
  String get buyMeACoffee => 'Offrez-moi un café';

  @override
  String get showDeviceLocation => 'Afficher l\'emplacement de cet appareil';

  @override
  String get fetchLocationsOnStartup =>
      'Récupérer les emplacements au démarrage';

  @override
  String get isActive => 'Actif';

  @override
  String get changesSaved => 'Modifications enregistrées !';

  @override
  String get resetAccessory => 'Réinitialiser l\'accessoire';

  @override
  String get deleteAccessory => 'Supprimer l\'accessoire';

  @override
  String get editAccessory => 'Modifier';

  @override
  String get accessoryActions => 'Actions de l\'accessoire';

  @override
  String get allAccessoryDataDeleted =>
      'Toutes les données actuelles et historiques ont été supprimées';

  @override
  String get pickAColor => 'Choisir une couleur';

  @override
  String get color => 'Couleur';

  @override
  String get icon => 'Icône';

  @override
  String get change => 'Modifier';

  @override
  String get importAccessory => 'Importer un accessoire';

  @override
  String get importFromJson => 'Importer depuis un fichier JSON';

  @override
  String get selectAccessoryConfiguration =>
      'Sélectionner la configuration de l\'accessoire';

  @override
  String get createNewAccessory => 'Créer un nouvel accessoire';

  @override
  String get create => 'Créer';

  @override
  String lastSeen(String time) {
    return 'Vu pour la dernière fois : $time';
  }

  @override
  String get never => 'Jamais';

  @override
  String get keyImportFailed =>
      'Échec de l\'importation de la clé. Vérifiez la clé privée.';

  @override
  String get import => 'Importer';

  @override
  String get exportAllAccessoriesJson => 'Exporter tous les accessoires (JSON)';

  @override
  String get exportAccessoryJson => 'Exporter l\'accessoire (JSON)';

  @override
  String get exportHashedAdvertisementKey =>
      'Exporter la clé d\'annonce hachée (Base64)';

  @override
  String get exportAdvertisementKey => 'Exporter la clé d\'annonce (Base64)';

  @override
  String get exportPrivateKey => 'Exporter la clé privée (Base64)';

  @override
  String exportKeysForAccessory(String name) {
    return 'Exporter les clés de $name';
  }

  @override
  String get keyOverview => 'Aperçu des clés';

  @override
  String get privateKey => 'Clé privée :';

  @override
  String get privateKeyDescription =>
      'Clé secrète utilisée pour déchiffrer les rapports de localisation.';

  @override
  String get advertisementKey => 'Clé d\'annonce :';

  @override
  String get advertisementKeyDescription =>
      'Clé publique raccourcie envoyée par Bluetooth.';

  @override
  String get hashedAdvertisementKey => 'Clé d\'annonce hachée :';

  @override
  String get hashedAdvertisementKeyDescription =>
      'Utilisée pour récupérer les rapports de localisation du serveur.';

  @override
  String get accessory => 'Accessoire :';

  @override
  String get accessoryDescription =>
      'Fichier contenant toutes les informations sur l\'accessoire.';

  @override
  String get close => 'Fermer';

  @override
  String get createOnly => 'Créer uniquement';

  @override
  String get createAndDeploy => 'Créer et déployer';

  @override
  String get secureKeyPairNotice =>
      'Une paire de clés sécurisée sera générée automatiquement.';

  @override
  String get selectAccessories => 'Sélectionner les accessoires';

  @override
  String successfullyImported(int count) {
    return '$count accessoires importés avec succès.';
  }

  @override
  String get parseJsonError =>
      'Impossible d\'analyser le fichier JSON. Vérifiez son format.';

  @override
  String get importError => 'Une erreur est survenue.';

  @override
  String get unknownImportError =>
      'Une erreur inconnue est survenue. Veuillez réessayer.';

  @override
  String get id => 'ID';

  @override
  String get name => 'Nom';

  @override
  String get additionalKeys => 'Clés supplémentaires';

  @override
  String get privateKeyBase64 => 'Clé privée (Base64)';

  @override
  String get privateKeyRequired => 'La clé privée est obligatoire.';

  @override
  String get invalidBase64Key => 'La valeur doit être une clé Base64 valide.';

  @override
  String get idRequired => 'L\'ID est obligatoire.';

  @override
  String get idInteger => 'L\'ID doit être un nombre entier.';

  @override
  String get nameRequired => 'Le nom est obligatoire.';

  @override
  String get nameLength =>
      'Le nom doit être une chaîne non vide de 30 caractères maximum.';

  @override
  String get howToDeploy => 'Comment déployer';

  @override
  String get deploymentCongratulations =>
      'Félicitations, votre accessoire a été créé avec succès !\nL\'étape suivante consiste à déployer la clé générée sur un appareil Bluetooth. OpenHaystack prend actuellement en charge trois cibles de déploiement :\nNordic nRF51, Espressif ESP32 et la plateforme Linux HCI générique.\nVous trouverez plus d\'informations sur le déploiement sur';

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
      'Pour ce firmware, vous avez besoin d\'un microcontrôleur nRF51822. Le firmware fourni émettra la clé créée afin qu\'elle puisse être trouvée sur le réseau Localiser d\'Apple.';

  @override
  String get deploymentRequirementEsp32 =>
      'Pour ce firmware, vous avez besoin d\'un microcontrôleur ESP32. Le firmware fourni émettra la clé créée afin qu\'elle puisse être trouvée sur le réseau Localiser d\'Apple.';

  @override
  String get deploymentRequirementLinux =>
      'Cette méthode nécessite uniquement un appareil Linux compatible Bluetooth. Avec hcitool et un script fourni, l\'appareil annonce la clé créée afin qu\'elle puisse être trouvée sur le réseau Localiser d\'Apple.';

  @override
  String get seeDeploymentGuide => 'Voir le guide de déploiement sur GitHub';

  @override
  String get sendByMail => 'Envoyer par e-mail';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get requirements => 'Prérequis';

  @override
  String get download => 'Télécharger';

  @override
  String get build => 'Compiler';

  @override
  String get firmwareDeployment => 'Déploiement du firmware';

  @override
  String get usage => 'Utilisation';

  @override
  String get stepContinue => 'CONTINUER';

  @override
  String get finish => 'TERMINER';

  @override
  String get back => 'RETOUR';

  @override
  String get copy => 'Copier';

  @override
  String get refreshLocations => 'Actualiser les emplacements';

  @override
  String get updatingLocationsTooltip => 'Actualisation des emplacements';

  @override
  String get howManyDaysBack => 'Combien de jours en arrière ?';

  @override
  String get deploymentNrf51Title => 'Déploiement nRF51822';

  @override
  String get deploymentEsp32Title => 'Déploiement ESP32';

  @override
  String get deploymentLinuxTitle => 'Déploiement Linux HCI';

  @override
  String get firmwareNrf51Requirements =>
      'La GNU Arm Embedded Toolchain est nécessaire pour compiler le firmware.';

  @override
  String get firmwareDownload =>
      'Téléchargez le code source du firmware depuis GitHub et accédez au dossier indiqué.';

  @override
  String get firmwareNrf51Build =>
      'Remplacez public_key dans main.c (initialement OFFLINEFINEINGPUBLICKEYHERE !) par la clé d\'annonce réelle. Exécutez ensuite make pour créer le firmware.';

  @override
  String get firmwareNrf51Deployment =>
      'Si le firmware est compilé avec succès, il peut être déployé sur le microcontrôleur avec la commande suivante.';

  @override
  String get fillMicrocontrollerVolume =>
      'Indiquez le volume de votre microcontrôleur.';

  @override
  String get firmwareEsp32Requirements =>
      'Pour compiler le firmware ESP32, l\'IoT Development Framework d\'Espressif (ESP-IDF), Python 3 et le module venv sont nécessaires.';

  @override
  String get firmwareEsp32Build =>
      'Exécutez la commande de compilation ESP-IDF pour créer le firmware ESP32.';

  @override
  String get firmwareEsp32Deployment =>
      'Si le firmware est compilé avec succès, il peut être flashé sur l\'ESP32 avec le script flash_esp32.sh et la clé d\'annonce du nouvel accessoire.';

  @override
  String get fillSerialPort =>
      'Indiquez le port série de votre microcontrôleur.';

  @override
  String get firmwareLinuxRequirements =>
      'Installez hcitool sur un appareil Linux Bluetooth Low Energy, par exemple un Raspberry Pi. Python 3 doit également être installé.';

  @override
  String get firmwareLinuxDownload =>
      'Téléchargez ensuite le script Python qui configure l\'outil HCI pour envoyer des annonces BLE.';

  @override
  String get firmwareLinuxUsage =>
      'Exécutez le script pour démarrer les annonces BLE.';

  @override
  String get colorLabel => 'Couleur : ';

  @override
  String get iconLabel => 'Icône : ';

  @override
  String get nameLabel => 'Nom';

  @override
  String get idLabel => 'ID';

  @override
  String get keyImportDescription =>
      'Saisissez les paramètres de l\'accessoire. Ils se trouvent dans le fichier d\'accessoire exporté.';

  @override
  String get exportKeyExplanation => 'Aperçu des clés';

  @override
  String get deploymentKeyPlaceholder => '<ADVERTISEMENT_KEY>';

  @override
  String inactiveAccessoriesSkipped(int count) {
    return ' $count accessoires inactifs ignorés.';
  }

  @override
  String distanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String get justNow => ' · à l\'instant';

  @override
  String minutesAgo(int count) {
    return ' · il y a $count min';
  }

  @override
  String hoursAgo(int count) {
    return ' · il y a $count h';
  }

  @override
  String daysAgo(int count) {
    return ' · il y a $count j';
  }

  @override
  String historyReports(String name, int count) {
    return '$name ($count rapports historiques)';
  }

  @override
  String latitudeLongitude(String latitude, String longitude) {
    return 'Lat : $latitude, Lng : $longitude';
  }

  @override
  String get enableGeocoding => 'Activer la recherche d’adresse';

  @override
  String get geocodingDescriptionWebPrefix =>
      'Les coordonnées sont envoyées au service externe ';

  @override
  String get geocodingDescriptionWebSuffix => '.';

  @override
  String get geocodingDescriptionAndroid =>
      'Les coordonnées sont envoyées au géocodeur système Android.';

  @override
  String get geocodingDescriptionSystem =>
      'Les coordonnées sont envoyées au géocodeur système.';

  @override
  String get geocodingEnableHint =>
      'La recherche d’adresse est désactivée dans les paramètres';

  @override
  String get geocodingRateLimitExceeded => 'Limite de requêtes Photon dépassée';

  @override
  String get historyOrder => 'N°';

  @override
  String get duration => 'Durée';

  @override
  String get location => 'Lieu';

  @override
  String get until => 'à';
}
