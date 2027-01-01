import 'package:flutter/material.dart';

import '../providers/isyaratku_provider.dart';
import '../../../constants/app_colors.dart';
import '../../../widgets/teman_loading.dart';

/// Memberi tahu pengguna bila model isyarat belum siap, supaya huruf "-"
/// tidak disangka sebagai hasil deteksi.
class ModelStatusBanner extends StatelessWidget {
  final ModelStatus status;
  final String modeName;
  final String? message;
  final VoidCallback? onRetry;

  const ModelStatusBanner({
    super.key,
    required this.status,
    required this.modeName,
    this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ModelStatus.ready:
        return const SizedBox.shrink();
      case ModelStatus.loading:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const TemanDots(size: 7),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Memuat model $modeName…',
                  style: TextStyle(
                    fontSize: 15,
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      case ModelStatus.failed:
        return Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
          decoration: BoxDecoration(
            color: context.colors.dangerSoft,
            borderRadius: BorderRadius.circular(18),
            
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, color: context.colors.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message ?? 'Model $modeName gagal dimuat.',
                      style: TextStyle(
                        fontSize: 15,
                        color: context.colors.danger,
                      ),
                    ),
                  ),
                ],
              ),
              if (onRetry != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onRetry,
                    child: const Text('Coba lagi'),
                  ),
                ),
            ],
          ),
        );
    }
  }
}
