import 'package:flutter/material.dart';

/// Banner informasi ringan saat aplikasi memakai cache offline atau Supabase belum dikonfigurasi.
class OfflineStatusBanner extends StatelessWidget {
  const OfflineStatusBanner({
    super.key,
    required this.isOfflineCache,
    required this.hasSupabaseConfig,
    required this.onRetry,
  });

  final bool isOfflineCache;
  final bool hasSupabaseConfig;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (!isOfflineCache && hasSupabaseConfig) {
      return const SizedBox.shrink();
    }

    final message = !hasSupabaseConfig
        ? 'Mode lokal: Konfigurasi Supabase belum diisi saat build.'
        : 'Sedang offline • Menampilkan daftar resep terakhir yang tersimpan.';

    return Material(
      color: const Color(0xFFFFF3E0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 18,
              color: Color(0xFFE65100),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFFBF360C),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            if (hasSupabaseConfig)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Sinkronkan'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Tampilan kosong generik dengan ikon, judul, deskripsi, dan tombol aksi opsional.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 42, color: colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tampilan error saat data gagal dimuat pertama kali dan belum ada cache lokal.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: Icons.wifi_off_rounded,
      title: 'Belum Bisa Memuat Resep',
      subtitle: message,
      actionLabel: 'Coba Lagi',
      onAction: onRetry,
    );
  }
}
