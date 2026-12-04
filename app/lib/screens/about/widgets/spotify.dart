part of 'about_actions_section.dart';
// ignore_for_file: unused_element

extension _AboutActionsSectionSpotify on _AboutActionsSectionState {
  // UI flow for selecting Spotify import mode and optional start date filter.
  Future<void> _importSpotifyJsonFromFile() async {
    var importMode = ImportMode.mergeSkipDuplicates;
    DateTime? startFromDate;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Image.asset('assets/spotify.png', width: 28, height: 28),
                  const SizedBox(width: 12),
                  const Text('Import Spotify JSON'),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<ImportMode>(
                      isExpanded: true,
                      initialValue: importMode,
                      decoration: InputDecoration(
                        labelText: 'Import mode',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: ImportMode.mergeSkipDuplicates,
                          child: Text('Merge & Skip Duplicates'),
                        ),
                        DropdownMenuItem(
                          value: ImportMode.mergeUpdateDuplicates,
                          child: Text('Merge & Update Existing'),
                        ),
                        DropdownMenuItem(
                          value: ImportMode.replaceAll,
                          child: Text('Overwrite Everything'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setDialogState(() {
                          importMode = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Filtering Options',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select Spotify JSON files such as listening history, '
                      'playlists, your library, Wrapped, or Sound Capsule. '
                      'You can select multiple history chunks.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.calendar_today_rounded,
                            size: 20,
                          ),
                        ),
                        title: const Text(
                          'Start from date',
                          style: TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          startFromDate == null
                              ? 'Import all history'
                              : _formatDateLabel(startFromDate!),
                          style: TextStyle(
                            color: startFromDate == null
                                ? Colors.grey
                                : AppColors.primary,
                            fontWeight: startFromDate == null
                                ? null
                                : FontWeight.w600,
                          ),
                        ),
                        trailing: TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: dialogContext,
                              initialDate: startFromDate ?? DateTime.now(),
                              firstDate: DateTime(2010, 1, 1),
                              lastDate: DateTime.now(),
                              helpText: 'Import entries on/after this date',
                            );
                            if (picked == null) return;
                            setDialogState(() {
                              startFromDate = DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                              );
                            });
                          },
                          child: const Text('Select'),
                        ),
                      ),
                    ),
                    if (startFromDate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TextButton.icon(
                          onPressed: () {
                            setDialogState(() {
                              startFromDate = null;
                            });
                          },
                          icon: const Icon(Icons.clear, size: 16),
                          label: const Text(
                            'Remove date filter',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1DB954),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Choose Spotify JSON'),
                ),
              ],
            );
          },
        );
      },
    );

    if (proceed != true) return;

    FilePickerResult? picked;
    try {
      picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: true,
        withData: true,
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File picker unavailable on this platform build'),
        ),
      );
      return;
    }

    if (picked == null || picked.files.isEmpty) return;
    await _runSpotifyImport(
      picked.files,
      importMode: importMode,
      startFromDate: startFromDate,
    );
  }

  // Converts selected Spotify JSON files and delegates to the shared importer.
  Future<void> _runSpotifyImport(
    List<PlatformFile> selectedFiles, {
    required ImportMode importMode,
    DateTime? startFromDate,
  }) async {
    try {
      final fileContents = <String>[];
      for (final selected in selectedFiles) {
        final bytes = await _readPickedBytes(selected);
        if (bytes == null || bytes.isEmpty) {
          throw FormatException(
            'Selected file "${selected.name}" is empty or unreadable',
          );
        }
        fileContents.add(_decodeTextWithFallback(bytes));
      }

      final convertedPayload = spotifyJsonFilesToImportPayload(
        fileContents,
        startFromDate: startFromDate,
      );
      await _runImport(jsonEncode(convertedPayload), importMode: importMode);
    } on FormatException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid Spotify export: ${error.message}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not read Spotify export: $error')),
      );
    }
  }

  String _formatDateLabel(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
