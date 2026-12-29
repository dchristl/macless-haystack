// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Macless Haystack';

  @override
  String get locations => 'Localizações';

  @override
  String get accessories => 'Acessórios';

  @override
  String get updatingLocations => 'A atualizar localizações...';

  @override
  String get noUpdateYet => 'Ainda sem atualização';

  @override
  String newReportsAt(int count, String time) {
    return '$count novos relatórios · $time';
  }

  @override
  String get noNewLocations => 'Não foram encontradas novas localizações.';

  @override
  String newLocationReportsFound(int count, String inactiveMessage) {
    return 'Foram encontrados $count novos relatórios de localização.$inactiveMessage';
  }

  @override
  String get couldNotUpdateLocations =>
      'Não foi possível atualizar as localizações. Verifique o endpoint e tente novamente.';

  @override
  String get couldNotLoadAccessories =>
      'Não foi possível carregar os acessórios do armazenamento seguro.';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get noLocationData =>
      'Ainda não existem dados de localização. Atualize para obter os relatórios mais recentes.';

  @override
  String get fitAllAccessories => 'Mostrar todos os acessórios';

  @override
  String get fitAllAccessoriesOnMap => 'Mostrar todos os acessórios no mapa';

  @override
  String get fitAllHistoryLocations =>
      'Mostrar todas as localizações filtradas';

  @override
  String get fitAllHistoryLocationsOnMap =>
      'Mostrar todas as localizações filtradas no mapa';

  @override
  String showAccessory(String name) {
    return 'Mostrar $name';
  }

  @override
  String get swipeForActions =>
      'Deslize um dispositivo para a esquerda ou direita para ver as ações';

  @override
  String get noAccessories => 'Ainda não existem acessórios';

  @override
  String get addAccessoryHint =>
      'Adicione ou importe um acessório para ver a sua localização aqui.';

  @override
  String get addAccessory => 'Adicionar acessório';

  @override
  String get locationUnavailable => 'Localização indisponível';

  @override
  String get inactiveAccessories => 'Acessórios inativos';

  @override
  String get refresh => 'Atualizar';

  @override
  String get navigate => 'Navegar';

  @override
  String get history => 'Histórico';

  @override
  String get activate => 'Ativar';

  @override
  String get settings => 'Definições';

  @override
  String get endpointUrl => 'URL do endpoint Macless Haystack';

  @override
  String get endpointUsername => 'Nome de utilizador do endpoint';

  @override
  String get endpointPassword => 'Palavra-passe do endpoint';

  @override
  String get daysToFetch => 'Número de dias para obter localizações';

  @override
  String get latestLocationOnly => 'Apenas a localização mais recente';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get about => 'Sobre';

  @override
  String get supportDevelopment =>
      'Se gosta deste projeto, pode apoiar o seu desenvolvimento:';

  @override
  String get buyMeACoffee => 'Ofereça-me um café';

  @override
  String get showDeviceLocation => 'Mostrar a localização deste dispositivo';

  @override
  String get fetchLocationsOnStartup => 'Obter localizações ao iniciar';

  @override
  String get isActive => 'Está ativo';

  @override
  String get changesSaved => 'Alterações guardadas!';

  @override
  String get resetAccessory => 'Repor acessório';

  @override
  String get deleteAccessory => 'Eliminar acessório';

  @override
  String get editAccessory => 'Editar';

  @override
  String get accessoryActions => 'Ações do acessório';

  @override
  String get allAccessoryDataDeleted =>
      'Todos os dados atuais e históricos foram eliminados';

  @override
  String get pickAColor => 'Escolher uma cor';

  @override
  String get color => 'Cor';

  @override
  String get icon => 'Ícone';

  @override
  String get change => 'Alterar';

  @override
  String get importAccessory => 'Importar acessório';

  @override
  String get importFromJson => 'Importar de ficheiro JSON';

  @override
  String get selectAccessoryConfiguration =>
      'Selecionar configuração do acessório';

  @override
  String get createNewAccessory => 'Criar novo acessório';

  @override
  String get create => 'Criar';

  @override
  String lastSeen(String time) {
    return 'Visto pela última vez: $time';
  }

  @override
  String get never => 'Nunca';

  @override
  String get keyImportFailed =>
      'Falha ao importar a chave. Verifique se a chave privada está correta.';

  @override
  String get import => 'Importar';

  @override
  String get exportAllAccessoriesJson => 'Exportar todos os acessórios (JSON)';

  @override
  String get exportAccessoryJson => 'Exportar acessório (JSON)';

  @override
  String get exportHashedAdvertisementKey =>
      'Exportar chave de anúncio com hash (Base64)';

  @override
  String get exportAdvertisementKey => 'Exportar chave de anúncio (Base64)';

  @override
  String get exportPrivateKey => 'Exportar chave privada (Base64)';

  @override
  String exportKeysForAccessory(String name) {
    return 'Exportar chaves de $name';
  }

  @override
  String get keyOverview => 'Visão geral das chaves';

  @override
  String get privateKey => 'Chave privada:';

  @override
  String get privateKeyDescription =>
      'Chave secreta usada para desencriptar relatórios de localização.';

  @override
  String get advertisementKey => 'Chave de anúncio:';

  @override
  String get advertisementKeyDescription =>
      'Chave pública abreviada enviada por Bluetooth.';

  @override
  String get hashedAdvertisementKey => 'Chave de anúncio com hash:';

  @override
  String get hashedAdvertisementKeyDescription =>
      'Usada para obter relatórios de localização do servidor.';

  @override
  String get accessory => 'Acessório:';

  @override
  String get accessoryDescription =>
      'Um ficheiro que contém todas as informações sobre o acessório.';

  @override
  String get close => 'Fechar';

  @override
  String get createOnly => 'Criar apenas';

  @override
  String get createAndDeploy => 'Criar e implementar';

  @override
  String get secureKeyPairNotice =>
      'Será gerado automaticamente um par de chaves seguro.';

  @override
  String get selectAccessories => 'Selecionar acessórios';

  @override
  String successfullyImported(int count) {
    return '$count acessórios importados com sucesso.';
  }

  @override
  String get parseJsonError =>
      'Não foi possível analisar o ficheiro JSON. Verifique se está formatado corretamente.';

  @override
  String get importError => 'Ocorreu um erro.';

  @override
  String get unknownImportError =>
      'Ocorreu um erro desconhecido. Tente novamente.';

  @override
  String get id => 'ID';

  @override
  String get name => 'Nome';

  @override
  String get additionalKeys => 'Chaves adicionais';

  @override
  String get privateKeyBase64 => 'Chave privada (Base64)';

  @override
  String get privateKeyRequired => 'A chave privada é obrigatória.';

  @override
  String get invalidBase64Key => 'O valor tem de ser uma chave Base64 válida.';

  @override
  String get idRequired => 'O ID é obrigatório.';

  @override
  String get idInteger => 'O ID tem de ser um número inteiro.';

  @override
  String get nameRequired => 'O nome é obrigatório.';

  @override
  String get nameLength =>
      'O nome tem de ser uma cadeia não vazia com no máximo 30 caracteres.';

  @override
  String get howToDeploy => 'Como implementar';

  @override
  String get deploymentCongratulations =>
      'Parabéns, criou o seu acessório com sucesso!\nO próximo passo é implementar a chave gerada num dispositivo Bluetooth. O OpenHaystack suporta atualmente três destinos de implementação:\nNordic nRF51, Espressif ESP32 e a plataforma Linux HCI genérica.\nPode encontrar mais informações sobre a implementação em';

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
      'Para este firmware precisa de um microcontrolador nRF51822. O firmware fornecido transmitirá a chave criada para que possa ser encontrada na rede Encontrar da Apple.';

  @override
  String get deploymentRequirementEsp32 =>
      'Para este firmware precisa de um microcontrolador ESP32. O firmware fornecido transmitirá a chave criada para que possa ser encontrada na rede Encontrar da Apple.';

  @override
  String get deploymentRequirementLinux =>
      'Este método requer apenas um dispositivo Linux com Bluetooth. Usando o hcitool e um script fornecido, o dispositivo anuncia a chave criada para que possa ser encontrada na rede Encontrar da Apple.';

  @override
  String get seeDeploymentGuide => 'Ver o guia de implementação no GitHub';

  @override
  String get sendByMail => 'Enviar por e-mail';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get requirements => 'Requisitos';

  @override
  String get download => 'Transferir';

  @override
  String get build => 'Compilar';

  @override
  String get firmwareDeployment => 'Implementação do firmware';

  @override
  String get usage => 'Utilização';

  @override
  String get stepContinue => 'CONTINUAR';

  @override
  String get finish => 'CONCLUIR';

  @override
  String get back => 'VOLTAR';

  @override
  String get copy => 'Copiar';

  @override
  String get refreshLocations => 'Atualizar localizações';

  @override
  String get updatingLocationsTooltip => 'A atualizar localizações';

  @override
  String get howManyDaysBack => 'Quantos dias para trás?';

  @override
  String get deploymentNrf51Title => 'Implementação nRF51822';

  @override
  String get deploymentEsp32Title => 'Implementação ESP32';

  @override
  String get deploymentLinuxTitle => 'Implementação Linux HCI';

  @override
  String get firmwareNrf51Requirements =>
      'Para compilar o firmware é necessária a GNU Arm Embedded Toolchain.';

  @override
  String get firmwareDownload =>
      'Transfira o código-fonte do firmware do GitHub e aceda à pasta indicada.';

  @override
  String get firmwareNrf51Build =>
      'Substitua public_key em main.c (inicialmente OFFLINEFINEINGPUBLICKEYHERE!) pela chave de anúncio real. Em seguida, execute make para criar o firmware.';

  @override
  String get firmwareNrf51Deployment =>
      'Se o firmware for compilado com sucesso, pode ser implementado no microcontrolador com o seguinte comando.';

  @override
  String get fillMicrocontrollerVolume =>
      'Indique o volume do microcontrolador.';

  @override
  String get firmwareEsp32Requirements =>
      'Para compilar o firmware ESP32 são necessários o IoT Development Framework da Espressif (ESP-IDF), Python 3 e o módulo venv.';

  @override
  String get firmwareEsp32Build =>
      'Execute o comando de compilação ESP-IDF para criar o firmware ESP32.';

  @override
  String get firmwareEsp32Deployment =>
      'Se o firmware for compilado com sucesso, pode ser gravado no ESP32 com o script flash_esp32.sh e a chave de anúncio do novo acessório.';

  @override
  String get fillSerialPort => 'Indique a porta série do microcontrolador.';

  @override
  String get firmwareLinuxRequirements =>
      'Instale o hcitool num dispositivo Linux com Bluetooth Low Energy, por exemplo, um Raspberry Pi. Também é necessário instalar o Python 3.';

  @override
  String get firmwareLinuxDownload =>
      'Em seguida, transfira o script Python que configura a ferramenta HCI para enviar anúncios BLE.';

  @override
  String get firmwareLinuxUsage =>
      'Execute o script para iniciar os anúncios BLE.';

  @override
  String get colorLabel => 'Cor: ';

  @override
  String get iconLabel => 'Ícone: ';

  @override
  String get nameLabel => 'Nome';

  @override
  String get idLabel => 'ID';

  @override
  String get keyImportDescription =>
      'Introduza os parâmetros do acessório. Encontram-se no ficheiro de acessório exportado.';

  @override
  String get exportKeyExplanation => 'Visão geral das chaves';

  @override
  String get deploymentKeyPlaceholder => '<ADVERTISEMENT_KEY>';

  @override
  String inactiveAccessoriesSkipped(int count) {
    return ' Foram ignorados $count acessórios inativos.';
  }

  @override
  String distanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String get justNow => ' · agora mesmo';

  @override
  String minutesAgo(int count) {
    return ' · há $count min';
  }

  @override
  String hoursAgo(int count) {
    return ' · há $count h';
  }

  @override
  String daysAgo(int count) {
    return ' · há $count d';
  }

  @override
  String historyReports(String name, int count) {
    return '$name ($count relatórios históricos)';
  }

  @override
  String latitudeLongitude(String latitude, String longitude) {
    return 'Lat: $latitude, Lon: $longitude';
  }

  @override
  String get enableGeocoding => 'Ativar pesquisa de endereços';

  @override
  String get geocodingDescriptionWebPrefix =>
      'As coordenadas são enviadas para o serviço externo ';

  @override
  String get geocodingDescriptionWebSuffix => '.';

  @override
  String get geocodingDescriptionAndroid =>
      'As coordenadas são enviadas para o geocodificador do sistema Android.';

  @override
  String get geocodingDescriptionSystem =>
      'As coordenadas são enviadas para o geocodificador do sistema.';

  @override
  String get geocodingEnableHint =>
      'A pesquisa de endereços está desativada nas definições';

  @override
  String get geocodingRateLimitExceeded =>
      'Limite de pedidos do Photon excedido';

  @override
  String get historyOrder => 'N.º';

  @override
  String get duration => 'Duração';

  @override
  String get location => 'Local';

  @override
  String get until => 'até';
}
