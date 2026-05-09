part of '../hub_screen.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _AnaEkranDataPersistence on _AnaEkranState {
  /// 💾 VERİLERİ YÜKLE
  Future<void> _loadGameData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        final storedName = prefs.getString('yayinciAdi')?.trim() ?? "";
        profilOlusturuldu =
            prefs.getBool('profilOlusturuldu') ?? storedName.isNotEmpty;
        yayinciAdi = storedName;
        if (profilOlusturuldu && yayinciAdi.isEmpty) {
          yayinciAdi = "Yayıncı";
        }
        secilenAvatar = prefs.getString('secilenAvatar') ?? "🧑";
        takipci = prefs.getInt('takipci') ?? 0;
        para = prefs.getInt('para') ?? 0;
        gorunurPara = para;
        seviye = prefs.getInt('seviye') ?? 1;
        hardwareLevels = _decodeHardware(prefs.getString('hardwareLevels'));
        _loadTaskState(prefs.getString('dailyTasks'));
        sponsorGorevleri
          ..clear()
          ..addAll(_decodeSponsorTasks(prefs.getString('sponsorTasks')));
        aktifSponsorlar
          ..clear()
          ..addAll(_decodeSponsors(prefs.getString('activeSponsors')));
        dismissedSponsorOfferIds
          ..clear()
          ..addAll(prefs.getStringList('dismissedSponsorOfferIds') ?? const []);
        sponsorOfferReceivedAt
          ..clear()
          ..addAll(_decodeIntMap(prefs.getString('sponsorOfferReceivedAt')));
        sponsorOfferHiddenUntil
          ..clear()
          ..addAll(_decodeIntMap(prefs.getString('sponsorOfferHiddenUntil')));
        _removeCompletedSponsorsForRenewal();
        _syncSponsorOfferLifecycle();
        _siralamayiGuncelle();
      });

      // Rakipleri simüle etmeye başla
      _startRankingSimulation();

      // Profil daha once olusturulmadiysa ilk giriş ekranını göster.
      if (!profilOlusturuldu) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _ilkGirisKurulumunuGoster();
        });
      }
    }
  }

  /// 💾 VERİLERİ KAYDET
  Future<void> _saveGameData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('yayinciAdi', yayinciAdi);
    await prefs.setString('secilenAvatar', secilenAvatar);
    await prefs.setBool('profilOlusturuldu', profilOlusturuldu);
    await prefs.setInt('takipci', takipci);
    await prefs.setInt('para', para);
    await prefs.setInt('seviye', seviye);
    await prefs.setString('hardwareLevels', jsonEncode(hardwareLevels));
    await prefs.setString(
      'dailyTasks',
      jsonEncode(_serializableTasks(gunlukGorevler)),
    );
    await prefs.setString(
      'sponsorTasks',
      jsonEncode(_serializableTasks(sponsorGorevleri)),
    );
    await prefs.setString(
      'activeSponsors',
      jsonEncode(_serializableSponsors()),
    );
    await prefs.setStringList(
      'dismissedSponsorOfferIds',
      dismissedSponsorOfferIds.toList(),
    );
    await prefs.setString(
      'sponsorOfferReceivedAt',
      jsonEncode(sponsorOfferReceivedAt),
    );
    await prefs.setString(
      'sponsorOfferHiddenUntil',
      jsonEncode(sponsorOfferHiddenUntil),
    );
  }

  Map<String, int> _decodeHardware(String? raw) {
    if (raw == null || raw.isEmpty) return GameBalance.initialHardware();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        ...GameBalance.initialHardware(),
        ...decoded.map((key, value) => MapEntry(key, (value as num).toInt())),
      };
    } catch (_) {
      return GameBalance.initialHardware();
    }
  }

  Map<String, int> _decodeIntMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, (value as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  void _loadTaskState(String? raw) {
    if (raw == null || raw.isEmpty) return;
    try {
      final saved = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      for (final task in gunlukGorevler) {
        final match = saved.where((item) => item['id'] == task['id']);
        if (match.isNotEmpty) {
          task['done'] = match.first['done'] == true;
          task['collected'] = match.first['collected'] == true;
        }
      }
    } catch (_) {
      return;
    }
  }

  List<Map<String, dynamic>> _decodeSponsorTasks(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map(
            (task) => {
              'id': task['id'],
              'icon': Icons.star,
              'title': task['title'],
              'done': task['done'] == true,
              'isSponsor': true,
              'reward': (task['reward'] as num?)?.toInt() ?? 0,
              'collected': task['collected'] == true,
              'logoText': task['logoText'],
              'colorValue': task['colorValue'],
            },
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  List<Map<String, dynamic>> _serializableTasks(
    List<Map<String, dynamic>> tasks,
  ) {
    return tasks
        .map(
          (task) => {
            'id': task['id'],
            'title': task['title'],
            'done': task['done'] == true,
            'reward': (task['reward'] as num?)?.toInt() ?? 0,
            'collected': task['collected'] == true,
            'logoText': task['logoText'],
            'colorValue': task['colorValue'],
          },
        )
        .toList();
  }

  List<Map<String, dynamic>> _decodeSponsors(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map(_decorateSponsor)
          .toList();
    } catch (_) {
      return [];
    }
  }

  List<Map<String, dynamic>> _serializableSponsors() {
    return aktifSponsorlar
        .map(
          (sponsor) => {
            'id': sponsor['id'],
            'brand': sponsor['brand'],
            'paymentAmount': sponsor['paymentAmount'],
            'penaltyAmount': sponsor['penaltyAmount'],
            'requiredStreams': sponsor['requiredStreams'],
            'completedStreams': sponsor['completedStreams'],
            'taskTitle': sponsor['taskTitle'],
            'note': sponsor['note'],
            'logoText': sponsor['logoText'],
            'colorValue': sponsor['colorValue'],
            'active': sponsor['active'] == true,
          },
        )
        .toList();
  }

  Map<String, dynamic> _decorateSponsor(Map<String, dynamic> sponsor) {
    final completed = (sponsor['completedStreams'] as num?)?.toInt() ?? 0;
    final required = max(1, (sponsor['requiredStreams'] as num?)?.toInt() ?? 1);
    final colorValue = (sponsor['colorValue'] as num?)?.toInt() ?? 0xFF22C55E;
    return {
      ...sponsor,
      'icon': Icons.business_center_rounded,
      'logoText': sponsor['logoText'] ?? _logoTextFromBrand(sponsor['brand']),
      'colorValue': colorValue,
      'color': Color(colorValue),
      'payment': '${sponsor['paymentAmount'] ?? 0}₺',
      'penalty': '${sponsor['penaltyAmount'] ?? 0}₺',
      'duration': '$required yayın',
      'condition': '$completed / $required yayın',
      'progress': (completed / required).clamp(0.0, 1.0),
      'details': [
        sponsor['taskTitle'] ?? 'Yayın sırasında sponsor görevini tamamla.',
        sponsor['note'] ?? 'Takipçi seviyene uygun offline senaryo teklifi.',
        'Eksik kalırsa ${sponsor['penaltyAmount'] ?? 0}₺ ceza kesilir.',
      ],
    };
  }

  String _logoTextFromBrand(Object? brand) {
    final words = brand
        .toString()
        .replaceAll(RegExp(r'[^A-Za-z0-9 ]'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'SP';
    if (words.length == 1) {
      return words.first.substring(0, min(2, words.first.length)).toUpperCase();
    }
    return '${words.first[0]}${words[1][0]}'.toUpperCase();
  }

  void _refreshSponsorTasksAfterStream() {
    for (final sponsor in aktifSponsorlar) {
      final completed = (sponsor['completedStreams'] as num?)?.toInt() ?? 0;
      final required = max(
        1,
        (sponsor['requiredStreams'] as num?)?.toInt() ?? 1,
      );
      final taskId = "s_${sponsor['id']}";
      final index = sponsorGorevleri.indexWhere((task) => task['id'] == taskId);
      if (index == -1) continue;

      if (completed >= required) {
        sponsorGorevleri[index]['done'] = true;
        sponsorGorevleri[index]['collected'] = true;
        sponsorGorevleri[index]['title'] =
            "${sponsor['brand']} anlaşması tamamlandı";
      } else {
        sponsorGorevleri[index]['done'] = false;
        sponsorGorevleri[index]['collected'] = false;
        sponsorGorevleri[index]['title'] = sponsor['taskTitle'];
      }
    }
    _removeCompletedSponsorsForRenewal();
  }

  void _removeCompletedSponsorsForRenewal() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final completedIds = <String>{};

    aktifSponsorlar.removeWhere((sponsor) {
      final completed = (sponsor['completedStreams'] as num?)?.toInt() ?? 0;
      final required = max(
        1,
        (sponsor['requiredStreams'] as num?)?.toInt() ?? 1,
      );
      final isCompleted = completed >= required;
      if (isCompleted) {
        final sponsorId = sponsor['id'].toString();
        completedIds.add(sponsorId);
        sponsorOfferReceivedAt.remove(sponsorId);
        sponsorOfferHiddenUntil[sponsorId] =
            now + _AnaEkranState._sponsorRenewalCooldownMs;
        dismissedSponsorOfferIds.remove(sponsorId);
      }
      return isCompleted;
    });

    if (completedIds.isEmpty) return;
    sponsorGorevleri.removeWhere((task) {
      final taskId = task['id']?.toString();
      return completedIds.any((sponsorId) => taskId == 's_$sponsorId');
    });
  }

  void _syncSponsorOfferLifecycle() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final activeIds = aktifSponsorlar
        .map((sponsor) => sponsor['id'].toString())
        .toSet();
    final eligibleOffers = GameBalance.sponsorOffersForFollowers(takipci);
    final eligibleIds = eligibleOffers
        .map((offer) => offer['id'].toString())
        .toSet();

    sponsorOfferHiddenUntil.removeWhere((_, hiddenUntil) => hiddenUntil <= now);

    sponsorOfferReceivedAt.removeWhere((offerId, receivedAt) {
      if (!eligibleIds.contains(offerId) || activeIds.contains(offerId)) {
        return true;
      }
      if (sponsorOfferHiddenUntil.containsKey(offerId)) return true;
      if (now - receivedAt >= _AnaEkranState._sponsorOfferTtlMs) {
        final renewalAt =
            receivedAt +
            _AnaEkranState._sponsorOfferTtlMs +
            _AnaEkranState._sponsorRenewalCooldownMs;
        if (renewalAt > now) {
          sponsorOfferHiddenUntil[offerId] = renewalAt;
        }
        dismissedSponsorOfferIds.remove(offerId);
        return true;
      }
      return false;
    });

    for (final offer in eligibleOffers) {
      final offerId = offer['id'].toString();
      if (activeIds.contains(offerId)) continue;
      if (sponsorOfferHiddenUntil.containsKey(offerId)) continue;

      if (!sponsorOfferReceivedAt.containsKey(offerId)) {
        sponsorOfferReceivedAt[offerId] = now;
        dismissedSponsorOfferIds.remove(offerId);
      }
    }
  }
}
