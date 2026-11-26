import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../services/live_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/glass_card.dart';
import '../widgets/glass_segmented.dart';
import '../widgets/line_chart_painter.dart';
import '../widgets/page_layout.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _metric = 0;

  static const _labels = ['Tanah', 'Suhu', 'Gejala'];
  static const _titles = ['Kelembapan Tanah', 'Suhu', 'Gejala Daun (CNN)'];
  static const _units = ['%', '°C', '%'];
  static const _keys = ['soil_moisture', 'temperature', 'cnn_symptom_score'];
  static const _colors = <Color>[
    AppColors.accent,
    Colors.orange,
    Colors.redAccent
  ];

  void _showDetail(BuildContext context, Map<String, dynamic> item) {
    final tColor = dosisColor(item['tingkat_dosis']?.toString());
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.82,
        minChildSize: 0.55,
        maxChildSize: 0.94,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: AppColors.line),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.muted.o(0.28),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Keputusan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item['cnn_label']?.toString() ?? 'Deteksi',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item['last_updated']?.toString() ?? '-',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: tColor.o(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tColor.o(0.55)),
                    ),
                    child: Text(
                      (item['tingkat_dosis'] ?? 'AMAN').toString(),
                      style: TextStyle(
                        color: tColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (item['photo_url'] != null &&
                  (item['photo_url'] as String).isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: CachedNetworkImage(
                      imageUrl: item['photo_url'],
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) => const Center(
                        child: Icon(Icons.broken_image_rounded,
                            color: Colors.grey),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F8F6),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image_not_supported_outlined,
                          color: AppColors.muted, size: 34),
                      SizedBox(height: 8),
                      Text(
                        'Foto keputusan tidak tersedia',
                        style: TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              _resultCard(
                title: 'HASIL KLASIFIKASI CNN',
                icon: Icons.document_scanner_rounded,
                accent: AppColors.primary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['cnn_label']?.toString() ?? 'Tidak ada deteksi',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _infoBlock(
                            'Keyakinan CNN',
                            '${LiveStore.fmt(item['cnn_confidence'])}%',
                          ),
                        ),
                        Expanded(
                          child: _infoBlock(
                            'Skor Gejala',
                            '${LiveStore.fmt(item['cnn_symptom_score'])}%',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _resultCard(
                title: 'REKOMENDASI FUZZY',
                icon: Icons.eco_rounded,
                accent: tColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['status_mitigasi']?.toString() ??
                          'Belum ada keputusan mitigasi',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _infoBlock(
                            'Dosis Rekomendasi',
                            '${LiveStore.fmt(item['dosis_rekomendasi_ml'])} ml',
                          ),
                        ),
                        Expanded(
                          child: _infoBlock(
                            'Dosis Pompa',
                            '${LiveStore.fmt(item['dosis_ml'])} ml',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _resultCard(
                title: 'KONDISI SAAT PENGAMBILAN',
                icon: Icons.sensors_rounded,
                accent: AppColors.primary,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _metricChip(
                      Icons.thermostat_rounded,
                      'Suhu',
                      '${LiveStore.fmt(item['temperature'])}°C',
                    ),
                    _metricChip(
                      Icons.water_drop_outlined,
                      'Udara',
                      '${LiveStore.fmt(item['humidity'])}%',
                    ),
                    _metricChip(
                      Icons.grass_rounded,
                      'Tanah',
                      '${LiveStore.fmt(item['soil_moisture'])}%',
                    ),
                    _metricChip(
                      Icons.timer_outlined,
                      'Cooldown',
                      '${LiveStore.fmt(item['sisa_cooldown_detik'])} dtk',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBlock(String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultCard({
    required String title,
    required IconData icon,
    required Color accent,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.muted,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _metricChip(IconData icon, String label, String value) {
    return Container(
      constraints: const BoxConstraints(minWidth: 92),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LiveStore.instance,
      builder: (context, _) {
        final s = LiveStore.instance;
        final data = s.series(_keys[_metric]);
        final latest = data.isEmpty
            ? '–'
            : '${LiveStore.fmt(data.last)}${_units[_metric]}';

        return PageScaffold(
          children: [
            const LargeTitle(
              title: 'Riwayat\nMonitoring',
              subtitle: 'Rekaman aktivitas dan riwayat keputusan fuzzy.',
            ),
            const SizedBox(height: 24),
            GlassSegmented(
              labels: _labels,
              index: _metric,
              onChanged: (i) => setState(() => _metric = i),
            ),
            const SizedBox(height: 18),
            GlassCard(
              radius: 32,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_titles[_metric], style: AppText.caption),
                  const SizedBox(height: 4),
                  Text(
                    latest,
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: data.length < 2
                        ? const Center(
                            child: Text('Belum cukup data untuk grafik.',
                                style: AppText.caption),
                          )
                        : AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            child: CustomPaint(
                              key: ValueKey(_metric),
                              painter: LineChartPainter(data, _colors[_metric]),
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.online
                        ? 'Data dari server (${data.length} titik riwayat).'
                        : (s.error ?? 'Menghubungkan…'),
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const SectionTitle(
              title: 'Daftar Riwayat Keputusan',
              subtitle: 'Urutan terbaru dari server (pilih kartu untuk detail)',
            ),
            const SizedBox(height: 14),
            if (s.history.isEmpty)
              GlassCard(
                radius: 24,
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.history_rounded,
                          size: 42, color: AppColors.muted.o(0.5)),
                      const SizedBox(height: 10),
                      const Text(
                        'Belum ada data riwayat',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.online
                            ? 'Data riwayat akan muncul otomatis.'
                            : (s.error ?? 'Menghubungkan ke server…'),
                        textAlign: TextAlign.center,
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: s.history.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final h = s.history[index];
                  final tColor = dosisColor(h['tingkat_dosis']?.toString());
                  final photo = h['photo_url']?.toString();

                  return GlassCard(
                    radius: 22,
                    padding: const EdgeInsets.all(16),
                    onTap: () => _showDetail(context, h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (photo != null && photo.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: CachedNetworkImage(
                              imageUrl: photo,
                              width: 58,
                              height: 58,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                width: 58,
                                height: 58,
                                color: AppColors.primary.o(0.1),
                                child: const Icon(Icons.image,
                                    size: 20, color: Colors.grey),
                              ),
                              errorWidget: (context, url, error) => Container(
                                width: 58,
                                height: 58,
                                color: AppColors.primary.o(0.1),
                                child: const Icon(Icons.broken_image,
                                    size: 20, color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: tColor.o(0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.document_scanner_rounded,
                              color: tColor,
                              size: 26,
                            ),
                          ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      h['cnn_label']?.toString() ??
                                          'Pemeriksaan Daun',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: tColor.o(0.16),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      (h['tingkat_dosis'] ?? '-').toString(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: tColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                h['last_updated']?.toString() ?? '-',
                                style: AppText.caption,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Dosis: ${LiveStore.fmt(h['dosis_ml'])} ml · Suhu: ${LiveStore.fmt(h['temperature'])}°C · Tanah: ${LiveStore.fmt(h['soil_moisture'])}%',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink.o(0.7),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.muted,
                          size: 20,
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
