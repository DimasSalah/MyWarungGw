import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_warung/core/constants/app_colors.dart';
import 'package:my_warung/core/utils/date_formatter.dart';
import 'package:my_warung/core/widgets/app_page_title.dart';
import 'package:my_warung/core/widgets/app_section_card.dart';
import 'package:my_warung/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:my_warung/features/backup/presentation/cubit/backup_state.dart';
import 'package:share_plus/share_plus.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BackupCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BackupCubit, BackupState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status != BackupStatus.working,
      listener: (context, state) {
        if (state.status == BackupStatus.success && state.message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message!)));
        }
        if (state.status == BackupStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message ?? 'Proses backup gagal.')),
          );
        }
      },
      builder: (context, state) {
        final working = state.status == BackupStatus.working;
        return Scaffold(
          appBar: AppBar(title: const Text('Pengaturan Data')),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const AppPageTitle(
                title: 'Backup Data',
                subtitle: 'Lindungi seluruh data warung Anda',
                icon: Icons.cloud_done_outlined,
              ),
              if (working)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                ),
              if (state.backupIsOverdue)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: AppColors.warningContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.secondaryContainer),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.notification_important_outlined,
                        color: AppColors.warning,
                        size: 30,
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saatnya membuat backup',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(color: AppColors.warning),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Backup terbaru membantu menjaga data jika ponsel rusak atau berganti.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppSectionCard(
                  title: 'Backup terakhir',
                  subtitle: state.lastBackup == null
                      ? 'Belum pernah membuat backup'
                      : DateFormatter.formatDateTime(
                          state.lastBackup!.exportedAt,
                        ),
                  icon: Icons.history_rounded,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: state.lastBackup == null
                          ? AppColors.surfaceMuted
                          : AppColors.successContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          state.lastBackup == null
                              ? Icons.cloud_off_outlined
                              : Icons.verified_rounded,
                          color: state.lastBackup == null
                              ? AppColors.textSecondary
                              : AppColors.success,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            state.lastBackup == null
                                ? 'Data belum terlindungi'
                                : 'Backup tersedia dan siap dibagikan',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppSectionCard(
                  title: 'Simpan salinan data',
                  subtitle: 'Backup berisi produk, foto, pelanggan, dan utang',
                  icon: Icons.shield_outlined,
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: working
                              ? null
                              : context.read<BackupCubit>().exportData,
                          icon: const Icon(Icons.archive_outlined),
                          label: Text(
                            working
                                ? 'Sedang Memproses...'
                                : 'Buat Backup Baru',
                          ),
                        ),
                      ),
                      if (state.lastBackup != null) ...[
                        const SizedBox(height: 11),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: working
                                ? null
                                : () => SharePlus.instance.share(
                                    ShareParams(
                                      files: [
                                        XFile(state.lastBackup!.filePath),
                                      ],
                                      text: 'Backup data Toko Sembako',
                                    ),
                                  ),
                            icon: const Icon(Icons.ios_share_outlined),
                            label: const Text('Bagikan Backup Terakhir'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppSectionCard(
                  title: 'Pulihkan data',
                  subtitle: 'Gunakan file ZIP dari backup sebelumnya',
                  icon: Icons.restore_rounded,
                  backgroundColor: AppColors.warningContainer,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Perhatian: data yang ada sekarang akan diganti oleh isi backup.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: working
                              ? null
                              : () => _pickAndConfirmImport(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.warning,
                            side: const BorderSide(color: AppColors.warning),
                          ),
                          icon: const Icon(Icons.folder_open_outlined),
                          label: const Text('Pilih File Backup'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickAndConfirmImport(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    final filePath = result?.files.singleOrNull?.path;
    if (filePath == null || !context.mounted) return;
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warning,
              size: 40,
            ),
            title: const Text('Pulihkan backup?'),
            content: const Text(
              'Semua produk, foto, pelanggan, dan riwayat utang saat ini akan diganti.',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.warning,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                icon: const Icon(Icons.restore_rounded),
                label: const Text('Pulihkan'),
              ),
            ],
          ),
        ) ??
        false;
    if (confirmed && context.mounted) {
      context.read<BackupCubit>().importData(filePath);
    }
  }
}
