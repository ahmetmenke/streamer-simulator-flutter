import 'dart:ui';
import 'package:flutter/material.dart';

class ProfilSayfasi extends StatelessWidget {
  final String yayinciAdi;
  final String secilenAvatar;
  final int takipci;
  final int para;
  final int seviye;

  const ProfilSayfasi({
    super.key,
    required this.yayinciAdi,
    required this.secilenAvatar,
    required this.takipci,
    required this.para,
    required this.seviye,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    
    // Esnek boyutlar, genişliği ve yüksekliği sınırlıyoruz ama taşmayı önleyeceğiz
    final width = MediaQuery.of(context).size.width * (isLandscape ? 0.85 : 0.90);
    final height = MediaQuery.of(context).size.height * (isLandscape ? 0.85 : 0.75);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Arka Plan Karartma ve Ultra Blur (Glassmorphism)
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
          
          Center(
            child: SafeArea(
              child: Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.25),
                      blurRadius: 50,
                      spreadRadius: -5,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Stack(
                    children: [
                      // --- Arka Plan Neon Parıltıları ---
                      Positioned(
                        top: -60,
                        left: -60,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                            boxShadow: const [BoxShadow(blurRadius: 100, color: Color(0xFF6366F1))],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -60,
                        right: -60,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFA855F7).withValues(alpha: 0.3),
                            boxShadow: const [BoxShadow(blurRadius: 100, color: Color(0xFFA855F7))],
                          ),
                        ),
                      ),

                      // --- İçerik Bölümü (Scroll eklendi) ---
                      Positioned.fill(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                          child: isLandscape
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 4, child: _buildProfileInfoCard(context)),
                                    const SizedBox(width: 24),
                                    Expanded(flex: 6, child: _buildStatsAndBadges(context)),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildProfileInfoCard(context),
                                    const SizedBox(height: 24),
                                    _buildStatsAndBadges(context),
                                  ],
                                ),
                        ),
                      ),

                      // --- Kapatma Butonu (Sağ Üst) ---
                      Positioned(
                        top: 10,
                        right: 10,
                        child: IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 28),
                          onPressed: () => Navigator.pop(context),
                          hoverColor: Colors.white10,
                          splashRadius: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Profil Resmi, İsim ve Seviyenin Olduğu Kart
  Widget _buildProfileInfoCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Neon Çerçeveli Avatar
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFA855F7).withValues(alpha: 0.6),
                  blurRadius: 25,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 40, // Biraz küçültüldü
              backgroundColor: const Color(0xFF1E293B),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  secilenAvatar,
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Yayıncı İsmi
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              yayinciAdi.isEmpty ? "YAYINCI" : yayinciAdi.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 10),
          
          // Seviye Rozeti
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.orangeAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.orangeAccent.withValues(alpha: 0.2),
                  blurRadius: 10,
                )
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                "SEVİYE $seviye",
                style: const TextStyle(
                  color: Colors.orangeAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// İstatistikler ve Başarımların Olduğu Kısım
  Widget _buildStatsAndBadges(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // İstatistik Kartları
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _statCard("TAKİPÇİ", takipci.toString(), Icons.people_alt_rounded, const Color(0xFF38BDF8)),
            _statCard("KAZANÇ", "$para₺", Icons.account_balance_wallet_rounded, const Color(0xFF34D399)),
            _statCard("İTİBAR", "98/100", Icons.workspace_premium_rounded, const Color(0xFFFBBF24)),
          ],
        ),
        
        const SizedBox(height: 24),
        
        Row(
          children: [
            Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1), thickness: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                "BAŞARIMLAR",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.0,
                ),
              ),
            ),
            Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1), thickness: 1)),
          ],
        ),
        
        const SizedBox(height: 20),
        
        // Rozetler (Wrap kullanıldı ki sığmazsa alt satıra geçsin)
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 15,
          runSpacing: 15,
          children: [
            _rozetIcon(Icons.verified_rounded, const Color(0xFF38BDF8), "Onaylı Yayıncı"),
            _rozetIcon(Icons.local_fire_department_rounded, const Color(0xFFEF4444), "Yükselen Yıldız"),
            _rozetIcon(Icons.diamond_rounded, const Color(0xFFA855F7), "Zengin İçerik Üreticisi"),
          ],
        ),
      ],
    );
  }

  /// Tekil İstatistik Kartı Oluşturucu
  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.05),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tekil Rozet İkonu Oluşturucu
  Widget _rozetIcon(IconData icon, Color color, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}
