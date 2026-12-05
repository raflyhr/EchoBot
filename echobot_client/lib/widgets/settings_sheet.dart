import 'package:flutter/material.dart';
import 'ecobot_logo.dart';

/// Modal info sistem dan preferensi tampilan yang ramah untuk pengguna umum.
class SettingsSheet extends StatefulWidget {
  final bool isConnected;
  final bool isDarkMode;
  final bool showQuickBar;
  final bool hasMessages;
  final Future<bool> Function() onCheckConnection;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleQuickBar;
  final VoidCallback? onClearChat;

  const SettingsSheet({
    super.key,
    required this.isConnected,
    required this.isDarkMode,
    required this.showQuickBar,
    required this.hasMessages,
    required this.onCheckConnection,
    required this.onToggleTheme,
    required this.onToggleQuickBar,
    this.onClearChat,
  });

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late bool _isConnected;
  late bool _isDarkMode;
  late bool _showQuickBar;
  bool _isChecking = false;

  static const List<String> _topics = [
    'Kualitas Udara & Fail-Safe',
    'Pencahayaan Adaptif',
    'Suhu & Kelembapan',
    'Kontrol & Dashboard',
  ];

  @override
  void initState() {
    super.initState();
    _isConnected = widget.isConnected;
    _isDarkMode = widget.isDarkMode;
    _showQuickBar = widget.showQuickBar;
  }

  Future<void> _recheckConnection() async {
    setState(() => _isChecking = true);
    final ok = await widget.onCheckConnection();
    if (!mounted) return;
    setState(() {
      _isChecking = false;
      _isConnected = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                EcoBotLogo(
                  size: 40,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Info & Preferensi Echo Bot',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Asisten pintar kualitas udara & pencahayaan adaptif.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1A1A1A)
                    : const Color(0xFFF3F8F4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isConnected
                          ? const Color(0xFF10B981)
                          : const Color(0xFFF43F5E),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isConnected
                              ? 'Asisten Terhubung'
                              : 'Asisten Sedang Offline',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _isConnected
                              ? 'Siap menjawab pertanyaan Anda.'
                              : 'Periksa jaringan lalu cek ulang.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _isChecking ? null : _recheckConnection,
                    icon: _isChecking
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(_isChecking ? 'Cek...' : 'Cek Ulang'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tampilan',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                _isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
              ),
              title: const Text('Mode Gelap'),
              subtitle: Text(
                _isDarkMode ? 'Tema monokrom gelap aktif' : 'Tema hijau terang aktif',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              value: _isDarkMode,
              onChanged: (_) {
                setState(() => _isDarkMode = !_isDarkMode);
                widget.onToggleTheme();
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.tips_and_updates_rounded),
              title: const Text('Tombol Pertanyaan Cepat'),
              subtitle: Text(
                'Tampilkan saran pertanyaan di atas kolom chat',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              value: _showQuickBar,
              onChanged: (_) {
                setState(() => _showQuickBar = !_showQuickBar);
                widget.onToggleQuickBar();
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Topik yang Dapat Ditanyakan',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _topics.map((topic) {
                return Chip(
                  avatar: Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  label: Text(topic, style: const TextStyle(fontSize: 12.5)),
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (widget.hasMessages && widget.onClearChat != null) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        widget.onClearChat!();
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.delete_sweep_rounded),
                      label: const Text('Hapus Chat'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
