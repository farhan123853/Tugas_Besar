import 'package:flutter/material.dart';
import '../model/pengiriman.dart';

class KartuPengiriman extends StatelessWidget {
  final Pengiriman pengiriman;
  final VoidCallback onTap;

  const KartuPengiriman({
    super.key,
    required this.pengiriman,
    required this.onTap,
  });

  ({Color latar, Color teks, Color border}) _warnaStatus(
    String status,
    bool gelap,
  ) {
    switch (status) {
      case 'Menunggu Pickup':
        return gelap
            ? (
                latar: const Color(0xFF451A03),
                teks: const Color(0xFFFDE68A),
                border: const Color(0xFF92400E),
              )
            : (
                latar: const Color(0xFFFFFBEB),
                teks: const Color(0xFF92400E),
                border: const Color(0xFFFCD34D),
              );
      case 'Dalam Perjalanan':
        return gelap
            ? (
                latar: const Color(0xFF172554),
                teks: const Color(0xFFBFDBFE),
                border: const Color(0xFF1D4ED8),
              )
            : (
                latar: const Color(0xFFEFF6FF),
                teks: const Color(0xFF1E40AF),
                border: const Color(0xFFBFDBFE),
              );
      case 'Diterima':
        return gelap
            ? (
                latar: const Color(0xFF052E16),
                teks: const Color(0xFFBBF7D0),
                border: const Color(0xFF15803D),
              )
            : (
                latar: const Color(0xFFF0FDF4),
                teks: const Color(0xFF166534),
                border: const Color(0xFF86EFAC),
              );
      default:
        return gelap
            ? (
                latar: const Color(0xFF1F2937),
                teks: const Color(0xFFE2E8F0),
                border: const Color(0xFF334155),
              )
            : (
                latar: const Color(0xFFF1F5F9),
                teks: const Color(0xFF334155),
                border: const Color(0xFFCBD5E1),
              );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaKartu = gelap ? const Color(0xFF111827) : Colors.white;
    final warnaBorder = gelap
        ? const Color(0xFF1F2937)
        : const Color(0xFFE2E8F0);
    final warnaAksi = gelap ? const Color(0xFF1F2937) : const Color(0xFFF1F5F9);
    final warnaTeksUtama = gelap
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final warnaTeksSekunder = gelap
        ? const Color(0xFF94A3B8)
        : const Color(0xFF475569);
    final warnaIkon = gelap ? const Color(0xFFCBD5E1) : const Color(0xFF334155);
    final badge = _warnaStatus(pengiriman.status, gelap);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: warnaKartu,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: warnaBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            pengiriman.resi,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: warnaTeksUtama,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: badge.latar,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: badge.border),
                            ),
                            child: Text(
                              pengiriman.status,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: badge.teks,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${pengiriman.asal.kota} - ${pengiriman.kotaTujuan}',
                        style: TextStyle(
                          fontSize: 13,
                          color: warnaTeksSekunder,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: warnaAksi,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: warnaIkon,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
