import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../utils/ui_helpers.dart';
import '../../../../models/project_models.dart';
import '../../../../main.dart';
import '../../../../services/app_localizations.dart';

class OrderInvoiceSection extends StatefulWidget {
  final Order order;
  const OrderInvoiceSection({super.key, required this.order});

  @override
  State<OrderInvoiceSection> createState() => _OrderInvoiceSectionState();
}

class _OrderInvoiceSectionState extends State<OrderInvoiceSection> {
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 70, // Compress image
        maxWidth: 1920,
      );

      if (image == null) return;

      setState(() {
        _isUploading = true;
      });

      final file = File(image.path);
      await projectController.uploadInvoiceImage(
        widget.order.projectId,
        widget.order.id,
        file,
      );

      if (mounted) {
        AppUI.showToast(context, 'Tải ảnh hóa đơn thành công!', type: ToastType.success);
      }
    } catch (e) {
      if (mounted) {
        AppUI.showToast(context, 'Lỗi: $e', type: ToastType.error);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(AppLocalizations.tr('take_new_photo')),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndUploadImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(AppLocalizations.tr('choose_from_gallery')),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndUploadImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showImageDialog(String url) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(8),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              InteractiveViewer(
                child: url.startsWith('data:image')
                    ? Image.memory(
                        base64Decode(url.split(',').last),
                        fit: BoxFit.contain,
                      )
                    : CachedNetworkImage(
                        imageUrl: url,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        errorWidget: (context, url, error) => Icon(Icons.error, color: Theme.of(context).colorScheme.onSurface),
                      ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: Icon(Icons.close, color: Theme.of(context).colorScheme.onSurface, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteInvoice(String url) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.tr('delete_invoice_title')),
        content: Text(AppLocalizations.tr('delete_invoice_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppLocalizations.tr('delete')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      setState(() => _isUploading = true);
      await projectController.deleteInvoiceImage(widget.order.id, url);
      if (mounted) {
        AppUI.showToast(context, 'Đã xóa hóa đơn', type: ToastType.success);
      }
    } catch (e) {
      if (mounted) {
        AppUI.showToast(context, 'Lỗi khi xóa: $e', type: ToastType.error);
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.description_outlined, color: Theme.of(context).colorScheme.primary),
                  SizedBox(width: 8),
                  Text(
                    AppLocalizations.tr('invoice_documents_title'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              if (_isUploading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                IconButton(
                  onPressed: _showImagePickerOptions,
                  icon: Icon(Icons.add_a_photo, color: Theme.of(context).colorScheme.primary),
                  tooltip: AppLocalizations.tr('invoice_documents_title'),
                ),
            ],
          ),
          if (widget.order.invoiceUrls.isNotEmpty) ...[
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: widget.order.invoiceUrls.length,
              itemBuilder: (context, index) {
                final url = widget.order.invoiceUrls[index];
                return Stack(
                  children: [
                    GestureDetector(
                      onTap: () => _showImageDialog(url),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: url.startsWith('data:image')
                            ? Image.memory(
                                base64Decode(url.split(',').last),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              )
                            : CachedNetworkImage(
                                imageUrl: url,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                placeholder: (context, url) => Container(
                                  color: Theme.of(context).dividerColor,
                                  child: const Center(
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  color: Theme.of(context).dividerColor,
                                  child: Icon(Icons.error, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54)),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _deleteInvoice(url),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.close, color: Theme.of(context).colorScheme.onSurface, size: 14),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ] else ...[
            const SizedBox(height: 16),
            Center(
              child: Text(
                AppLocalizations.tr('no_invoice_attached'),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54), fontSize: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
