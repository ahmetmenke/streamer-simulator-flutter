import 'dart:ui';

import 'package:flutter/material.dart';

class SponsorsPanel extends StatelessWidget {
  final List<Map<String, dynamic>> sponsors;
  final Function(Map<String, dynamic>) onSponsorTap;
  final bool compact;

  const SponsorsPanel({
    super.key,
    required this.sponsors,
    required this.onSponsorTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 22 : 28),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: compact ? 10 : 12,
          sigmaY: compact ? 10 : 12,
        ),
        child: Container(
          padding: EdgeInsets.all(compact ? 12 : 16),
          decoration: BoxDecoration(
            color: const Color(0xFF081326).withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(compact ? 22 : 28),
            border: Border.all(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1D4ED8).withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.handshake_rounded,
                      color: Color(0xFF93C5FD),
                      size: compact ? 18 : 20,
                    ),
                    SizedBox(width: compact ? 8 : 10),
                    Text(
                      "Sponsorlar",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 13 : 15,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 10 : 14),
                if (sponsors.isEmpty)
                  Container(
                    padding: EdgeInsets.all(compact ? 14 : 18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(compact ? 16 : 20),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Henuz aktif sponsor yok",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 13 : 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: compact ? 6 : 8),
                        Text(
                          "Posta kutusunu kontrol et. Gelen teklifleri kabul ettikce bu alan dolacak.",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: compact ? 10 : 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ...sponsors.map((sponsor) {
                  return GestureDetector(
                    onTap: () => onSponsorTap(sponsor),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.all(compact ? 12 : 14),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(compact ? 18 : 22),
                        border: Border.all(
                          color: (sponsor['color'] as Color).withValues(
                            alpha: 0.38,
                          ),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (sponsor['color'] as Color).withValues(
                              alpha: 0.14,
                            ),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: compact ? 38 : 44,
                                height: compact ? 38 : 44,
                                decoration: BoxDecoration(
                                  color: (sponsor['color'] as Color).withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    compact ? 12 : 14,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    sponsor['logoText']?.toString() ?? 'SP',
                                    style: TextStyle(
                                      color: sponsor['color'],
                                      fontSize: compact ? 13 : 15,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: compact ? 10 : 12),
                              Expanded(
                                child: Text(
                                  sponsor['brand'],
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: compact ? 12 : 14,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.open_in_new_rounded,
                                color: Colors.white38,
                                size: compact ? 15 : 18,
                              ),
                            ],
                          ),
                          SizedBox(height: compact ? 8 : 10),
                          Text(
                            sponsor['details'] is List &&
                                    (sponsor['details'] as List).isNotEmpty
                                ? (sponsor['details'] as List).first.toString()
                                : "Detaylar icin karti ac",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: (sponsor['color'] as Color).withValues(
                                alpha: 0.9,
                              ),
                              fontSize: compact ? 9 : 11,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                          SizedBox(height: compact ? 8 : 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: sponsor['progress'],
                              backgroundColor: Colors.white10,
                              color: sponsor['color'],
                              minHeight: compact ? 4 : 5,
                            ),
                          ),
                          SizedBox(height: compact ? 8 : 10),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 10 : 12,
                              vertical: compact ? 6 : 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(
                                compact ? 12 : 14,
                              ),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "DETAYLAR",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: compact ? 9 : 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(width: compact ? 4 : 6),
                                Icon(
                                  Icons.open_in_new_rounded,
                                  color: Colors.white54,
                                  size: compact ? 12 : 14,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
