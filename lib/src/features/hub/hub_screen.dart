import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simulator_yayin/src/features/profile/profile_screen.dart';
import 'package:simulator_yayin/src/features/broadcast/broadcast_screen.dart';
import 'package:simulator_yayin/src/features/mail/mail_screen.dart';
import 'package:simulator_yayin/src/features/ranking/ranking_screen.dart';
import 'package:simulator_yayin/src/features/hub/widgets/animated_character.dart';
import 'package:simulator_yayin/src/features/hub/widgets/hardware_shop_dialog.dart';
import 'package:simulator_yayin/src/features/hub/widgets/tasks_panel.dart';
import 'dart:math';

import '../../core/services/game_balance.dart';
import '../../shared_widgets/animated_button.dart';
import '../../shared_widgets/glowing_atmosphere.dart';

part 'widgets/home_widgets_part.dart';
part 'widgets/data_persistence_part.dart';
part 'widgets/dialogs_part.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  int takipci = 0;
  int para = 0;
  int gorunurPara = 0; // Animasyonlu sayaç için
  int seviye = 1;
  int dunyaSiralamasi = 5500; // Başlangıç sıralaması (Dünya)

  final GlobalKey _paraAnahtari = GlobalKey(); // Para göstergesinin konumu için

  // 🏆 Rakip Yayıncılar Listesi (Sıralama için)
  final List<Map<String, dynamic>> rakipler = [
    {"name": "Elraenn", "takipci": 5500000},
    {"name": "Jahrein", "takipci": 3200000},
    {"name": "Wtcn", "takipci": 2800000},
    {"name": "Pqueen", "takipci": 2100000},
    {"name": "Kendine Müzisyen", "takipci": 2400000},
    {"name": "ProStreamer_99", "takipci": 150},
    {"name": "NoobMaster69", "takipci": 45},
    {"name": "Gamer_Ayse", "takipci": 12},
    {"name": "Yayin_Canavari", "takipci": 5},
  ];

  Timer? _rankingTimer;

  int seciliMenu = -1;

  // 📝 Görevler Listesi (Genel ve Sponsor görevleri ayrıldı)
  final List<Map<String, dynamic>> gunlukGorevler = [
    {
      "id": "g1",
      "icon": Icons.videocam,
      "title": "İlk Yayınını Aç",
      "done": false,
      "reward": 50,
      "collected": false,
    },
    {
      "id": "g2",
      "icon": Icons.group_add,
      "title": "10 Takipçi Kazan",
      "done": false,
      "reward": 100,
      "collected": false,
    },
    {
      "id": "g3",
      "icon": Icons.monetization_on,
      "title": "100₺ Biriktir",
      "done": false,
      "reward": 150,
      "collected": false,
    },
  ];

  final List<Map<String, dynamic>> sponsorGorevleri = [];

  // 🤝 Sponsorlar Listesi (Başlangıçta boş)
  final List<Map<String, dynamic>> aktifSponsorlar = [];
  Map<String, int> hardwareLevels = GameBalance.initialHardware();
  final Set<String> dismissedSponsorOfferIds = {};
  final Map<String, int> sponsorOfferReceivedAt = {};
  final Map<String, int> sponsorOfferHiddenUntil = {};

  static const int _sponsorOfferTtlMs = 3 * 24 * 60 * 60 * 1000;
  static const int _sponsorRenewalCooldownMs = 3 * 24 * 60 * 60 * 1000;

  // Yeni Değişkenler: Yayıncı Adı ve Avatar
  String yayinciAdi = "";
  String secilenAvatar = "🧑";
  bool profilOlusturuldu = false;

  final List<String> avatarListesi = [
    "🧑",
    "👩",
    "👨‍🦱",
    "👩‍🦰",
    "😎",
    "👾",
    "🦊",
    "🐯",
  ];

  String karakterMesaji = "Yayıncılık kariyerine hoş geldin!";
  bool mesajGosteriliyor = true;
  Timer? idleTimer;
  int? sonYayinSicaklik;
  int? sonYayinPcYuku;
  String? sonMiniOyunAdi;
  int? sonMiniOyunSkoru;
  final List<String> idleMesajlar = [
    "Takipçiler yeni bir yayın bekliyor!",
    "Sponsor maillerini kontrol etmeyi unutma.",
    "Bilgisayar biraz ısınıyor sanki...",
    "Bugün saçım çok iyi duruyor.",
    "Yeni bir oyun mu denesek?",
  ];

  void _startRankingSimulation() {
    _rankingTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        setState(() {
          for (var rakip in rakipler) {
            // Rakipler de yavaş yavaş takipçi kazansın
            rakip['takipci'] += Random().nextInt(5);
          }
          _siralamayiGuncelle();
        });
      }
    });
  }

  void _siralamayiGuncelle() {
    setState(() {
      dunyaSiralamasi = GameBalance.worldRank(takipci);
      seviye = GameBalance.levelFromFollowers(takipci);
    });
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _loadGameData(); // Verileri yükle ve gerekirse kurulumu aç
    _hideMessageAfterDelay();
    _startIdleTimer();
  }

  @override
  void dispose() {
    _rankingTimer?.cancel();
    idleTimer?.cancel();
    super.dispose();
  }

  void _startIdleTimer() {
    idleTimer?.cancel();
    idleTimer = Timer.periodic(const Duration(seconds: 12), (timer) {
      if (mounted) {
        setState(() {
          mesajGosteriliyor = true;
          karakterMesaji = _akilliKarakterMesaji();
        });
        _hideMessageAfterDelay();
      }
    });
  }

  void _hideMessageAfterDelay() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => mesajGosteriliyor = false);
    });
  }

  String _akilliKarakterMesaji() {
    if (_unreadSponsorOfferCount() > 0) {
      return "Yeni sponsor teklifi posta kutuna düştü. Maili kontrol edelim.";
    }
    if ((sonYayinSicaklik ?? 0) >= GameBalance.warningTemperature) {
      return "Son yayında bilgisayar $sonYayinSicaklik°C gördü. Soğutucu yükseltmesi iyi fikir.";
    }
    if ((sonYayinPcYuku ?? 0) >= GameBalance.warningPcLoad) {
      return "Son yayında PC yükü %$sonYayinPcYuku seviyesine çıktı. CPU, GPU veya RAM tarafını güçlendirelim.";
    }
    if (sonMiniOyunAdi != null && sonMiniOyunSkoru != null) {
      return "$sonMiniOyunAdi skorun $sonMiniOyunSkoru. Mini oyunlar yayına gerçek bonus kazandırıyor.";
    }
    final cpu = hardwareLevels['cpu'] ?? 1;
    final gpu = hardwareLevels['gpu'] ?? 1;
    final ram = hardwareLevels['ram'] ?? 1;
    final cooler = hardwareLevels['cooler'] ?? 1;
    if (max(cpu, gpu) - cooler >= 4) {
      return "Donanım dengesiz: güç arttı ama soğutucu geride. Yayında sıcaklık hızlı artabilir.";
    }
    if (cpu - ram >= 5 || gpu - ram >= 5) {
      return "RAM geride kalmış. Uzun yayınlarda PC yükünü artırabilir.";
    }
    return idleMesajlar[Random().nextInt(idleMesajlar.length)];
  }

  /// 🎮 İLK GİRİŞ: YAYINCI ADI VE AVATAR SEÇİM EKRANI

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Stack(
        children: [
          /// 🖼️ ARKA PLAN
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/oda.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.indigo.shade900.withValues(alpha: 0.35),
                  Colors.black.withValues(alpha: 0.25),
                  Colors.black.withValues(alpha: 0.55),
                ],
              ),
            ),
          ),
          const GlowingAtmosphere(),
          Positioned(
            top: -70,
            left: size.width * 0.16,
            child: Transform.rotate(
              angle: -0.18,
              child: Container(
                width: size.width * 0.34,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0x00FF7CE5),
                      Color(0xFFFF5AD9),
                      Color(0x00FF7CE5),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF5AD9).withValues(alpha: 0.55),
                      blurRadius: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -40,
            right: size.width * 0.08,
            child: Transform.rotate(
              angle: 0.10,
              child: Container(
                width: size.width * 0.28,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0x0000E5FF),
                      Color(0xFF33D6FF),
                      Color(0x0000E5FF),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF33D6FF).withValues(alpha: 0.5),
                      blurRadius: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// 🕹️ ARKAPLAN ETKİLEŞİM ALANLARI
          Positioned(
            left: 0,
            top: 0,
            width: size.width * 0.4,
            height: size.height * 0.8,
            child: GestureDetector(
              onTap: () => _mesajGoster("Biraz uzanıp dinlensem fena olmaz."),
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            width: size.width * 0.5,
            height: size.height * 0.8,
            child: GestureDetector(
              onTap: () => _mesajGoster("Sistem şu an tıkır tıkır çalışıyor."),
              child: Container(color: Colors.transparent),
            ),
          ),
          Align(
            alignment: const Alignment(-0.05, 1.0),
            child: IgnorePointer(
              child: Container(
                width: size.width * 0.62,
                height: size.height * 0.44,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF8B5CF6).withValues(alpha: 0.26),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment(size.width < 900 ? -0.52 : -0.58, 1.0),
            child: AnimatedCharacter(
              heightFactor: size.width < 900 || size.height < 620 ? 0.66 : 0.82,
            ),
          ),
          if (mesajGosteriliyor && size.width >= 780)
            Positioned(
              left: size.width * (size.width < 900 ? 0.35 : 0.33),
              bottom: size.height * (size.height < 620 ? 0.34 : 0.43),
              child: _characterSpeechBubble(
                compact: size.width < 900 || size.height < 620,
              ),
            ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact =
                    constraints.maxWidth < 1150 || constraints.maxHeight < 680;
                final isPhoneTight =
                    constraints.maxWidth < 860 || constraints.maxHeight < 560;
                final h = constraints.maxHeight;
                final w = constraints.maxWidth;

                // Dinamik ölçeklendirme için referans değerler
                final profileWidth = isPhoneTight
                    ? (w * 0.15).clamp(86.0, 118.0)
                    : (w * 0.19).clamp(132.0, 230.0);
                final statWidth = (w * 0.12).clamp(
                  isPhoneTight
                      ? 70.0
                      : isCompact
                      ? 78.0
                      : 96.0,
                  isPhoneTight ? 92.0 : 140.0,
                );
                final utilityWidth = (w * 0.08).clamp(
                  isPhoneTight
                      ? 40.0
                      : isCompact
                      ? 48.0
                      : 60.0,
                  isPhoneTight ? 48.0 : 88.0,
                );
                final topBarHeight = (h * 0.15).clamp(
                  isPhoneTight
                      ? 56.0
                      : isCompact
                      ? 62.0
                      : 72.0,
                  isPhoneTight
                      ? 64.0
                      : isCompact
                      ? 72.0
                      : 90.0,
                );
                final horizontalPadding = isPhoneTight
                    ? 8.0
                    : isCompact
                    ? 14.0
                    : 22.0;
                final verticalPadding = isPhoneTight
                    ? 6.0
                    : isCompact
                    ? 10.0
                    : 14.0;
                final centerReservedWidth =
                    w -
                    (horizontalPadding * 2) -
                    profileWidth -
                    (utilityWidth * 2) -
                    (isPhoneTight ? 34 : 48);
                final statsScale = centerReservedWidth > 0
                    ? (centerReservedWidth /
                              ((statWidth * 3) + (isCompact ? 8 : 16)))
                          .clamp(0.78, 1.0)
                    : 0.78;
                final effectiveStatWidth = statWidth * statsScale;
                final effectiveTopBarHeight = topBarHeight;

                final actionGap = (h * 0.024).clamp(7.0, 14.0);
                final menuTop = max(effectiveTopBarHeight + 14, h * 0.23);
                final menuBottomPadding = 12.0;
                final menuAvailableHeight =
                    h - menuTop - menuBottomPadding - actionGap * 2;
                final actionHeight = min(
                  (h * 0.17).clamp(62.0, 96.0),
                  menuAvailableHeight / 3,
                ).clamp(54.0, 96.0);
                final actionWidth = min(
                  (w * 0.095).clamp(76.0, 116.0),
                  actionHeight * 1.18,
                ).clamp(68.0, 116.0);
                final homeSponsorWidth = (w * 0.25).clamp(225.0, 340.0);
                final startWidth = homeSponsorWidth;
                final startHeight = (h * 0.145).clamp(64.0, 98.0);
                final startBottom = (h * 0.015).clamp(6.0, 14.0);
                final sponsorMinTop = effectiveTopBarHeight + 12;
                final sponsorMaxTop = max(sponsorMinTop, h * 0.21);
                final sponsorTop = (h * 0.15).clamp(
                  sponsorMinTop,
                  sponsorMaxTop,
                );
                final sponsorBottomGap = startHeight + startBottom + 18;
                final homeSponsorHeight = (h - sponsorTop - sponsorBottomGap)
                    .clamp(118.0, 260.0);
                final statGap = isPhoneTight ? 8.0 : 14.0;
                final unreadMailCount = _unreadSponsorOfferCount();

                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding + 10,
                    vertical: verticalPadding + 8,
                  ),
                  child: SizedBox.expand(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 0,
                          top: 0,
                          child: GestureDetector(
                            onTap: _openProfil,
                            child: _profileCard(
                              (w * 0.18).clamp(150.0, 220.0),
                              height: effectiveTopBarHeight,
                              compact: isCompact,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left:
                              (w - ((effectiveStatWidth * 3) + statGap * 2)) /
                                  2 -
                              horizontalPadding,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _hudStatCard(
                                Icons.groups_rounded,
                                _formatNumber(takipci),
                                "TAKIPCI",
                                const Color(0xFFD946EF),
                                width: effectiveStatWidth,
                                compact: isCompact,
                              ),
                              SizedBox(width: statGap),
                              _hudStatCard(
                                Icons.monetization_on_rounded,
                                _formatNumber(gorunurPara),
                                "JETON",
                                const Color(0xFFF59E0B),
                                key: _paraAnahtari,
                                width: effectiveStatWidth,
                                compact: isCompact,
                              ),
                              SizedBox(width: statGap),
                              _hudStatCard(
                                Icons.leaderboard_rounded,
                                "${_formatNumber(dunyaSiralamasi)}.",
                                "SIRALAMA",
                                const Color(0xFF38BDF8),
                                onTap: _dunyaSiralamasiniGoster,
                                width: effectiveStatWidth,
                                compact: isCompact,
                                leading: _rankingMark(compact: isCompact),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _roundTopIcon(
                                Icons.settings_rounded,
                                () => _mesajGoster(
                                  "Ayarlar menüsü çok yakında eklenecek!",
                                ),
                                compact: isCompact,
                              ),
                              SizedBox(width: isCompact ? 10 : 14),
                              _roundTopIcon(
                                Icons.volume_up_rounded,
                                () => _mesajGoster(
                                  "Ses seçenekleri için ayrı panel ekleyeceğim.",
                                ),
                                compact: isCompact,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 0,
                          top: menuTop,
                          child: Column(
                            children: [
                              _homeMenuButton(
                                icon: Icons.assignment_turned_in_rounded,
                                label: "GOREV",
                                accent: const Color(0xFFA855F7),
                                width: actionWidth,
                                height: actionHeight,
                                onTap: _openGorevler,
                                compact: isCompact,
                              ),
                              SizedBox(height: actionGap),
                              _homeMenuButton(
                                icon: Icons.shopping_cart_rounded,
                                label: "MAGAZA",
                                accent: const Color(0xFF22C55E),
                                width: actionWidth,
                                height: actionHeight,
                                onTap: _openMagaza,
                                compact: isCompact,
                              ),
                              SizedBox(height: actionGap),
                              _homeMenuButton(
                                icon: Icons.mail_rounded,
                                label: "POSTA",
                                accent: const Color(0xFF38BDF8),
                                width: actionWidth,
                                height: actionHeight,
                                onTap: _openMail,
                                compact: isCompact,
                                badge: unreadMailCount > 0,
                                badgeCount: unreadMailCount,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: sponsorTop,
                          child: _homeSponsorPanel(
                            width: homeSponsorWidth,
                            height: homeSponsorHeight,
                            compact: isCompact,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: startBottom,
                          child: SizedBox(
                            width: startWidth,
                            height: startHeight,
                            child: _startBroadcastButton(compact: isCompact),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openGorevler() {
    _mesajGoster("Gorevleri takip etmek buyume hizini dogrudan etkiler.");
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Gorevler",
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: SizedBox(
            width: 360,
            height: 420,
            child: Material(
              color: Colors.transparent,
              child: TasksPanel(
                dailyTasks: gunlukGorevler,
                sponsorTasks: sponsorGorevleri,
                targetKey: _paraAnahtari,
                onCollect: (reward, taskId) => _goreviTopla(reward, taskId),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(anim1),
            child: child,
          ),
        );
      },
    );
  }

  void _openMagaza() {
    _mesajGoster("Parcalari yukseltmek daha uzun yayin yapmani saglar.");
    _openHardwareShop("Magaza");
  }

  void _startBroadcast() {
    _mesajGoster("Kamera hazir, mikrofona ses deneme 1-2-3! Basliyoruz!");
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => YayinEkrani(
          playerName: yayinciAdi.isEmpty ? "Yayıncı" : yayinciAdi,
          dunyaSiralamasi: dunyaSiralamasi,
          activeSponsors: aktifSponsorlar,
          totalFollowers: takipci,
          sponsorTasks: sponsorGorevleri,
          hardwareLevels: hardwareLevels,
        ),
      ),
    ).then((result) {
      if (result != null && result is Map<String, dynamic>) {
        setState(() {
          takipci = max(0, takipci + (result['kazanilanTakipci'] as int));
          para = max(0, para + (result['kazanilanPara'] as int));
          gorunurPara = para;
          sonYayinSicaklik = (result['finalTemp'] as num?)?.toInt();
          sonYayinPcYuku = (result['finalPcLoad'] as num?)?.toInt();
          sonMiniOyunAdi = result['miniGameTitle']?.toString();
          sonMiniOyunSkoru = (result['miniGameScore'] as num?)?.toInt();

          if (result.containsKey('updatedSponsorTasks')) {
            final updated = List<Map<String, dynamic>>.from(
              result['updatedSponsorTasks'],
            );
            for (int i = 0; i < sponsorGorevleri.length; i++) {
              for (final upTask in updated) {
                if (sponsorGorevleri[i]['id'] == upTask['id']) {
                  sponsorGorevleri[i]['done'] = upTask['done'];
                  if (upTask['done'] == true) {
                    sponsorGorevleri[i]['collected'] = true;
                  }
                }
              }
            }
          }

          if (result.containsKey('updatedSponsors')) {
            aktifSponsorlar
              ..clear()
              ..addAll(
                List<Map<String, dynamic>>.from(
                  result['updatedSponsors'],
                ).map(_decorateSponsor),
              );
            _refreshSponsorTasksAfterStream();
          }

          if (gunlukGorevler[0]['done'] == false) {
            gunlukGorevler[0]['done'] = true;
          }
          if (takipci >= 10) {
            gunlukGorevler[1]['done'] = true;
          }
          if (para >= 100) {
            gunlukGorevler[2]['done'] = true;
          }
        });
        _saveGameData();
        _siralamayiGuncelle();
        final sponsorMailAvailable = _availableSponsorOffers().isNotEmpty;
        final sponsorPenalty = (result['sponsorPenalty'] as num?)?.toInt() ?? 0;
        _mesajGoster(
          _postStreamCharacterMessage(
            result: result,
            sponsorPenalty: sponsorPenalty,
            sponsorMailAvailable: sponsorMailAvailable,
          ),
        );
      }
    });
  }

  String _postStreamCharacterMessage({
    required Map<String, dynamic> result,
    required int sponsorPenalty,
    required bool sponsorMailAvailable,
  }) {
    if (result['endReason'] != null) {
      final reason = result['endReason'].toString();
      if (reason.contains("ısındı")) {
        return "$reason. Sıcaklık $sonYayinSicaklik°C olmuş; soğutucu yükseltmeden uzun yayın riskli.";
      }
      if (reason.contains("yükten")) {
        return "$reason. PC yükü %$sonYayinPcYuku olmuş; CPU/RAM/GPU yükseltmesi gerekli.";
      }
      return "$reason. Donanımı kontrol edip tekrar deneyelim.";
    }
    if (sponsorPenalty > 0) {
      return "Sponsor görevi eksik kaldı, $sponsorPenalty₺ ceza kesildi.";
    }
    if (sponsorMailAvailable) {
      return "Yayın sonrası yeni sponsor teklifi geldi. Maili kontrol edelim.";
    }
    if ((sonYayinSicaklik ?? 0) >= GameBalance.warningTemperature) {
      return "Yayın bitti ama sıcaklık $sonYayinSicaklik°C olmuş. Soğutucu yükseltmesi şart gibi.";
    }
    if ((sonYayinPcYuku ?? 0) >= GameBalance.warningPcLoad) {
      return "PC yükü %$sonYayinPcYuku seviyesine çıkmış. CPU, GPU veya RAM yükseltelim.";
    }
    if (sonMiniOyunAdi != null && sonMiniOyunSkoru != null) {
      return "$sonMiniOyunAdi iyi gitti: $sonMiniOyunSkoru puan. +${result['kazanilanTakipci']} takipçi kazandık.";
    }
    return result['endReason'] == null
        ? "Harika yayındı! +${result['kazanilanTakipci']} takipçi kazandık."
        : "${result['endReason']} Yine de +${result['kazanilanTakipci']} takipçi geldi.";
  }

  void _openMail() {
    _mesajGoster("Umarım bol paralı bir sponsor teklifi gelmiştir!");
    _syncSponsorOfferLifecycle();
    final availableOffers = _availableSponsorOffers();
    if (availableOffers.isNotEmpty) {
      setState(() {
        dismissedSponsorOfferIds.addAll(
          availableOffers.map((offer) => offer['id'].toString()),
        );
      });
    }
    _saveGameData();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MailSayfasiWidget(
          followers: takipci,
          sponsorOffers: availableOffers,
          onSponsorAccepted: (sponsor) {
            setState(() {
              final normalizedSponsor = _decorateSponsor({
                'id': sponsor['id'],
                'brand': sponsor['brand'],
                'paymentAmount':
                    (sponsor['paymentAmount'] as num?)?.toInt() ??
                    _moneyFromText(sponsor['payment']?.toString() ?? '0'),
                'penaltyAmount':
                    (sponsor['penaltyAmount'] as num?)?.toInt() ??
                    _moneyFromText(sponsor['penalty']?.toString() ?? '0'),
                'requiredStreams':
                    (sponsor['requiredStreams'] as num?)?.toInt() ?? 4,
                'completedStreams': 0,
                'taskTitle':
                    sponsor['taskTitle'] ??
                    '${sponsor['brand']} sponsor gorevini tamamla',
                'note': sponsor['note'],
                'logoText': sponsor['logoText'],
                'colorValue': sponsor['colorValue'],
                'active': true,
              });
              aktifSponsorlar.add(normalizedSponsor);
              final sponsorId = normalizedSponsor['id'].toString();
              sponsorOfferReceivedAt.remove(sponsorId);
              sponsorOfferHiddenUntil.remove(sponsorId);
              dismissedSponsorOfferIds.remove(sponsorId);
              // Sponsor görevini ekle
              sponsorGorevleri.add({
                "id": "s_${normalizedSponsor['id']}",
                "icon": Icons.star,
                "title": normalizedSponsor['taskTitle'],
                "done": false,
                "isSponsor": true,
                "reward": normalizedSponsor['paymentAmount'],
                "collected": false,
                "logoText": normalizedSponsor['logoText'],
                "colorValue": normalizedSponsor['colorValue'],
              });
              _mesajGoster(
                "${sponsor['brand']} ile çalışmaya başladık! Harika!",
              );
            });
            _saveGameData();
          },
          onSponsorRejected: (offerId) {
            setState(() {
              sponsorOfferReceivedAt.remove(offerId);
              sponsorOfferHiddenUntil[offerId] =
                  DateTime.now().millisecondsSinceEpoch +
                  _sponsorRenewalCooldownMs;
              dismissedSponsorOfferIds.remove(offerId);
            });
            _saveGameData();
          },
        ),
      ),
    );
  }

  int _moneyFromText(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  List<Map<String, dynamic>> _availableSponsorOffers() {
    _syncSponsorOfferLifecycle();
    _saveGameData();
    final now = DateTime.now().millisecondsSinceEpoch;
    final activeIds = aktifSponsorlar
        .map((sponsor) => sponsor['id'].toString())
        .toSet();
    return GameBalance.sponsorOffersForFollowers(takipci).where((offer) {
      final offerId = offer['id'].toString();
      final receivedAt = sponsorOfferReceivedAt[offerId];
      if (activeIds.contains(offerId)) return false;
      if (sponsorOfferHiddenUntil.containsKey(offerId)) return false;
      if (receivedAt == null) return false;
      return now - receivedAt < _sponsorOfferTtlMs;
    }).toList();
  }

  int _unreadSponsorOfferCount() {
    final offers = _availableSponsorOffers();
    return offers
        .where(
          (offer) => !dismissedSponsorOfferIds.contains(offer['id'].toString()),
        )
        .length;
  }

  void _openHardwareShop(String title) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: title,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) {
        return HardwareShopDialog(
          title: title,
          money: () => para,
          hardwareLevels: hardwareLevels,
          onUpgrade: _upgradeHardware,
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(anim1),
            child: child,
          ),
        );
      },
    );
  }

  void _upgradeHardware(String part) {
    final currentLevel = hardwareLevels[part] ?? 1;
    final cost = GameBalance.upgradeCost(part, currentLevel);
    if (cost <= 0 || para < cost) return;
    setState(() {
      para -= cost;
      gorunurPara = para;
      hardwareLevels[part] = currentLevel + 1;
    });
    _saveGameData();
  }

  void _openProfil() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Profil",
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return ProfilSayfasi(
          yayinciAdi: yayinciAdi,
          secilenAvatar: secilenAvatar,
          takipci: takipci,
          para: para,
          seviye: seviye,
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(anim1),
            child: child,
          ),
        );
      },
    );
  }

  void _dunyaSiralamasiniGoster() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Siralama",
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return SiralamaSayfasi(
          playerFollowers: takipci,
          playerName: yayinciAdi,
          currentRank: dunyaSiralamasi,
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(anim1),
            child: child,
          ),
        );
      },
    );
  }

  void _goreviTopla(int miktar, String taskId) {
    var rewardCanBeCollected = false;
    setState(() {
      for (var task in gunlukGorevler) {
        if (task['id'] == taskId &&
            task['done'] == true &&
            task['collected'] != true) {
          task['collected'] = true;
          rewardCanBeCollected = true;
        }
      }
      for (var task in sponsorGorevleri) {
        if (task['id'] == taskId &&
            task['done'] == true &&
            task['collected'] != true) {
          task['collected'] = true;
          rewardCanBeCollected = true;
        }
      }
      if (rewardCanBeCollected) {
        para += miktar;
        _paraArtisAnimasyonu(miktar);
      }
    });
    if (rewardCanBeCollected) _saveGameData();
  }

  void _paraArtisAnimasyonu(int miktar) {
    int hedefPara = para;
    Timer.periodic(const Duration(milliseconds: 20), (timer) {
      if (gorunurPara < hedefPara) {
        setState(() {
          gorunurPara++;
        });
      } else {
        timer.cancel();
      }
    });
  }
}
