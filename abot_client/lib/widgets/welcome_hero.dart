import 'package:flutter/material.dart';
import 'ecobot_logo.dart';

/// Item prompt cepat yang sesuai dengan basis pengetahuan `data.json`.
class QuickPromptItem {
  final String category;
  final String prompt;
  final IconData icon;

  const QuickPromptItem({
    required this.category,
    required this.prompt,
    required this.icon,
  });
}

/// Daftar pertanyaan singkat pada tampilan awal.
const List<QuickPromptItem> defaultQuickPrompts = [
  QuickPromptItem(
    category: 'Ringkasan',
    prompt: 'Apa itu EcoBot?',
    icon: Icons.memory_rounded,
  ),
  QuickPromptItem(
    category: 'Suhu & RH',
    prompt: 'Fungsi DHT11?',
    icon: Icons.thermostat_rounded,
  ),
  QuickPromptItem(
    category: 'Display',
    prompt: 'Fungsi OLED?',
    icon: Icons.monitor_rounded,
  ),
  QuickPromptItem(
    category: 'Aktuator',
    prompt: 'Servo & relay?',
    icon: Icons.settings_input_component_rounded,
  ),
  QuickPromptItem(
    category: 'Arsitektur',
    prompt: 'Kenapa dual-core?',
    icon: Icons.speed_rounded,
  ),
  QuickPromptItem(
    category: 'Suara & AI',
    prompt: 'Asisten AI?',
    icon: Icons.record_voice_over_rounded,
  ),
];

/// Daftar 8 rekomendasi pertanyaan singkat di atas kolom chat.
const List<QuickPromptItem> composerQuickPrompts = [
  QuickPromptItem(
    category: 'Keamanan',
    prompt: 'Cara kerja fail-safe?',
    icon: Icons.shield_rounded,
  ),
  QuickPromptItem(
    category: 'Hardware',
    prompt: 'Pin ESP32-S3?',
    icon: Icons.developer_board_rounded,
  ),
  QuickPromptItem(
    category: 'Sensor Gas',
    prompt: 'Fungsi MQ-135?',
    icon: Icons.air_rounded,
  ),
  QuickPromptItem(
    category: 'Cahaya',
    prompt: 'Lampu adaptif LDR?',
    icon: Icons.lightbulb_outline_rounded,
  ),
  QuickPromptItem(
    category: 'Threshold',
    prompt: 'Ambang gas & LDR?',
    icon: Icons.tune_rounded,
  ),
  QuickPromptItem(
    category: 'Offline',
    prompt: 'Jika Wi-Fi putus?',
    icon: Icons.wifi_off_rounded,
  ),
  QuickPromptItem(
    category: 'Cloud',
    prompt: 'Sync Firebase?',
    icon: Icons.cloud_sync_rounded,
  ),
  QuickPromptItem(
    category: 'Komponen',
    prompt: 'Biaya komponen?',
    icon: Icons.receipt_long_rounded,
  ),
];

/// Tampilan sambutan modern saat riwayat percakapan masih kosong.
class WelcomeHero extends StatelessWidget {
  final ValueChanged<String> onSelectPrompt;
  final bool isConnected;

  const WelcomeHero({
    super.key,
    required this.onSelectPrompt,
    required this.isConnected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const EcoBotLogo(size: 82, showGlow: true),
              const SizedBox(height: 20),
              Text(
                'Hai, aku EcoBot!',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Asisten pintar untuk sistem otomasi fail-safe kualitas udara & pencahayaan adaptif berbasis ESP32-S3.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              if (!isConnected) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF2B1D12)
                        : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Colors.amber,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Server PHP belum terdeteksi. Pastikan `index.php` berjalan atau cek menu Pengaturan.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? const Color(0xFFFDE68A)
                                : const Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Coba tanyakan sesuatu:',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 520;
                  final cardWidth = isWide
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: defaultQuickPrompts.map((item) {
                      return SizedBox(
                        width: cardWidth,
                        child: _PromptCard(
                          item: item,
                          onTap: () => onSelectPrompt(item.prompt),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromptCard extends StatelessWidget {
  final QuickPromptItem item;
  final VoidCallback onTap;

  const _PromptCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark ? const Color(0xFF151B2C) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.07),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  item.icon,
                  size: 19,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.category,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.prompt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
