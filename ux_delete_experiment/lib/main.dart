// Studi A/B: Dialog Konfirmasi (A) vs SnackBar Urungkan (B) untuk aksi hapus.
// Cara pakai: ganti seluruh isi lib/main.dart pada proyek Flutter dengan file ini.
// Tidak butuh package tambahan.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Studi Hapus',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        home: const SetupPage(),
      );
}

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

class Item {
  final String title;
  final String status; // Selesai / Berjalan / Tertunda
  Item(this.title, this.status);
}

// Dua daftar setara (masing-masing 5 Selesai, 5 Berjalan, 5 Tertunda).
List<Item> daftar1() => [
      Item('Beli buku statistik', 'Tertunda'),
      Item('Kerjakan laporan praktikum', 'Selesai'),
      Item('Fotokopi KRS', 'Berjalan'),
      Item('Bayar UKT', 'Selesai'),
      Item('Kirim email ke dosen PA', 'Tertunda'),
      Item('Ikut rapat himpunan', 'Selesai'),
      Item('Cetak poster seminar', 'Berjalan'),
      Item('Belajar untuk kuis', 'Berjalan'),
      Item('Daftar lomba', 'Tertunda'),
      Item('Kembalikan buku perpustakaan', 'Selesai'),
      Item('Revisi proposal', 'Berjalan'),
      Item('Isi kuesioner survei', 'Selesai'),
      Item('Servis laptop', 'Tertunda'),
      Item('Unggah tugas', 'Berjalan'),
      Item('Pesan tiket pulang', 'Tertunda'),
    ];

List<Item> daftar2() => [
      Item('Cetak modul kuliah', 'Berjalan'),
      Item('Setor hafalan UKM', 'Selesai'),
      Item('Beli paket data', 'Tertunda'),
      Item('Kerjakan PR algoritma', 'Selesai'),
      Item('Foto KTM untuk beasiswa', 'Tertunda'),
      Item('Latihan presentasi', 'Berjalan'),
      Item('Isi presensi daring', 'Selesai'),
      Item('Pinjam proyektor', 'Tertunda'),
      Item('Rapikan catatan kuliah', 'Berjalan'),
      Item('Bayar iuran kos', 'Selesai'),
      Item('Ambil jaket almamater', 'Tertunda'),
      Item('Susun jadwal belajar', 'Berjalan'),
      Item('Cuci seragam praktikum', 'Selesai'),
      Item('Cari referensi jurnal', 'Berjalan'),
      Item('Tukar buku di toko', 'Tertunda'),
    ];

// ---------------------------------------------------------------------------
// Halaman 1: setup (diisi peneliti)
// ---------------------------------------------------------------------------

class SetupPage extends StatefulWidget {
  const SetupPage({super.key});

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  final _id = TextEditingController();
  String _variant = 'A';
  int _list = 1;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _id.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Setup (diisi peneliti)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _id,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Kode responden (mis. R01)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Varian'),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'A', label: Text('A: Dialog')),
              ButtonSegment(value: 'B', label: Text('B: SnackBar')),
            ],
            selected: {_variant},
            onSelectionChanged: (s) => setState(() => _variant = s.first),
          ),
          const SizedBox(height: 20),
          const Text('Daftar item'),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('Daftar 1')),
              ButtonSegment(value: 2, label: Text('Daftar 2')),
            ],
            selected: {_list},
            onSelectionChanged: (s) => setState(() => _list = s.first),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: ready
                ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TaskPage(
                          id: _id.text.trim(),
                          variant: _variant,
                          listNo: _list,
                        ),
                      ),
                    )
                : null,
            child: const Text('Lanjut ke instruksi'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Halaman 2: tugas (dikerjakan responden)
// ---------------------------------------------------------------------------

class TaskPage extends StatefulWidget {
  final String id;
  final String variant;
  final int listNo;
  const TaskPage({
    super.key,
    required this.id,
    required this.variant,
    required this.listNo,
  });

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  late final List<Item> _original;
  late final List<Item> _items;
  final _sw = Stopwatch();
  final List<String> _events = [];
  bool _started = false;
  int _undo = 0;
  int _cancel = 0;
  int _deleteTaps = 0;

  @override
  void initState() {
    super.initState();
    final src = widget.listNo == 1 ? daftar1() : daftar2();
    _original = List.of(src);
    _items = List.of(src);
  }

  void _log(String ev, Item it) {
    _events.add(
      '${_sw.elapsedMilliseconds},${widget.id},${widget.variant},$ev,"${it.title}",${it.status}',
    );
  }

  // ---- Varian A: dialog konfirmasi ----
  Future<void> _deleteWithDialog(Item it) async {
    _deleteTaps++;
    _log('tap_hapus', it);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus item ini?'),
        content: Text(it.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (ok == true) {
      setState(() => _items.remove(it));
      _log('hapus', it);
    } else {
      _cancel++;
      _log('batal', it);
    }
  }

  // ---- Varian B: SnackBar Urungkan ----
  void _deleteWithUndo(Item it) {
    _deleteTaps++;
    _log('tap_hapus', it);
    final idx = _items.indexOf(it);
    setState(() => _items.removeAt(idx));
    _log('hapus', it);

    final m = ScaffoldMessenger.of(context);
    m.clearSnackBars();
    m.showSnackBar(
      SnackBar(
        content: Text('"${it.title}" dihapus'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'URUNGKAN',
          onPressed: () {
            final pos = idx > _items.length ? _items.length : idx;
            setState(() => _items.insert(pos, it));
            _undo++;
            _log('urungkan', it);
          },
        ),
      ),
    );
  }

  void _start() {
    setState(() => _started = true);
    _sw.start();
  }

  void _finish() {
    _sw.stop();
    ScaffoldMessenger.of(context).clearSnackBars();

    final deleted = _original.where((e) => !_items.contains(e)).toList();
    final wrongFinal = deleted.where((e) => e.status != 'Selesai').length;
    final missed = _items.where((e) => e.status == 'Selesai').length;
    final seconds = (_sw.elapsedMilliseconds / 1000).toStringAsFixed(1);

    const header =
        'responden,varian,daftar,waktu_detik,tap_hapus,terhapus_total,salah_hapus_akhir,target_terlewat,jumlah_urungkan,jumlah_batal';
    final row =
        '${widget.id},${widget.variant},${widget.listNo},$seconds,$_deleteTaps,${deleted.length},$wrongFinal,$missed,$_undo,$_cancel';
    const evHeader = 'ms,responden,varian,event,item,status';

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPage(
          summary: '$header\n$row',
          log: '$evHeader\n${_events.join('\n')}',
        ),
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Selesai':
        return Colors.green.shade100;
      case 'Berjalan':
        return Colors.blue.shade100;
      default:
        return Colors.orange.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      return Scaffold(
        appBar: AppBar(title: const Text('Instruksi')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tugas Anda',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Hapus semua item yang berstatus "Selesai" (ada 5 item). '
                'Jangan menghapus item dengan status lain.\n\n'
                'Kerjakan secepat dan seteliti mungkin. '
                'Jika sudah merasa selesai, tekan tombol "Saya sudah selesai" di bagian bawah.\n\n'
                'Waktu mulai dihitung setelah Anda menekan tombol Mulai.',
                style: TextStyle(fontSize: 16),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _start,
                  child: const Text('Mulai'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Tugas')),
      body: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (_, i) {
          final it = _items[i];
          return ListTile(
            title: Text(it.title),
            subtitle: Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(it.status),
                backgroundColor: _statusColor(it.status),
                visualDensity: VisualDensity.compact,
              ),
            ),
            trailing: IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => widget.variant == 'A'
                  ? _deleteWithDialog(it)
                  : _deleteWithUndo(it),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            onPressed: _finish,
            child: const Text('Saya sudah selesai'),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Halaman 3: hasil (untuk peneliti)
// ---------------------------------------------------------------------------

class ResultPage extends StatelessWidget {
  final String summary;
  final String log;
  const ResultPage({super.key, required this.summary, required this.log});

  void _copy(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil (peneliti)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Ringkasan (1 baris per sesi)',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          SelectableText(summary,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _copy(context, summary, 'Ringkasan'),
            child: const Text('Salin ringkasan'),
          ),
          const SizedBox(height: 20),
          const Text('Log kejadian',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          SelectableText(log,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _copy(context, log, 'Log'),
            child: const Text('Salin log'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text('Sesi berikutnya'),
          ),
        ],
      ),
    );
  }
}