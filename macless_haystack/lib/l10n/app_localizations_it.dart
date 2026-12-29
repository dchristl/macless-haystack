// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Macless Haystack';

  @override
  String get locations => 'Posizioni';

  @override
  String get accessories => 'Accessori';

  @override
  String get updatingLocations => 'Aggiornamento delle posizioni...';

  @override
  String get noUpdateYet => 'Nessun aggiornamento';

  @override
  String newReportsAt(int count, String time) {
    return '$count nuovi report · $time';
  }

  @override
  String get noNewLocations => 'Nessuna nuova posizione trovata.';

  @override
  String newLocationReportsFound(int count, String inactiveMessage) {
    return 'Trovati $count nuovi report di posizione.$inactiveMessage';
  }

  @override
  String get couldNotUpdateLocations =>
      'Impossibile aggiornare le posizioni. Controlla l\'endpoint e riprova.';

  @override
  String get couldNotLoadAccessories =>
      'Impossibile caricare gli accessori dall\'archiviazione sicura.';

  @override
  String get retry => 'Riprova';

  @override
  String get noLocationData =>
      'Nessun dato di posizione. Aggiorna per ottenere gli ultimi report.';

  @override
  String get fitAllAccessories => 'Mostra tutti gli accessori';

  @override
  String get fitAllAccessoriesOnMap => 'Mostra tutti gli accessori sulla mappa';

  @override
  String get fitAllHistoryLocations => 'Mostra tutte le posizioni filtrate';

  @override
  String get fitAllHistoryLocationsOnMap =>
      'Mostra tutte le posizioni filtrate sulla mappa';

  @override
  String showAccessory(String name) {
    return 'Mostra $name';
  }

  @override
  String get swipeForActions =>
      'Scorri un dispositivo a sinistra o a destra per le azioni';

  @override
  String get noAccessories => 'Nessun accessorio';

  @override
  String get addAccessoryHint =>
      'Aggiungi o importa un accessorio per vederne la posizione qui.';

  @override
  String get addAccessory => 'Aggiungi accessorio';

  @override
  String get locationUnavailable => 'Posizione non disponibile';

  @override
  String get inactiveAccessories => 'Accessori inattivi';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get navigate => 'Naviga';

  @override
  String get history => 'Cronologia';

  @override
  String get activate => 'Attiva';

  @override
  String get settings => 'Impostazioni';

  @override
  String get endpointUrl => 'URL dell\'endpoint Macless Haystack';

  @override
  String get endpointUsername => 'Nome utente dell\'endpoint';

  @override
  String get endpointPassword => 'Password dell\'endpoint';

  @override
  String get daysToFetch => 'Numero di giorni per recuperare le posizioni';

  @override
  String get latestLocationOnly => 'Solo l\'ultima posizione';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get about => 'Informazioni';

  @override
  String get supportDevelopment =>
      'Se ti piace questo progetto, puoi sostenerne lo sviluppo:';

  @override
  String get buyMeACoffee => 'Offrimi un caffè';

  @override
  String get showDeviceLocation => 'Mostra la posizione di questo dispositivo';

  @override
  String get fetchLocationsOnStartup => 'Recupera le posizioni all\'avvio';

  @override
  String get isActive => 'Attivo';

  @override
  String get changesSaved => 'Modifiche salvate!';

  @override
  String get resetAccessory => 'Reimposta accessorio';

  @override
  String get deleteAccessory => 'Elimina accessorio';

  @override
  String get editAccessory => 'Modifica';

  @override
  String get accessoryActions => 'Azioni accessorio';

  @override
  String get allAccessoryDataDeleted =>
      'Tutti i dati attuali e storici sono stati eliminati';

  @override
  String get pickAColor => 'Scegli un colore';

  @override
  String get color => 'Colore';

  @override
  String get icon => 'Icona';

  @override
  String get change => 'Cambia';

  @override
  String get importAccessory => 'Importa accessorio';

  @override
  String get importFromJson => 'Importa da file JSON';

  @override
  String get selectAccessoryConfiguration =>
      'Seleziona configurazione accessorio';

  @override
  String get createNewAccessory => 'Crea nuovo accessorio';

  @override
  String get create => 'Crea';

  @override
  String lastSeen(String time) {
    return 'Ultimo rilevamento: $time';
  }

  @override
  String get never => 'Mai';

  @override
  String get keyImportFailed =>
      'Importazione della chiave non riuscita. Verifica la chiave privata.';

  @override
  String get import => 'Importa';

  @override
  String get exportAllAccessoriesJson => 'Esporta tutti gli accessori (JSON)';

  @override
  String get exportAccessoryJson => 'Esporta accessorio (JSON)';

  @override
  String get exportHashedAdvertisementKey =>
      'Esporta chiave annuncio hash (Base64)';

  @override
  String get exportAdvertisementKey => 'Esporta chiave annuncio (Base64)';

  @override
  String get exportPrivateKey => 'Esporta chiave privata (Base64)';

  @override
  String exportKeysForAccessory(String name) {
    return 'Esporta chiavi di $name';
  }

  @override
  String get keyOverview => 'Panoramica chiavi';

  @override
  String get privateKey => 'Chiave privata:';

  @override
  String get privateKeyDescription =>
      'Chiave segreta usata per decrittografare i rapporti di posizione.';

  @override
  String get advertisementKey => 'Chiave annuncio:';

  @override
  String get advertisementKeyDescription =>
      'Chiave pubblica abbreviata inviata tramite Bluetooth.';

  @override
  String get hashedAdvertisementKey => 'Chiave annuncio hash:';

  @override
  String get hashedAdvertisementKeyDescription =>
      'Usata per recuperare i rapporti di posizione dal server.';

  @override
  String get accessory => 'Accessorio:';

  @override
  String get accessoryDescription =>
      'Un file contenente tutte le informazioni sull\'accessorio.';

  @override
  String get close => 'Chiudi';

  @override
  String get createOnly => 'Crea soltanto';

  @override
  String get createAndDeploy => 'Crea e distribuisci';

  @override
  String get secureKeyPairNotice =>
      'Una coppia di chiavi sicura verrà generata automaticamente.';

  @override
  String get selectAccessories => 'Seleziona accessori';

  @override
  String successfullyImported(int count) {
    return '$count accessori importati correttamente.';
  }

  @override
  String get parseJsonError =>
      'Impossibile analizzare il file JSON. Verifica che sia formattato correttamente.';

  @override
  String get importError => 'Si è verificato un errore.';

  @override
  String get unknownImportError =>
      'Si è verificato un errore sconosciuto. Riprova.';

  @override
  String get id => 'ID';

  @override
  String get name => 'Nome';

  @override
  String get additionalKeys => 'Chiavi aggiuntive';

  @override
  String get privateKeyBase64 => 'Chiave privata (Base64)';

  @override
  String get privateKeyRequired => 'La chiave privata è obbligatoria.';

  @override
  String get invalidBase64Key =>
      'Il valore deve essere una chiave Base64 valida.';

  @override
  String get idRequired => 'L\'ID è obbligatorio.';

  @override
  String get idInteger => 'L\'ID deve essere un numero intero.';

  @override
  String get nameRequired => 'Il nome è obbligatorio.';

  @override
  String get nameLength =>
      'Il nome deve essere una stringa non vuota di massimo 30 caratteri.';

  @override
  String get howToDeploy => 'Come distribuire';

  @override
  String get deploymentCongratulations =>
      'Congratulazioni, hai creato correttamente il tuo accessorio!\nIl prossimo passo è distribuire la chiave generata su un dispositivo Bluetooth. OpenHaystack supporta attualmente tre destinazioni di distribuzione:\nNordic nRF51, Espressif ESP32 e la piattaforma Linux HCI generica.\nUlteriori informazioni sulla distribuzione sono disponibili su';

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
      'Per questo firmware serve un microcontrollore nRF51822. Il firmware fornito trasmetterà la chiave creata per renderla individuabile nella rete Dov\'è di Apple.';

  @override
  String get deploymentRequirementEsp32 =>
      'Per questo firmware serve un microcontrollore ESP32. Il firmware fornito trasmetterà la chiave creata per renderla individuabile nella rete Dov\'è di Apple.';

  @override
  String get deploymentRequirementLinux =>
      'Questo metodo richiede solo un dispositivo Linux con Bluetooth. Usando hcitool e uno script fornito, il dispositivo pubblicizzerà la chiave creata per renderla individuabile nella rete Dov\'è di Apple.';

  @override
  String get seeDeploymentGuide => 'Vedi la guida alla distribuzione su GitHub';

  @override
  String get sendByMail => 'Invia per e-mail';

  @override
  String get continueLabel => 'Continua';

  @override
  String get requirements => 'Requisiti';

  @override
  String get download => 'Scarica';

  @override
  String get build => 'Compila';

  @override
  String get firmwareDeployment => 'Distribuzione firmware';

  @override
  String get usage => 'Utilizzo';

  @override
  String get stepContinue => 'CONTINUA';

  @override
  String get finish => 'FINE';

  @override
  String get back => 'INDIETRO';

  @override
  String get copy => 'Copia';

  @override
  String get refreshLocations => 'Aggiorna posizioni';

  @override
  String get updatingLocationsTooltip => 'Aggiornamento posizioni';

  @override
  String get howManyDaysBack => 'Quanti giorni indietro?';

  @override
  String get deploymentNrf51Title => 'Distribuzione nRF51822';

  @override
  String get deploymentEsp32Title => 'Distribuzione ESP32';

  @override
  String get deploymentLinuxTitle => 'Distribuzione Linux HCI';

  @override
  String get firmwareNrf51Requirements =>
      'Per compilare il firmware è necessaria la GNU Arm Embedded Toolchain.';

  @override
  String get firmwareDownload =>
      'Scarica il codice sorgente del firmware da GitHub e accedi alla cartella indicata.';

  @override
  String get firmwareNrf51Build =>
      'Sostituisci public_key in main.c (inizialmente OFFLINEFINEINGPUBLICKEYHERE!) con la chiave annuncio reale. Esegui quindi make per creare il firmware.';

  @override
  String get firmwareNrf51Deployment =>
      'Se il firmware è stato compilato correttamente, può essere distribuito sul microcontrollore con il comando seguente.';

  @override
  String get fillMicrocontrollerVolume =>
      'Inserisci il volume del microcontrollore.';

  @override
  String get firmwareEsp32Requirements =>
      'Per compilare il firmware ESP32 sono necessari l\'IoT Development Framework di Espressif (ESP-IDF), Python 3 e il modulo venv.';

  @override
  String get firmwareEsp32Build =>
      'Esegui il comando di compilazione ESP-IDF per creare il firmware ESP32.';

  @override
  String get firmwareEsp32Deployment =>
      'Se il firmware è stato compilato correttamente, può essere installato sull\'ESP32 con lo script flash_esp32.sh e la chiave annuncio del nuovo accessorio.';

  @override
  String get fillSerialPort =>
      'Inserisci la porta seriale del microcontrollore.';

  @override
  String get firmwareLinuxRequirements =>
      'Installa hcitool su un dispositivo Linux Bluetooth Low Energy, ad esempio un Raspberry Pi. È necessario installare anche Python 3.';

  @override
  String get firmwareLinuxDownload =>
      'Scarica quindi lo script Python che configura lo strumento HCI per inviare annunci BLE.';

  @override
  String get firmwareLinuxUsage =>
      'Esegui lo script per avviare gli annunci BLE.';

  @override
  String get colorLabel => 'Colore: ';

  @override
  String get iconLabel => 'Icona: ';

  @override
  String get nameLabel => 'Nome';

  @override
  String get idLabel => 'ID';

  @override
  String get keyImportDescription =>
      'Inserisci i parametri dell\'accessorio. Si trovano nel file dell\'accessorio esportato.';

  @override
  String get exportKeyExplanation => 'Panoramica chiavi';

  @override
  String get deploymentKeyPlaceholder => '<ADVERTISEMENT_KEY>';

  @override
  String inactiveAccessoriesSkipped(int count) {
    return ' Ignorati $count accessori inattivi.';
  }

  @override
  String distanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String get justNow => ' · proprio ora';

  @override
  String minutesAgo(int count) {
    return ' · $count min fa';
  }

  @override
  String hoursAgo(int count) {
    return ' · $count ore fa';
  }

  @override
  String daysAgo(int count) {
    return ' · $count giorni fa';
  }

  @override
  String historyReports(String name, int count) {
    return '$name ($count rapporti storici)';
  }

  @override
  String latitudeLongitude(String latitude, String longitude) {
    return 'Lat: $latitude, Lon: $longitude';
  }

  @override
  String get enableGeocoding => 'Attiva la ricerca degli indirizzi';

  @override
  String get geocodingDescriptionWebPrefix =>
      'Le coordinate vengono inviate al servizio esterno ';

  @override
  String get geocodingDescriptionWebSuffix => '.';

  @override
  String get geocodingDescriptionAndroid =>
      'Le coordinate vengono inviate al geocoder di sistema Android.';

  @override
  String get geocodingDescriptionSystem =>
      'Le coordinate vengono inviate al geocoder di sistema.';

  @override
  String get geocodingEnableHint =>
      'La ricerca degli indirizzi è disattivata nelle impostazioni';

  @override
  String get geocodingRateLimitExceeded =>
      'Limite di richieste Photon superato';

  @override
  String get historyOrder => 'N.';

  @override
  String get duration => 'Durata';

  @override
  String get location => 'Luogo';

  @override
  String get until => 'fino alle';
}
