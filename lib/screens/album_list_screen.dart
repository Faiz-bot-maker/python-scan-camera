import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:scan_camera/models/album.dart';
import 'package:scan_camera/repository/album_repository.dart';

class AlbumListScreen extends StatefulWidget {
  const AlbumListScreen({super.key});

  @override
  State<AlbumListScreen> createState() => _AlbumListScreenState();
}

class _AlbumListScreenState extends State<AlbumListScreen> {
  List<Album> _albums = const [];
  bool _loading = true;
  final DateFormat _dateFormat = DateFormat('d MMM yyyy • HH:mm');

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  void _loadAlbums() {
    final data = AlbumRepository.instance.all();
    setState(() {
      _albums = List<Album>.from(data);
      _loading = false;
    });
  }

  Future<void> _refreshAlbums() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _loadAlbums();
  }

  Future<void> _confirmClear() async {
    if (_albums.isEmpty) return;

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text("Hapus Semua Album"),
            content: const Text("Semua album akan terhapus. Lanjutkan?"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Batal")),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Hapus")),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    setState(() => _loading = true);
    await AlbumRepository.instance.clear();
    _loadAlbums();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Semua album dihapus")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      appBar: AppBar(
        title: const Text(
          "Daftar Album",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _albums.isEmpty ? null : _confirmClear,
            icon: const Icon(Icons.delete_sweep_rounded),
          )
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshAlbums,
              child: _albums.isEmpty
                  ? _emptyState()
                  : Padding(
                      padding: const EdgeInsets.all(12),
                      child: GridView.builder(
                        itemCount: _albums.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.78,
                        ),
                        itemBuilder: (_, i) {
                          final album = _albums[i];
                          return _AlbumGridItem(
                            album: album,
                            dateFormat: _dateFormat,
                            onDelete: () async {
                              await AlbumRepository.instance.remove(album);
                              _loadAlbums();
                            },
                          );
                        },
                      ),
                    ),
            ),
    );
  }

  Widget _emptyState() {
    return ListView(
      padding: const EdgeInsets.only(top: 120),
      children: [
        Icon(Icons.photo_album_outlined, size: 90, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            "Belum ada album",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _AlbumGridItem extends StatefulWidget {
  final Album album;
  final DateFormat dateFormat;
  final VoidCallback onDelete;

  const _AlbumGridItem({
    required this.album,
    required this.dateFormat,
    required this.onDelete,
  });

  @override
  State<_AlbumGridItem> createState() => _AlbumGridItemState();
}

class _AlbumGridItemState extends State<_AlbumGridItem> {
  bool showDescription = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => showDescription = !showDescription),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                    child: widget.album.imageBytes == null
                        ? Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image_not_supported_outlined, size: 45),
                          )
                        : ImageFiltered(
                            imageFilter: ImageFilter.blur(
                              sigmaX: showDescription ? 5 : 0,
                              sigmaY: showDescription ? 5 : 0,
                            ),
                            child: Image.memory(
                              widget.album.imageBytes!,
                              fit: BoxFit.contain,    // gambar tidak ter-crop
                              width: double.infinity,
                            ),
                          ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.album.judul,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              title: const Text("Hapus Album"),
                              content: Text('Hapus album "${widget.album.judul}"?'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text("Batal")),
                                FilledButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text("Hapus")),
                              ],
                            ),
                          );

                          if (ok == true) widget.onDelete();
                        },
                        child: Icon(Icons.delete_outline,
                            size: 20, color: Colors.red.shade400),
                      ),
                    ],
                  ),
                )
              ],
            ),

            if (showDescription)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    widget.album.catatan?.isEmpty == true
                        ? "Tidak ada deskripsi"
                        : widget.album.catatan!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      height: 1.3,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}
