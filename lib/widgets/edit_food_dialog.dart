
  import 'dart:typed_data';

  import 'package:flutter/material.dart';
  import 'package:image_picker/image_picker.dart';

  import '../models/food.dart';
  import '../services/api_client.dart';
  import '../themes/app_colors.dart';
  import '../themes/theme_ext.dart';

  class EditFoodDialog extends StatefulWidget {
    final Food food;

      final Future<void> Function(
      String nama,
      String description,
      int harga,
      int hargaModal,
      int stok,
      XFile? image,
    ) onSimpan;

    const EditFoodDialog({
      super.key,
      required this.food,
      required this.onSimpan,
    });

    @override
    State<EditFoodDialog> createState() => _EditFoodDialogState();
  }

  class _EditFoodDialogState extends State<EditFoodDialog> {
    late final namaController = TextEditingController(
      text: widget.food.namaMakanan,
    );

    late final descriptionController = TextEditingController(
      text: widget.food.description ?? '',
    );

    late final hargaController = TextEditingController(
      text: '${widget.food.hargaMakanan}',
    );
late final hargaModalController = TextEditingController(
  text: widget.food.capitalPrice?.toString() ?? '',
);

    late final stokController = TextEditingController(
      text: '${widget.food.stockMakanan}',
    );

    final ImagePicker _picker = ImagePicker();

    XFile? gambarTerpilih;
    bool isSaving = false;
    bool isPickingImage = false;

    @override
    void dispose() {
      namaController.dispose();
      descriptionController.dispose();
      hargaController.dispose();
      stokController.dispose();
      hargaModalController.dispose();
      super.dispose();
    }

    Future<void> pilihGambar() async {
      if (isPickingImage || isSaving) return;

      setState(() => isPickingImage = true);

      try {
        final gambar = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        );

        if (!mounted) return;

        if (gambar != null) {
          setState(() => gambarTerpilih = gambar);
        }
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih gambar: $e')),
        );
      } finally {
        if (mounted) {
          setState(() => isPickingImage = false);
        }
      }
    }

    Future<void> simpanProduk() async {
      final nama = namaController.text.trim();
      final description = descriptionController.text.trim();
      final harga = int.tryParse(hargaController.text);
      final stok = int.tryParse(stokController.text);
      final hargaModal = int.tryParse(hargaModalController.text);

      if (nama.isEmpty ||
          description.isEmpty ||
          harga == null ||hargaModal == null ||
hargaModal < 0 ||
          stok == null ||
          harga <= 0 ||
          stok < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Periksa kembali semua input produk!'),
          ),
        );
        return;
      }

      setState(() => isSaving = true);

      try {
        await widget.onSimpan(
            nama,
            description,
            harga,
            hargaModal,
            stok,
            gambarTerpilih,
          );

        if (mounted) Navigator.pop(context);
      } on ApiException catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.detailMessage)),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah produk: $e')),
        );
      } finally {
        if (mounted) {
          setState(() => isSaving = false);
        }
      }
    }

    @override
    Widget build(BuildContext context) {
      final screenWidth = MediaQuery.of(context).size.width;
      final dialogWidth = (screenWidth - 48).clamp(0.0, 420.0);

      return AlertDialog(
        constraints: const BoxConstraints(
          maxWidth: 420,
          maxHeight: 600,
        ),
        title: Text(
          'Edit Produk',
          style: TextStyle(
            color: context.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: context.cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        content: SizedBox(
          width: dialogWidth,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: isPickingImage || isSaving
                      ? null
                      : pilihGambar,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    isPickingImage ? 'Memuat gambar...' : 'Ganti Gambar',
                  ),
                ),

                if (isPickingImage) ...[
                  const SizedBox(height: 12),
                  const CircularProgressIndicator(),
                ],

                if (gambarTerpilih != null) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: SizedBox(
                      width: 220,
                      height: 140,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: FutureBuilder<Uint8List>(
                          future: gambarTerpilih!.readAsBytes(),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              return Image.memory(
                                snapshot.data!,
                                fit: BoxFit.cover,
                              );
                            }

                            if (snapshot.hasError) {
                              return const Center(
                                child: Text('Gagal menampilkan gambar'),
                              );
                            }

                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: isSaving
                        ? null
                        : () => setState(() => gambarTerpilih = null),
                    child: const Text('Batalkan gambar baru'),
                  ),
                ],

                const SizedBox(height: 12),

                TextField(
                  controller: namaController,
                  enabled: !isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Nama Produk',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: descriptionController,
                  enabled: !isSaving,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: hargaController,
                  enabled: !isSaving,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                ),
                  const SizedBox(height: 12),

                TextField(
                  controller: hargaModalController,
                  enabled: !isSaving,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga Modal',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: stokController,
                  enabled: !isSaving,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stok',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actions: [
          TextButton(
            onPressed: isSaving
                ? null
                : () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.red),
            ),
          ),
          ElevatedButton(
            onPressed: isSaving ? null : simpanProduk,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mustard,
              foregroundColor: AppColors.brown,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
            ),
            child: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Simpan'),
          ),
        ],
      );
    }
  }
