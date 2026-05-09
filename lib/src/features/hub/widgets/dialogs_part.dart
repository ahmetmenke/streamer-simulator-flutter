part of '../hub_screen.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _AnaEkranDialogs on _AnaEkranState {
  void _ilkGirisKurulumunuGoster() {
    TextEditingController isimController = TextEditingController();
    String geciciAvatar = secilenAvatar;

    showDialog(
      context: context,
      barrierDismissible: false, // Kapatılamasın, zorunlu
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: Colors.black87,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                "Yayıncı Profilini Oluştur",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: isimController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Yayıncı Adın",
                        labelStyle: const TextStyle(color: Colors.white70),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.white30),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.orange),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        prefixIcon: const Icon(
                          Icons.person,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "Avatarını Seç",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 15,
                      runSpacing: 15,
                      alignment: WrapAlignment.center,
                      children: avatarListesi.map((avatar) {
                        bool secili = geciciAvatar == avatar;
                        return GestureDetector(
                          onTap: () =>
                              setStateDialog(() => geciciAvatar = avatar),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: secili
                                  ? Colors.orange.withValues(alpha: 0.4)
                                  : Colors.white10,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: secili
                                    ? Colors.orange
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              avatar,
                              style: const TextStyle(fontSize: 35),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () async {
                      if (isimController.text.trim().isNotEmpty) {
                        setState(() {
                          yayinciAdi = isimController.text.trim();
                          secilenAvatar = geciciAvatar;
                          profilOlusturuldu = true;
                        });
                        await _saveGameData(); // Verileri kalıcı olarak kaydet
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        _mesajGoster(
                          "Selam $yayinciAdi, yayın dünyasına hoş geldin!",
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Lütfen yayıncı adını gir!"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text(
                      "Kariyerime Başla 🚀",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _mesajGoster(String mesaj) {
    setState(() {
      karakterMesaji = mesaj;
      mesajGosteriliyor = true;
    });
    idleTimer?.cancel();
    _hideMessageAfterDelay();
    _startIdleTimer();
  }

  /// 🤝 SPONSOR DETAYLARINI GÖSTEREN MODAL
  void _sponsorDetayiGoster(Map<String, dynamic> sponsor) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.black.withValues(alpha: 0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
            side: BorderSide(
              color: (sponsor['color'] as Color).withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          title: Row(
            children: [
              Icon(
                sponsor['icon'] ?? Icons.business_center_rounded,
                color: sponsor['color'] ?? Colors.blueAccent,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                sponsor['brand'],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 450,
            child: Scrollbar(
              thumbVisibility: true,
              thickness: 5,
              radius: const Radius.circular(10),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(right: 15),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow(
                      "Ödeme (Yayın Başı):",
                      sponsor['payment'] ?? "0₺",
                      Colors.greenAccent,
                    ),
                    _detailRow(
                      "Ceza Şartı:",
                      sponsor['penalty'] ?? "Yok",
                      Colors.redAccent,
                    ),
                    _detailRow(
                      "Anlaşma Süresi:",
                      sponsor['duration'] ?? "Bilinmiyor",
                      Colors.blueAccent,
                    ),
                    const Divider(color: Colors.white24, height: 30),
                    const Text(
                      "Şartlar ve Detaylar:",
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...(sponsor['details'] is List
                            ? (sponsor['details'] as List)
                            : [sponsor['details'].toString()])
                        .map((point) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "• ",
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    point,
                                    style: const TextStyle(
                                      color: Colors.white60,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "ANLAŞILDI",
                style: TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
