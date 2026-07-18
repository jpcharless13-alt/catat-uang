// lib/widgets/error_widget.dart

import 'package:flutter/material.dart';
import 'package:catat_uang/utils/app_theme.dart';

/// Widget error yang user-friendly dengan icon, pesan, dan tombol retry.
class AppErrorWidget extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;
  final bool showRetry;

  const AppErrorWidget({
    super.key,
    this.message,
    this.onRetry,
    this.showRetry = true,
  });

  /// Factory untuk network error.
  factory AppErrorWidget.network({VoidCallback? onRetry}) {
    return AppErrorWidget(
      message: 'Tidak dapat terhubung ke server.\nPeriksa koneksi internet Anda.',
      onRetry: onRetry,
    );
  }

  /// Factory untuk data not found.
  factory AppErrorWidget.notFound({String? message}) {
    return AppErrorWidget(
      message: message ?? 'Data tidak ditemukan',
      showRetry: false,
    );
  }

  /// Factory untuk server error.
  factory AppErrorWidget.server({VoidCallback? onRetry}) {
    return AppErrorWidget(
      message: 'Terjadi kesalahan pada server.\nCoba lagi nanti.',
      onRetry: onRetry,
    );
  }

  /// Factory untuk generic error.
  factory AppErrorWidget.generic({String? message, VoidCallback? onRetry}) {
    return AppErrorWidget(
      message: message ?? 'Terjadi kesalahan tidak terduga.',
      onRetry: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/coffee/grafik/error-state.png',
              width: 120,
              height: 120,
            ),
            const SizedBox(height: 16),
            Text(
              message ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Hanken Grotesk',
                fontSize: 16,
                color: AppTokens.onSurfaceVariant,
              ),
            ),
            if (showRetry && onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Wrapper widget yang menampilkan error state atau child.
class ErrorBoundary extends StatelessWidget {
  final bool hasError;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Widget child;

  const ErrorBoundary({
    super.key,
    required this.hasError,
    this.errorMessage,
    this.onRetry,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (hasError) {
      return AppErrorWidget.generic(
        message: errorMessage,
        onRetry: onRetry,
      );
    }
    return child;
  }
}
