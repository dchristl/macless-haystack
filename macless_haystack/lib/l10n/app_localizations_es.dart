// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Macless Haystack';

  @override
  String get locations => 'Ubicaciones';

  @override
  String get accessories => 'Accesorios';

  @override
  String get updatingLocations => 'Actualizando ubicaciones...';

  @override
  String get noUpdateYet => 'Aún no hay actualización';

  @override
  String newReportsAt(int count, String time) {
    return '$count informes nuevos · $time';
  }

  @override
  String get noNewLocations => 'No se encontraron ubicaciones nuevas.';

  @override
  String newLocationReportsFound(int count, String inactiveMessage) {
    return 'Se encontraron $count informes de ubicación nuevos.$inactiveMessage';
  }

  @override
  String get couldNotUpdateLocations =>
      'No se pudieron actualizar las ubicaciones. Comprueba el endpoint e inténtalo de nuevo.';

  @override
  String get couldNotLoadAccessories =>
      'No se pudieron cargar los accesorios desde el almacenamiento seguro.';

  @override
  String get retry => 'Reintentar';

  @override
  String get noLocationData =>
      'Aún no hay datos de ubicación. Actualiza para obtener los informes más recientes.';

  @override
  String get fitAllAccessories => 'Mostrar todos los accesorios';

  @override
  String get fitAllAccessoriesOnMap =>
      'Mostrar todos los accesorios en el mapa';

  @override
  String get fitAllHistoryLocations =>
      'Mostrar todas las ubicaciones filtradas';

  @override
  String get fitAllHistoryLocationsOnMap =>
      'Mostrar todas las ubicaciones filtradas en el mapa';

  @override
  String showAccessory(String name) {
    return 'Mostrar $name';
  }

  @override
  String get swipeForActions =>
      'Desliza un dispositivo a izquierda o derecha para ver las acciones';

  @override
  String get noAccessories => 'Aún no hay accesorios';

  @override
  String get addAccessoryHint =>
      'Añade o importa un accesorio para ver su ubicación aquí.';

  @override
  String get addAccessory => 'Añadir accesorio';

  @override
  String get locationUnavailable => 'Ubicación no disponible';

  @override
  String get inactiveAccessories => 'Accesorios inactivos';

  @override
  String get refresh => 'Actualizar';

  @override
  String get navigate => 'Navegar';

  @override
  String get history => 'Historial';

  @override
  String get activate => 'Activar';

  @override
  String get settings => 'Ajustes';

  @override
  String get endpointUrl => 'URL del endpoint de Macless Haystack';

  @override
  String get endpointUsername => 'Usuario del endpoint';

  @override
  String get endpointPassword => 'Contraseña del endpoint';

  @override
  String get daysToFetch => 'Número de días para obtener ubicaciones';

  @override
  String get latestLocationOnly => 'Solo la última ubicación';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get about => 'Acerca de';

  @override
  String get supportDevelopment =>
      'Si te gusta este proyecto, puedes apoyar su desarrollo:';

  @override
  String get buyMeACoffee => 'Invítame a un café';

  @override
  String get showDeviceLocation => 'Mostrar la ubicación de este dispositivo';

  @override
  String get fetchLocationsOnStartup => 'Obtener ubicaciones al iniciar';

  @override
  String get isActive => 'Está activo';

  @override
  String get changesSaved => '¡Cambios guardados!';

  @override
  String get resetAccessory => 'Restablecer accesorio';

  @override
  String get deleteAccessory => 'Eliminar accesorio';

  @override
  String get editAccessory => 'Editar';

  @override
  String get accessoryActions => 'Acciones del accesorio';

  @override
  String get allAccessoryDataDeleted =>
      'Se han eliminado todos los datos actuales e históricos';

  @override
  String get pickAColor => 'Elegir un color';

  @override
  String get color => 'Color';

  @override
  String get icon => 'Icono';

  @override
  String get change => 'Cambiar';

  @override
  String get importAccessory => 'Importar accesorio';

  @override
  String get importFromJson => 'Importar desde archivo JSON';

  @override
  String get selectAccessoryConfiguration =>
      'Seleccionar configuración del accesorio';

  @override
  String get createNewAccessory => 'Crear accesorio nuevo';

  @override
  String get create => 'Crear';

  @override
  String lastSeen(String time) {
    return 'Visto por última vez: $time';
  }

  @override
  String get never => 'Nunca';

  @override
  String get keyImportFailed =>
      'Error al importar la clave. Comprueba que la clave privada sea correcta.';

  @override
  String get import => 'Importar';

  @override
  String get exportAllAccessoriesJson => 'Exportar todos los accesorios (JSON)';

  @override
  String get exportAccessoryJson => 'Exportar accesorio (JSON)';

  @override
  String get exportHashedAdvertisementKey =>
      'Exportar clave de anuncio hash (Base64)';

  @override
  String get exportAdvertisementKey => 'Exportar clave de anuncio (Base64)';

  @override
  String get exportPrivateKey => 'Exportar clave privada (Base64)';

  @override
  String exportKeysForAccessory(String name) {
    return 'Exportar claves de $name';
  }

  @override
  String get keyOverview => 'Resumen de claves';

  @override
  String get privateKey => 'Clave privada:';

  @override
  String get privateKeyDescription =>
      'Clave secreta utilizada para descifrar informes de ubicación.';

  @override
  String get advertisementKey => 'Clave de anuncio:';

  @override
  String get advertisementKeyDescription =>
      'Clave pública abreviada enviada por Bluetooth.';

  @override
  String get hashedAdvertisementKey => 'Clave de anuncio hash:';

  @override
  String get hashedAdvertisementKeyDescription =>
      'Se utiliza para obtener informes de ubicación del servidor.';

  @override
  String get accessory => 'Accesorio:';

  @override
  String get accessoryDescription =>
      'Un archivo que contiene toda la información del accesorio.';

  @override
  String get close => 'Cerrar';

  @override
  String get createOnly => 'Crear solamente';

  @override
  String get createAndDeploy => 'Crear y desplegar';

  @override
  String get secureKeyPairNotice =>
      'Se generará automáticamente un par de claves seguro.';

  @override
  String get selectAccessories => 'Seleccionar accesorios';

  @override
  String successfullyImported(int count) {
    return 'Se importaron correctamente $count accesorios.';
  }

  @override
  String get parseJsonError =>
      'No se pudo analizar el archivo JSON. Comprueba que esté formateado correctamente.';

  @override
  String get importError => 'Se produjo un error.';

  @override
  String get unknownImportError =>
      'Se produjo un error desconocido. Inténtalo de nuevo.';

  @override
  String get id => 'ID';

  @override
  String get name => 'Nombre';

  @override
  String get additionalKeys => 'Claves adicionales';

  @override
  String get privateKeyBase64 => 'Clave privada (Base64)';

  @override
  String get privateKeyRequired => 'Debes proporcionar la clave privada.';

  @override
  String get invalidBase64Key => 'El valor debe ser una clave Base64 válida.';

  @override
  String get idRequired => 'Debes proporcionar el ID.';

  @override
  String get idInteger => 'El ID debe ser un número entero.';

  @override
  String get nameRequired => 'Debes proporcionar un nombre.';

  @override
  String get nameLength =>
      'El nombre debe ser una cadena no vacía de máximo 30 caracteres.';

  @override
  String get howToDeploy => 'Cómo desplegar';

  @override
  String get deploymentCongratulations =>
      '¡Enhorabuena, has creado correctamente tu accesorio!\nEl siguiente paso es desplegar la clave generada en un dispositivo Bluetooth. OpenHaystack admite actualmente tres destinos de despliegue:\nNordic nRF51, Espressif ESP32 y la plataforma Linux HCI genérica.\nPuedes encontrar más información sobre el despliegue en';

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
      'Para este firmware necesitas un microcontrolador nRF51822. El firmware proporcionado emitirá la clave creada para que pueda encontrarse en la red Buscar de Apple.';

  @override
  String get deploymentRequirementEsp32 =>
      'Para este firmware necesitas un microcontrolador ESP32. El firmware proporcionado emitirá la clave creada para que pueda encontrarse en la red Buscar de Apple.';

  @override
  String get deploymentRequirementLinux =>
      'Este método solo requiere un dispositivo Linux con Bluetooth. Mediante hcitool y un script proporcionado, el dispositivo anunciará la clave creada para que pueda encontrarse en la red Buscar de Apple.';

  @override
  String get seeDeploymentGuide => 'Ver la guía de despliegue en GitHub';

  @override
  String get sendByMail => 'Enviar por correo';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get requirements => 'Requisitos';

  @override
  String get download => 'Descargar';

  @override
  String get build => 'Compilar';

  @override
  String get firmwareDeployment => 'Despliegue del firmware';

  @override
  String get usage => 'Uso';

  @override
  String get stepContinue => 'CONTINUAR';

  @override
  String get finish => 'FINALIZAR';

  @override
  String get back => 'ATRÁS';

  @override
  String get copy => 'Copiar';

  @override
  String get refreshLocations => 'Actualizar ubicaciones';

  @override
  String get updatingLocationsTooltip => 'Actualizando ubicaciones';

  @override
  String get howManyDaysBack => '¿Cuántos días atrás?';

  @override
  String get deploymentNrf51Title => 'Despliegue nRF51822';

  @override
  String get deploymentEsp32Title => 'Despliegue ESP32';

  @override
  String get deploymentLinuxTitle => 'Despliegue Linux HCI';

  @override
  String get firmwareNrf51Requirements =>
      'Para compilar el firmware se necesita la GNU Arm Embedded Toolchain.';

  @override
  String get firmwareDownload =>
      'Descarga el código fuente del firmware desde GitHub y accede a la carpeta indicada.';

  @override
  String get firmwareNrf51Build =>
      'Sustituye public_key en main.c (inicialmente OFFLINEFINEINGPUBLICKEYHERE!) por la clave de anuncio real. Después ejecuta make para crear el firmware.';

  @override
  String get firmwareNrf51Deployment =>
      'Si el firmware se compila correctamente, puede instalarse en el microcontrolador con el siguiente comando.';

  @override
  String get fillMicrocontrollerVolume =>
      'Indica el volumen del microcontrolador.';

  @override
  String get firmwareEsp32Requirements =>
      'Para compilar el firmware ESP32 se necesita el IoT Development Framework de Espressif (ESP-IDF), Python 3 y el módulo venv.';

  @override
  String get firmwareEsp32Build =>
      'Ejecuta el comando de compilación de ESP-IDF para crear el firmware ESP32.';

  @override
  String get firmwareEsp32Deployment =>
      'Si el firmware se compila correctamente, puede grabarse en el ESP32 con el script flash_esp32.sh y la clave de anuncio del accesorio recién creado.';

  @override
  String get fillSerialPort => 'Indica el puerto serie del microcontrolador.';

  @override
  String get firmwareLinuxRequirements =>
      'Instala hcitool en un dispositivo Linux con Bluetooth Low Energy, por ejemplo una Raspberry Pi. También debes instalar Python 3.';

  @override
  String get firmwareLinuxDownload =>
      'A continuación, descarga el script de Python que configura la herramienta HCI para enviar anuncios BLE.';

  @override
  String get firmwareLinuxUsage =>
      'Ejecuta el script para iniciar los anuncios BLE.';

  @override
  String get colorLabel => 'Color: ';

  @override
  String get iconLabel => 'Icono: ';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get idLabel => 'ID';

  @override
  String get keyImportDescription =>
      'Introduce los parámetros del accesorio. Se encuentran en el archivo de accesorio exportado.';

  @override
  String get exportKeyExplanation => 'Resumen de claves';

  @override
  String get deploymentKeyPlaceholder => '<ADVERTISEMENT_KEY>';

  @override
  String inactiveAccessoriesSkipped(int count) {
    return ' Se omitieron $count accesorios inactivos.';
  }

  @override
  String distanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String get justNow => ' · ahora mismo';

  @override
  String minutesAgo(int count) {
    return ' · hace $count min';
  }

  @override
  String hoursAgo(int count) {
    return ' · hace $count h';
  }

  @override
  String daysAgo(int count) {
    return ' · hace $count d';
  }

  @override
  String historyReports(String name, int count) {
    return '$name ($count informes históricos)';
  }

  @override
  String latitudeLongitude(String latitude, String longitude) {
    return 'Lat: $latitude, Lon: $longitude';
  }

  @override
  String get enableGeocoding => 'Activar la búsqueda de direcciones';

  @override
  String get geocodingDescriptionWebPrefix =>
      'Las coordenadas se envían al servicio externo ';

  @override
  String get geocodingDescriptionWebSuffix => '.';

  @override
  String get geocodingDescriptionAndroid =>
      'Las coordenadas se envían al geocodificador del sistema Android.';

  @override
  String get geocodingDescriptionSystem =>
      'Las coordenadas se envían al geocodificador del sistema.';

  @override
  String get geocodingEnableHint =>
      'La búsqueda de direcciones está desactivada en Ajustes';

  @override
  String get geocodingRateLimitExceeded =>
      'Se ha superado el límite de solicitudes de Photon';

  @override
  String get historyOrder => 'N.º';

  @override
  String get duration => 'Duración';

  @override
  String get location => 'Ubicación';

  @override
  String get until => 'hasta';
}
