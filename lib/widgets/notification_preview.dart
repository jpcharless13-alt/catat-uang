// lib/widgets/notification_preview.dart

import 'package:flutter/material.dart';
import '../models/persona_model.dart';
import '../services/persona_service.dart';

/// Widget untuk preview notifikasi berdasarkan persona.
/// Ditampilkan di settings atau persona selector.
class NotificationPreviewWidget extends StatefulWidget {
  const NotificationPreviewWidget({super.key});

  @override
  State<NotificationPreviewWidget> createState() =>
      _NotificationPreviewWidgetState();
}

class _NotificationPreviewWidgetState
    extends State<NotificationPreviewWidget> {
  List<NotificationPreview> _previews = [];
  bool _loading = true;
  String _personaType = 'genz';

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    setState(() => _loading = true);
    try {
      final previews = await PersonaService.getNotificationPreview();
      final persona = await PersonaService.getPersona();
      if (mounted) {
        setState(() {
          _previews = previews;
          _personaType = persona.personaType;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Color get _personaColor {
    switch (_personaType) {
      case 'genz':
        return Colors.purple;
      case 'ayah':
        return Colors.blue;
      case 'ibu':
        return Colors.pink;
      default:
        return Colors.purple;
    }
  }

  String get _personaEmoji {
    switch (_personaType) {
      case 'genz':
        return '👾';
      case 'ayah':
        return '👨';
      case 'ibu':
        return '👩';
      default:
        return '💡';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_previews.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text(_personaEmoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contoh Notifikasi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    Text(
                      'Ini contoh notifikasi yang akan kamu terima sebagai ${_personaType == 'genz' ? 'Gen Z' : _personaType == 'ayah' ? 'Ayah' : 'Ibu'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Preview cards
        ..._previews.map((preview) => _buildPreviewCard(preview)),

        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildPreviewCard(NotificationPreview preview) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _personaColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.notifications,
              size: 18,
              color: _personaColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Trigger label
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _personaColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    preview.triggerLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _personaColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // Title
                Text(
                  preview.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                // Body
                Text(
                  preview.body,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog untuk menampilkan preview notifikasi
class NotificationPreviewDialog extends StatelessWidget {
  const NotificationPreviewDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const NotificationPreviewDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active,
                      color: Color(0xFF2596BE)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Preview Notifikasi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(),
            // Content
            const Flexible(
              child: SingleChildScrollView(
                child: NotificationPreviewWidget(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
