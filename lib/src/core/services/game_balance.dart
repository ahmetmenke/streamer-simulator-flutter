import 'dart:math';

class GameBalance {
  static const int maxHardwareLevel = 50;
  static const int targetCompletionHours = 200;
  static const double shutdownTemperature = 100;
  static const double shutdownPcLoad = 100;
  static const double warningTemperature = 86;
  static const double warningPcLoad = 86;

  static const Map<String, String> hardwareNames = {
    'cpu': 'Islemci',
    'gpu': 'Ekran Karti',
    'ram': 'RAM',
    'cooler': 'Sogutucu',
  };

  static const Map<String, int> baseUpgradeCosts = {
    'cpu': 90,
    'gpu': 110,
    'ram': 70,
    'cooler': 80,
  };

  static Map<String, int> initialHardware() {
    return {'cpu': 1, 'gpu': 1, 'ram': 1, 'cooler': 1};
  }

  static int upgradeCost(String part, int currentLevel) {
    if (currentLevel >= maxHardwareLevel) return 0;
    final base = baseUpgradeCosts[part] ?? 100;
    if (currentLevel <= 5) {
      return (base * pow(1.32, currentLevel - 1)).round();
    }

    final lateSteps = currentLevel - 5;
    final midCost = base * pow(1.32, 4);
    return (midCost * pow(1.215, lateSteps)).round();
  }

  static int worldRank(int followers) {
    if (followers <= 0) return 5500;
    if (followers < 500) return max(3500, 5500 - followers * 4);
    if (followers < 5000) {
      return max(1000, 3500 - ((followers - 500) * 0.56).round());
    }
    if (followers < 50000) {
      return max(100, 1000 - ((followers - 5000) * 0.02).round());
    }
    if (followers < 250000) {
      return max(10, 100 - ((followers - 50000) / 2300).round());
    }
    return max(1, 10 - ((followers - 250000) / 90000).round());
  }

  static int turkeyRank(int followers) {
    return max(1, (worldRank(followers) / 5).ceil());
  }

  static int levelFromFollowers(int followers) {
    return max(1, sqrt(followers / 120).floor() + 1);
  }

  static int baseViewers(int followers, Map<String, int> hardware) {
    final qualityBonus = hardware.values.fold<int>(
      0,
      (sum, level) => sum + level,
    );
    return max(2, 4 + (followers * 0.052).round() + qualityBonus ~/ 6);
  }

  static double followerGrowthPerSecond({
    required int viewers,
    required double hype,
  }) {
    final retention = 0.65 + hype * 0.85;
    return max(0.015, viewers * 0.0105 * retention);
  }

  static double moneyGrowthPerSecond({
    required int viewers,
    required double hype,
  }) {
    final retention = 0.75 + hype * 0.7;
    return max(0.04, viewers * 0.0065 * retention);
  }

  static int donationAmount(Random random, int followers) {
    final tierBonus = followers < 1000
        ? 0
        : followers < 10000
        ? 20
        : followers < 75000
        ? 80
        : 180;
    return 8 + tierBonus + random.nextInt(32 + tierBonus ~/ 2);
  }

  static double initialTemperature(Map<String, int> hardware) {
    final cooler = hardware['cooler'] ?? 1;
    final cpu = hardware['cpu'] ?? 1;
    final gpu = hardware['gpu'] ?? 1;
    final powerGap = max(0, max(cpu, gpu) - cooler);
    return (38 + powerGap * 1.4 - cooler * 0.12).clamp(34.0, 58.0);
  }

  static double initialPcLoad(Map<String, int> hardware) {
    final cpu = hardware['cpu'] ?? 1;
    final gpu = hardware['gpu'] ?? 1;
    final ram = hardware['ram'] ?? 1;
    final weakPartGap = max(0, max(cpu, gpu) - ram);
    return (24 + weakPartGap * 1.8 - min(cpu, ram) * 0.10).clamp(18.0, 56.0);
  }

  static double heatIncrease(Map<String, int> hardware, int viewers) {
    final cooler = hardware['cooler'] ?? 1;
    final cpu = hardware['cpu'] ?? 1;
    final gpu = hardware['gpu'] ?? 1;
    final strongestPower = max(cpu, gpu);
    final coolingDeficit = max(0, strongestPower - cooler);
    final viewerPressure = min(1.0, sqrt(max(0, viewers)) / 120);
    final weakCoolingPenalty = coolingDeficit * 0.045;
    final coolingRelief = min(0.42, cooler * 0.018);
    final base = 0.18 + viewerPressure * 0.34 + weakCoolingPenalty;
    return (base - coolingRelief).clamp(0.035, 1.05);
  }

  static double loadIncrease(Map<String, int> hardware, int viewers) {
    final cpu = hardware['cpu'] ?? 1;
    final gpu = hardware['gpu'] ?? 1;
    final ram = hardware['ram'] ?? 1;
    final processing = (cpu * 0.62) + (gpu * 0.24) + (ram * 0.14);
    final memoryDeficit = max(0, max(cpu, gpu) - ram);
    final cpuDeficit = max(0, gpu - cpu);
    final viewerPressure = min(1.0, sqrt(max(0, viewers)) / 115);
    final bottleneckPenalty = memoryDeficit * 0.040 + cpuDeficit * 0.025;
    final hardwareRelief = min(0.44, processing * 0.014);
    final base = 0.16 + viewerPressure * 0.38 + bottleneckPenalty;
    return (base - hardwareRelief).clamp(0.030, 1.08);
  }

  static String? hardwareShutdownReason({
    required double temperature,
    required double pcLoad,
  }) {
    if (temperature >= shutdownTemperature) {
      return "Bilgisayar çok ısındı";
    }
    if (pcLoad >= shutdownPcLoad) {
      return "Bilgisayar yükten çöktü";
    }
    return null;
  }

  static List<Map<String, dynamic>> sponsorOffersForFollowers(int followers) {
    final allOffers = [
      _offer(
        120,
        'local_juice',
        'Meyve Suyu+',
        180,
        90,
        2,
        'Yayinda urunu tanit',
        'Kucuk ama risksiz baslangic sponsoru.',
        'MS',
        0xFF22C55E,
      ),
      _offer(
        120,
        'mini_cookie',
        'Kurabiye Kutusu',
        210,
        100,
        2,
        'Yayinda atistirmalik goster',
        'Ilk reklam deneyimi icin dusuk riskli teklif.',
        'KK',
        0xFFF59E0B,
      ),
      _offer(
        120,
        'pixel_cafe',
        'Pixel Cafe',
        240,
        120,
        2,
        'Yayinda kahve molasi ver',
        'Yerel markalar seni fark etmeye basladi.',
        'PC',
        0xFF8B5CF6,
      ),
      _offer(
        120,
        'indie_keys',
        'IndieKey',
        260,
        130,
        3,
        'Yayinda oyun kodu duyurusu yap',
        'Kucuk oyun markalarindan baslangic teklifi.',
        'IK',
        0xFF38BDF8,
      ),
      _offer(
        120,
        'clip_box',
        'ClipBox',
        300,
        150,
        3,
        'Yayindan bir klip paylas',
        'Klip uretmeyi odullendiren erken sponsor.',
        'CB',
        0xFFEC4899,
      ),
      _offer(
        500,
        'snack_start',
        'Atistir Pro',
        420,
        210,
        3,
        'Yayinda atistirmalik molasi ver',
        'Yeni yayinlara duzenli odeme saglar.',
        'AP',
        0xFFF97316,
      ),
      _offer(
        500,
        'mouse_pad',
        'PadZone',
        480,
        240,
        3,
        'Mousepad tanitimi yap',
        'Ekipman tarafina giris sponsoru.',
        'PZ',
        0xFF06B6D4,
      ),
      _offer(
        500,
        'sound_pop',
        'SoundPop',
        540,
        280,
        3,
        'Yayinda kulakliktan bahset',
        'Ses ekipmani seven izleyicilere uygun.',
        'SP',
        0xFFA855F7,
      ),
      _offer(
        500,
        'night_noodle',
        'Gece Noodle',
        620,
        320,
        4,
        'Gece yayinda noodle molasi ver',
        'Uzun yayinlara uygun eglenceli teklif.',
        'GN',
        0xFFEF4444,
      ),
      _offer(
        500,
        'avatar_store',
        'Avatar Store',
        700,
        360,
        4,
        'Yayinda avatar kodu duyur',
        'Kozmetik odakli orta riskli erken sponsor.',
        'AS',
        0xFF14B8A6,
      ),
      _offer(
        1500,
        'energy_low',
        'Enerji X',
        860,
        480,
        4,
        'Yayinda enerji icecegi molasi ver',
        'Orta riskli, iyi gelirli erken sponsor.',
        'EX',
        0xFFEAB308,
      ),
      _offer(
        1500,
        'stream_lamp',
        'LumaDesk',
        980,
        540,
        4,
        'Masa isigi sponsorunu tanit',
        'Setup goruntusunu one cikaran marka.',
        'LD',
        0xFF60A5FA,
      ),
      _offer(
        1500,
        'chat_bot',
        'ChatBot Plus',
        1120,
        620,
        4,
        'Chat komutunu yayinda kullan',
        'Etkilesim odakli guvenli sponsor.',
        'CP',
        0xFF10B981,
      ),
      _offer(
        1500,
        'retro_soda',
        'Retro Soda',
        1250,
        700,
        5,
        'Yayinda retro soda reklamini yap',
        'Kitle buyurken gelen renkli marka.',
        'RS',
        0xFFFB7185,
      ),
      _offer(
        1500,
        'skin_market',
        'SkinMarket',
        1420,
        820,
        5,
        'Yayinda skin kodu duyur',
        'Oyuncu kitlesine dogrudan hitap eder.',
        'SM',
        0xFF818CF8,
      ),
      _offer(
        3500,
        'razer_basic',
        'Razer Gaming',
        1700,
        980,
        5,
        'Yayinda ekipman tanitimi yap',
        'Ekipman markalari kanalina dikkat etmeye basladi.',
        'RG',
        0xFF22C55E,
      ),
      _offer(
        3500,
        'turbo_net',
        'TurboNet',
        1900,
        1100,
        5,
        'Yayin kalitesi sponsorunu duyur',
        'Baglanti kalitesini one cikarir.',
        'TN',
        0xFF0EA5E9,
      ),
      _offer(
        3500,
        'pro_mic',
        'ProMic',
        2150,
        1250,
        6,
        'Mikrofon tanitimi yap',
        'Yayin sesi uzerinden marka baglar.',
        'PM',
        0xFFF43F5E,
      ),
      _offer(
        3500,
        'gamer_fuel',
        'Gamer Fuel',
        2450,
        1450,
        6,
        'Yayinda icecek gorevini tamamla',
        'Daha sik tekrar eden orta riskli sponsor.',
        'GF',
        0xFF84CC16,
      ),
      _offer(
        3500,
        'byte_bank',
        'ByteBank',
        2750,
        1650,
        6,
        'Yayinda dijital kart duyurusu yap',
        'Finans sponsorlarina ilk gecis.',
        'BB',
        0xFF6366F1,
      ),
      _offer(
        10000,
        'fiber_mid',
        'FiberNet',
        3200,
        1900,
        6,
        'Yayin basinda sponsor duyurusu yap',
        'Daha uzun kontrat, daha guclu odeme.',
        'FN',
        0xFF06B6D4,
      ),
      _offer(
        10000,
        'desk_master',
        'DeskMaster',
        3600,
        2150,
        6,
        'Yayinda masa setupini goster',
        'Setup upgrade akisini destekler.',
        'DM',
        0xFF64748B,
      ),
      _offer(
        10000,
        'cooler_co',
        'CoolerCo',
        4100,
        2450,
        7,
        'Sogutucu sponsorunu tanit',
        'Donanim sicakligi temasina uygun marka.',
        'CC',
        0xFF67E8F9,
      ),
      _offer(
        10000,
        'game_pass_tr',
        'GamePass TR',
        4700,
        2850,
        7,
        'Yayinda abonelik kodu duyur',
        'Buyuyen kanala iyi gelir saglar.',
        'GP',
        0xFF4ADE80,
      ),
      _offer(
        10000,
        'rgb_lab',
        'RGB Lab',
        5300,
        3300,
        7,
        'Yayinda RGB urun tanit',
        'Gorsel setup odakli sponsor.',
        'RL',
        0xFFD946EF,
      ),
      _offer(
        25000,
        'chair_mid',
        'ProKoltuk',
        6200,
        3900,
        7,
        'Yayinda koltuk reklamini yap',
        'Buyuyen kanallar icin duzenli sponsor.',
        'PK',
        0xFFF97316,
      ),
      _offer(
        25000,
        'phone_plus',
        'PhonePlus',
        7100,
        4500,
        8,
        'Telefon kampanyasini duyur',
        'Daha genis kitleye acilan marka.',
        'PP',
        0xFF3B82F6,
      ),
      _offer(
        25000,
        'fast_food',
        'BurgerByte',
        8000,
        5200,
        8,
        'Yayinda menuyu tanit',
        'Yuksek odemeli yemek sponsoru.',
        'BY',
        0xFFEF4444,
      ),
      _offer(
        25000,
        'cloud_save',
        'CloudSave',
        9100,
        5900,
        8,
        'Bulut kayit sponsorunu anlat',
        'Teknoloji kitlesiyle uyumlu kontrat.',
        'CS',
        0xFF06B6D4,
      ),
      _offer(
        25000,
        'espor_shop',
        'E-Spor Shop',
        10300,
        6800,
        9,
        'Yayinda forma kodu duyur',
        'Sadik kitleye urun satisi hedefler.',
        'ES',
        0xFF8B5CF6,
      ),
      _offer(
        75000,
        'global_elite',
        'GlobalTech',
        12000,
        8200,
        9,
        'Prime time sponsor bloklarini tamamla',
        'Yuksek odeme, yuksek ceza.',
        'GT',
        0xFF2563EB,
      ),
      _offer(
        75000,
        'stream_deck',
        'DeckPro',
        13400,
        9100,
        9,
        'Yayinda kontrol panelini tanit',
        'Profesyonel yayin algisini guclendirir.',
        'DP',
        0xFF10B981,
      ),
      _offer(
        75000,
        'ultra_gpu',
        'UltraGPU',
        15100,
        10400,
        10,
        'Ekran karti kampanyasini duyur',
        'Gec oyun donanim sponsoru.',
        'UG',
        0xFF9333EA,
      ),
      _offer(
        75000,
        'travel_live',
        'LiveTrip',
        16800,
        11700,
        10,
        'Ozel yayin etkinligini duyur',
        'Etkinlik ve gezi markasi.',
        'LT',
        0xFFF59E0B,
      ),
      _offer(
        75000,
        'secure_vpn',
        'SecureVPN',
        18700,
        13200,
        10,
        'VPN sponsor komutunu kullan',
        'Global izleyiciye uygun ust seviye teklif.',
        'SV',
        0xFF14B8A6,
      ),
      _offer(
        180000,
        'mega_drink',
        'Mega Energy',
        21500,
        15200,
        10,
        'Yayinda marka gorevlerini tamamla',
        'Oyunun ust seviye kontratlarindan biri.',
        'ME',
        0xFFEAB308,
      ),
      _offer(
        180000,
        'nova_mobile',
        'Nova Mobile',
        24500,
        17600,
        11,
        'Amiral gemisi telefonu tanit',
        'Elit kitleye yuksek odemeli teknoloji sponsoru.',
        'NM',
        0xFF38BDF8,
      ),
      _offer(
        180000,
        'prime_arena',
        'Prime Arena',
        27800,
        20400,
        11,
        'Turnuva duyurusunu yayinda yap',
        'Buyuk etkinlik sponsor anlasmasi.',
        'PA',
        0xFFF43F5E,
      ),
      _offer(
        180000,
        'creator_card',
        'CreatorCard',
        31500,
        23600,
        12,
        'Kart kampanyasini yayinda anlat',
        'Cok yuksek riskli finans kontrati.',
        'CR',
        0xFF6366F1,
      ),
      _offer(
        180000,
        'legend_pc',
        'Legend PC',
        36000,
        27500,
        12,
        'Hazir sistem sponsorunu tanit',
        'Final seviye donanim markasi.',
        'LP',
        0xFF22C55E,
      ),
    ];

    return allOffers
        .where((offer) => followers >= (offer['requiredFollowers'] as int))
        .toList();
  }

  static Map<String, dynamic> _offer(
    int requiredFollowers,
    String id,
    String brand,
    int payment,
    int penalty,
    int requiredStreams,
    String task,
    String note,
    String logoText,
    int colorValue,
  ) {
    return {
      'id': id,
      'brand': brand,
      'requiredFollowers': requiredFollowers,
      'paymentAmount': payment,
      'penaltyAmount': penalty,
      'requiredStreams': requiredStreams,
      'completedStreams': 0,
      'taskTitle': task,
      'note': note,
      'logoText': logoText,
      'colorValue': colorValue,
      'active': true,
      'collectedPenalty': false,
    };
  }
}
