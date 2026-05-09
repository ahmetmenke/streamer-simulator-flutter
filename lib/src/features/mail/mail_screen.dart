import 'dart:ui';
import 'package:flutter/material.dart';

class MailItem {
  final String id;
  final String sender;
  final String subject;
  final String body;
  final String time;
  bool isUnread;
  final bool isOffer;
  final Map<String, dynamic>? offerData;

  MailItem({
    required this.id,
    required this.sender,
    required this.subject,
    required this.body,
    required this.time,
    this.isUnread = true,
    this.isOffer = false,
    this.offerData,
  });
}

class MailSayfasiWidget extends StatefulWidget {
  final int followers;
  final List<Map<String, dynamic>> sponsorOffers;
  final Function(Map<String, dynamic>) onSponsorAccepted;
  final Function(String) onSponsorRejected;

  const MailSayfasiWidget({
    super.key,
    required this.followers,
    required this.sponsorOffers,
    required this.onSponsorAccepted,
    required this.onSponsorRejected,
  });

  @override
  State<MailSayfasiWidget> createState() => _MailSayfasiWidgetState();
}

class _MailSayfasiWidgetState extends State<MailSayfasiWidget> {
  MailItem? selectedMail;
  late final List<MailItem> mails;

  @override
  void initState() {
    super.initState();
    mails = [
      ...widget.sponsorOffers.map(_mailFromSponsorOffer),
      MailItem(
        id: "system_progress",
        sender: "Platform Ekibi",
        subject: widget.followers < 120
            ? "Sponsorlar icin biraz daha buyumelisin"
            : "Kanal gelisimin takip ediliyor",
        body: widget.followers < 120
            ? "İlk sponsor teklifleri 120 takipçiden sonra düşmeye başlar. Yayın aç, günlük görevleri topla ve ilk ekipman yükseltmelerini yap."
            : "Takipçin arttıkça daha yüksek ödemeli ve daha riskli sponsorlar posta kutuna düşecek. Aynı anda çok fazla sponsor almak ceza riskini artırır.",
        time: "Bugün",
        isUnread: widget.sponsorOffers.isEmpty,
      ),
      MailItem(
        id: "fan_hint",
        sender: "Hayran Mesajı",
        subject: "Yeni yayin bekliyoruz",
        body:
            "Chat tarafı hareketlenmeye başladı. Düzenli yayın açarsan hem izleyici hem takipçi artışın daha stabil ilerler.",
        time: "Dün",
        isUnread: false,
      ),
    ];
    selectedMail = mails.first;
  }

  MailItem _mailFromSponsorOffer(Map<String, dynamic> offer) {
    final brand = offer['brand']?.toString() ?? 'Sponsor';
    final payment = offer['paymentAmount'] ?? 0;
    final penalty = offer['penaltyAmount'] ?? 0;
    final required = offer['requiredStreams'] ?? 1;
    final color = Color((offer['colorValue'] as num?)?.toInt() ?? 0xFF22C55E);
    return MailItem(
      id: offer['id'].toString(),
      sender: brand,
      subject: "Sponsorluk Teklifi: $brand",
      body:
          "Merhaba,\n\nKanalının mevcut büyümesini izliyoruz. $brand olarak seninle kısa bir yayın anlaşması yapmak istiyoruz. Anlaşmayı kabul edersen görev yayın ekranındaki yapılacaklar bölümünde görünecek.",
      time: "Bugün",
      isUnread: true,
      isOffer: true,
      offerData: {
        ...offer,
        "payment": "$payment₺",
        "penalty": "$penalty₺",
        "duration": "$required yayın",
        "condition": "Yayında sponsor görevini tamamla",
        "progress": 0.0,
        "icon": Icons.handshake_rounded,
        "details": [
          offer['taskTitle'] ?? "Yayında sponsor görevini tamamla.",
          offer['note'] ?? "Bu teklif kanal seviyene göre oluşturuldu.",
          "Görev yapılmazsa $penalty₺ ceza kesilir.",
        ],
        "color": color,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final screen = MediaQuery.of(context).size;
    final compact = screen.width < 900 || screen.height < 520;
    final width = screen.width * (isLandscape ? 0.94 : 0.96);
    final height = screen.height * (isLandscape ? 0.92 : 0.88);
    final radius = compact ? 18.0 : 28.0;
    final unreadCount = mails.where((mail) => mail.isUnread).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Arka Plan Karartma ve Blur
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(color: Colors.black.withValues(alpha: 0.6)),
            ),
          ),

          Center(
            child: SafeArea(
              child: Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.2),
                      blurRadius: 40,
                      spreadRadius: -5,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: Padding(
                    padding: EdgeInsets.all(compact ? 10 : 16),
                    child: Column(
                      children: [
                        _buildInboxTopBar(unreadCount, compact: compact),
                        SizedBox(height: compact ? 8 : 14),
                        Expanded(
                          child: Row(
                            children: [
                              SizedBox(
                                width: compact ? width * 0.38 : width * 0.34,
                                child: _buildInboxColumn(compact: compact),
                              ),
                              SizedBox(width: compact ? 10 : 16),
                              Expanded(
                                child: _buildDetailPanel(compact: compact),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInboxTopBar(int unreadCount, {required bool compact}) {
    return Row(
      children: [
        Container(
          width: compact ? 34 : 44,
          height: compact ? 34 : 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              colors: [Color(0xFF38BDF8), Color(0xFF22C55E)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.25),
                blurRadius: 18,
              ),
            ],
          ),
          child: Icon(
            Icons.mail_rounded,
            color: Colors.black.withValues(alpha: 0.72),
            size: compact ? 19 : 26,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            "E-POSTA",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 17 : 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
            ),
          ),
        ),
        _topBadge("$unreadCount yeni", const Color(0xFF38BDF8), compact),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildInboxColumn({required bool compact}) {
    return Container(
      padding: EdgeInsets.all(compact ? 8 : 12),
      decoration: _mailPanelDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.inbox_rounded, color: Colors.white54, size: 16),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  "GELEN KUTUSU",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: compact ? 10 : 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 12),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: mails.length,
              itemBuilder: (context, index) {
                return _mailItemTile(mails[index], compact: compact);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _mailItemTile(MailItem mail, {required bool compact}) {
    final selected = selectedMail?.id == mail.id;
    final accent =
        (mail.offerData?['color'] as Color?) ?? const Color(0xFF38BDF8);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        setState(() {
          mail.isUnread = false;
          selectedMail = mail;
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: compact ? 7 : 10),
        padding: EdgeInsets.all(compact ? 8 : 12),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.13)
              : Colors.white.withValues(alpha: mail.isUnread ? 0.055 : 0.028),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? accent.withValues(alpha: 0.55) : Colors.white10,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.14),
                    blurRadius: 16,
                  ),
                ]
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _mailLogo(mail, size: compact ? 34 : 42),
            SizedBox(width: compact ? 8 : 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          mail.sender,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: mail.isUnread
                                ? Colors.white
                                : Colors.white70,
                            fontWeight: mail.isUnread
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: compact ? 11 : 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        mail.time,
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 3 : 5),
                  Text(
                    mail.subject,
                    style: TextStyle(
                      color: mail.isUnread ? Colors.white : Colors.white54,
                      fontWeight: mail.isUnread
                          ? FontWeight.w600
                          : FontWeight.normal,
                      fontSize: compact ? 10 : 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (mail.isOffer && mail.offerData != null) ...[
                    SizedBox(height: compact ? 5 : 7),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        _miniChip(
                          mail.offerData!['payment'].toString(),
                          Colors.greenAccent,
                          compact,
                        ),
                        _miniChip(
                          mail.offerData!['penalty'].toString(),
                          Colors.redAccent,
                          compact,
                        ),
                      ],
                    ),
                  ] else if (!compact) ...[
                    const SizedBox(height: 4),
                    Text(
                      mail.body,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailPanel({required bool compact}) {
    final mail = selectedMail ?? mails.first;
    final offer = mail.offerData;
    return Container(
      decoration: _mailPanelDecoration(),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.all(compact ? 12 : 18),
              child: offer == null
                  ? _buildPlainMailDetail(mail, compact: compact)
                  : _buildSponsorDetail(mail, offer, compact: compact),
            ),
          ),
          if (mail.isOffer && offer != null) _detailActionBar(compact: compact),
        ],
      ),
    );
  }

  Widget _buildPlainMailDetail(MailItem mail, {required bool compact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _detailHeader(mail, compact: compact),
        SizedBox(height: compact ? 12 : 20),
        Text(
          mail.body,
          style: TextStyle(
            color: Colors.white70,
            fontSize: compact ? 12 : 15,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildSponsorDetail(
    MailItem mail,
    Map<String, dynamic> offer, {
    required bool compact,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _detailHeader(mail, compact: compact),
        SizedBox(height: compact ? 10 : 16),
        Text(
          mail.body,
          maxLines: compact ? 3 : 5,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white60,
            fontSize: compact ? 10 : 13,
            height: 1.45,
          ),
        ),
        SizedBox(height: compact ? 12 : 18),
        _contractStatsGrid(offer, compact: compact),
        SizedBox(height: compact ? 10 : 16),
        _penaltyNote(offer, compact: compact),
      ],
    );
  }

  Widget _detailHeader(MailItem mail, {required bool compact}) {
    final accent =
        (mail.offerData?['color'] as Color?) ?? const Color(0xFF38BDF8);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _mailLogo(mail, size: compact ? 44 : 58),
        SizedBox(width: compact ? 10 : 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mail.sender,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: accent,
                  fontSize: compact ? 17 : 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                mail.subject,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 12 : 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        _topBadge(mail.time, accent, compact),
      ],
    );
  }

  Widget _contractStatsGrid(
    Map<String, dynamic> offer, {
    required bool compact,
  }) {
    final items = [
      (
        Icons.payments_rounded,
        "Ödeme",
        offer['payment'].toString(),
        Colors.greenAccent,
      ),
      (
        Icons.gavel_rounded,
        "Ceza",
        offer['penalty'].toString(),
        Colors.redAccent,
      ),
      (
        Icons.calendar_month_rounded,
        "Süre",
        offer['duration'].toString(),
        Colors.blueAccent,
      ),
      (
        Icons.task_alt_rounded,
        "Görev",
        offer['condition'].toString(),
        Colors.orangeAccent,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 430 ? 2 : 4;
        final spacing = compact ? 8.0 : 10.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items.map((item) {
            return SizedBox(
              width: itemWidth,
              child: _contractStatCard(
                icon: item.$1,
                label: item.$2,
                value: item.$3,
                color: item.$4,
                compact: compact,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _contractStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool compact,
  }) {
    return Container(
      padding: EdgeInsets.all(compact ? 9 : 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: compact ? 14 : 17),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: compact ? 9 : 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: label == "Görev" ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 11 : 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _penaltyNote(Map<String, dynamic> offer, {required bool compact}) {
    return Container(
      padding: EdgeInsets.all(compact ? 10 : 12),
      decoration: BoxDecoration(
        color: Colors.orangeAccent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.orangeAccent,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "Görev tamamlanmazsa ${offer['penalty']} ceza kesilir.",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white70,
                fontSize: compact ? 10 : 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailActionBar({required bool compact}) {
    return Container(
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _actionButton(
              "REDDET",
              Colors.redAccent,
              () => _handleOfferResponse(false),
              compact: compact,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _actionButton(
              "KABUL ET",
              Colors.greenAccent,
              () => _handleOfferResponse(true),
              compact: compact,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
    String label,
    Color color,
    VoidCallback onTap, {
    bool compact = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            border: Border.all(color: color.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(15),
            color: color.withValues(alpha: 0.1),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: compact ? 11 : 13,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _mailLogo(MailItem mail, {required double size}) {
    final color =
        (mail.offerData?['color'] as Color?) ?? const Color(0xFF38BDF8);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.13),
        border: Border.all(color: color.withValues(alpha: 0.36)),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.12), blurRadius: 12),
        ],
      ),
      child: Center(
        child: mail.isOffer
            ? Text(
                mail.offerData?['logoText']?.toString() ?? 'SP',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: size * 0.30,
                ),
              )
            : Icon(
                Icons.person_rounded,
                color: Colors.white54,
                size: size * 0.48,
              ),
      ),
    );
  }

  Widget _miniChip(String text, Color color, bool compact) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 5 : 7,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: compact ? 8 : 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _topBadge(String text, Color color, bool compact) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.26)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: compact ? 10 : 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  BoxDecoration _mailPanelDecoration() {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.045),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.22),
          blurRadius: 18,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  void _handleOfferResponse(bool accepted) {
    final brand = selectedMail?.offerData?['brand'] ?? "Sponsor";
    final offerId = selectedMail?.offerData?['id']?.toString();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(accepted ? "Tebrikler! 🎉" : "Teklif Reddedildi"),
        content: Text(
          accepted
              ? "$brand ile anlaşma sağlandı. Artık yeni görevlerin var!"
              : "Teklifi geri çevirdin. Başka fırsatlar gelecektir.",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Dialogu kapat
              if (accepted && selectedMail?.offerData != null) {
                widget.onSponsorAccepted(selectedMail!.offerData!);
              } else if (!accepted && offerId != null) {
                widget.onSponsorRejected(offerId);
              }
              setState(() {
                mails.removeWhere((m) => m.id == selectedMail?.id);
                selectedMail = null;
              });
            },
            child: const Text(
              "TAMAM",
              style: TextStyle(color: Color(0xFF38BDF8)),
            ),
          ),
        ],
      ),
    );
  }
}
