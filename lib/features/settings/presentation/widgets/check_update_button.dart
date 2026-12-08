import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:open_filex/open_filex.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/update/app_release_info.dart';
import '../../../../core/update/app_update_service.dart';
import '../../../../core/utils/user_facing_error.dart';

class CheckUpdateButton extends ConsumerStatefulWidget {
  const CheckUpdateButton({super.key});

  @override
  ConsumerState<CheckUpdateButton> createState() => _CheckUpdateButtonState();
}

class _CheckUpdateButtonState extends ConsumerState<CheckUpdateButton> {
  bool _checking = false;

  Future<void> _onCheck() async {
    setState(() => _checking = true);
    try {
      final service = ref.read(appUpdateServiceProvider);
      final result = await service.check();
      if (!mounted) return;

      if (!result.hasUpdate) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Sudah terbaru (v${result.local.version}+${result.local.buildNumber})',
            ),
          ),
        );
        return;
      }

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => _UpdateAvailableDialog(
          info: result.remote,
          service: service,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: _checking ? null : _onCheck,
      icon: _checking
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(PhosphorIconsRegular.arrowCircleUp),
      label: Text(_checking ? 'Memeriksa…' : 'Cek Pembaruan'),
    );
  }
}

class _UpdateAvailableDialog extends StatefulWidget {
  const _UpdateAvailableDialog({
    required this.info,
    required this.service,
  });

  final AppReleaseInfo info;
  final AppUpdateService service;

  @override
  State<_UpdateAvailableDialog> createState() => _UpdateAvailableDialogState();
}

class _UpdateAvailableDialogState extends State<_UpdateAvailableDialog> {
  bool _downloading = false;
  double? _progress;
  CancelToken? _cancelToken;

  @override
  void dispose() {
    _cancelToken?.cancel('Dialog ditutup');
    super.dispose();
  }

  Future<void> _downloadAndInstall() async {
    setState(() {
      _downloading = true;
      _progress = 0;
    });
    _cancelToken = CancelToken();

    try {
      final path = await widget.service.downloadApk(
        widget.info,
        cancelToken: _cancelToken,
        onProgress: (received, total) {
          if (!mounted || total <= 0) return;
          setState(() => _progress = received / total);
        },
      );
      if (!mounted) return;

      final result = await OpenFilex.open(path);
      if (!mounted) return;

      if (result.type != ResultType.done) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.message.isNotEmpty
                  ? result.message
                  : 'Gagal membuka installer APK',
            ),
          ),
        );
      }
      Navigator.of(context).pop();
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
      setState(() {
        _downloading = false;
        _progress = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
      setState(() {
        _downloading = false;
        _progress = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Pembaruan tersedia'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Versi ${info.versionName} (build ${info.buildNumber})',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (info.changelog.trim().isNotEmpty) ...[
            const Gap(10),
            Text('Changelog', style: theme.textTheme.labelLarge),
            const Gap(4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: SingleChildScrollView(
                child: Text(
                  info.changelog,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
          ],
          if (_downloading) ...[
            const Gap(16),
            LinearProgressIndicator(value: _progress),
            const Gap(8),
            Text(
              _progress == null
                  ? 'Mengunduh…'
                  : 'Mengunduh ${(_progress! * 100).clamp(0, 100).toStringAsFixed(0)}%',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _downloading
              ? null
              : () => Navigator.of(context).pop(),
          child: const Text('Nanti'),
        ),
        FilledButton(
          onPressed: _downloading ? null : _downloadAndInstall,
          child: Text(_downloading ? 'Mengunduh…' : 'Update Sekarang'),
        ),
      ],
    );
  }
}
