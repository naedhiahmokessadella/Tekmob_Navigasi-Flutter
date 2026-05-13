import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

void main() {
  runApp(const ReminderTugasApp());
}

// MODEL
enum Prioritas { rendah, sedang, tinggi }
enum StatusTugas { belumSelesai, selesai }

class Tugas {
  final String id;
  String judul;
  String deskripsi;
  DateTime? deadline;
  Prioritas prioritas;
  StatusTugas status;

  Tugas({
    required this.id,
    required this.judul,
    required this.deskripsi,
    this.deadline,
    required this.prioritas,
    this.status = StatusTugas.belumSelesai,
  });
}

// APP
class ReminderTugasApp extends StatelessWidget {
  const ReminderTugasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reminder Tugas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: const Color(0xFFF5ECE3),
          foregroundColor: Color(0xFF5C4033),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5ECE3),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: Color(0xFF2563EB), width: 1.5),
          ),
          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// STATE MANAGER

class TugasProvider extends InheritedWidget {
  final List<Tugas> daftarTugas;
  final void Function(Tugas) tambah;
  final void Function(String, Tugas) update;
  final void Function(String) hapus;
  final void Function(String) toggleStatus;

  const TugasProvider({
    super.key,
    required this.daftarTugas,
    required this.tambah,
    required this.update,
    required this.hapus,
    required this.toggleStatus,
    required super.child,
  });

  static TugasProvider of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TugasProvider>()!;

  @override
  bool updateShouldNotify(TugasProvider old) =>
      daftarTugas != old.daftarTugas;
}

class TugasManager extends StatefulWidget {
  const TugasManager({super.key});

  @override
  State<TugasManager> createState() => _TugasManagerState();
}

class _TugasManagerState extends State<TugasManager> {
  final List<Tugas> _daftarTugas = [
    Tugas(
      id: '1',
      judul: 'Tugas Pemrograman Flutter',
      deskripsi:
          'Membuat aplikasi Reminder Tugas menggunakan Flutter. Buat meliputi 3 halaman yaitu daftar tugas, tambah tugas, detail tugas.',
      deadline: DateTime(2024, 5, 25, 23, 59),
      prioritas: Prioritas.tinggi,
      status: StatusTugas.belumSelesai,
    ),
    Tugas(
      id: '2',
      judul: 'Tugas Bahasa Indonesia',
      deskripsi: 'Membuat kalimat efektif dan tidak efektif.',
      deadline: DateTime(2024, 5, 20, 23, 59),
      prioritas: Prioritas.sedang,
      status: StatusTugas.selesai,
    ),
    Tugas(
      id: '3',
      judul: 'Tugas Jaringan Komputer',
      deskripsi: 'Membuat simulasi menggunakan Cisco Packet Tracer.',
      deadline: DateTime(2024, 5, 30, 23, 59),
      prioritas: Prioritas.rendah,
      status: StatusTugas.belumSelesai,
    ),
    Tugas(
      id: '4',
      judul: 'Tugas KSI',
      deskripsi: 'Mengecek IP address menggunakan DVWA.',
      deadline: DateTime(2024, 5, 18, 23, 59),
      prioritas: Prioritas.sedang,
      status: StatusTugas.selesai,
    ),
  ];

  void _tambah(Tugas t) => setState(() => _daftarTugas.add(t));

  void _update(String id, Tugas updated) {
    setState(() {
      final i = _daftarTugas.indexWhere((t) => t.id == id);
      if (i != -1) _daftarTugas[i] = updated;
    });
  }

  void _hapus(String id) =>
      setState(() => _daftarTugas.removeWhere((t) => t.id == id));

  void _toggleStatus(String id) {
    setState(() {
      final t = _daftarTugas.firstWhere((t) => t.id == id);
      t.status = t.status == StatusTugas.selesai
          ? StatusTugas.belumSelesai
          : StatusTugas.selesai;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TugasProvider(
      daftarTugas: _daftarTugas,
      tambah: _tambah,
      update: _update,
      hapus: _hapus,
      toggleStatus: _toggleStatus,
      child: const HomeScreen(),
    );
  }
}

// HOME
enum FilterTab { semua, belumSelesai, selesai }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FilterTab _filter = FilterTab.semua;
  bool _searchActive = false;
  String _query = '';

  // Dummy state for demo
  final List<Tugas> _daftarTugas = [
    Tugas(
      id: '1',
      judul: 'Tugas Pemrograman Flutter',
      deskripsi:
          'Membuat aplikasi Reminder Tugas menggunakan Flutter. Buat meliputi 3 halaman yaitu daftar tugas, tambah tugas, detail tugas.',
      deadline: DateTime(2024, 5, 25, 23, 59),
      prioritas: Prioritas.tinggi,
      status: StatusTugas.belumSelesai,
    ),
    Tugas(
      id: '2',
      judul: 'Tugas Bahasa Indonesia',
      deskripsi: 'Membuat kalimat efektif dan tidak efektif.',
      deadline: DateTime(2024, 5, 20, 23, 59),
      prioritas: Prioritas.sedang,
      status: StatusTugas.selesai,
    ),
    Tugas(
      id: '3',
      judul: 'Tugas Jaringan Komputer',
      deskripsi: 'Membuat simulasi menggunakan Cisco Packet Tracer.',
      deadline: DateTime(2024, 5, 30, 23, 59),
      prioritas: Prioritas.rendah,
      status: StatusTugas.belumSelesai,
    ),
    Tugas(
      id: '4',
      judul: 'Tugas KSI',
      deskripsi: 'Mengecek IP address menggunakan DVWA.',
      deadline: DateTime(2024, 5, 18, 23, 59),
      prioritas: Prioritas.sedang,
      status: StatusTugas.selesai,
    ),
  ];

  List<Tugas> get _filtered {
    var list = _daftarTugas;
    if (_filter == FilterTab.belumSelesai) {
      list = list.where((t) => t.status == StatusTugas.belumSelesai).toList();
    } else if (_filter == FilterTab.selesai) {
      list = list.where((t) => t.status == StatusTugas.selesai).toList();
    }
    if (_query.isNotEmpty) {
      list = list
          .where((t) =>
              t.judul.toLowerCase().contains(_query.toLowerCase()) ||
              t.deskripsi.toLowerCase().contains(_query.toLowerCase()))
          .toList();
    }
    return list;
  }

  void _toggleStatus(String id) {
    setState(() {
      final t = _daftarTugas.firstWhere((t) => t.id == id);
      t.status = t.status == StatusTugas.selesai
          ? StatusTugas.belumSelesai
          : StatusTugas.selesai;
    });
  }

  void _hapus(String id) {
    setState(() => _daftarTugas.removeWhere((t) => t.id == id));
  }

  void _tambah(Tugas t) {
    setState(() => _daftarTugas.add(t));
  }

  void _update(String id, Tugas updated) {
    setState(() {
      final i = _daftarTugas.indexWhere((t) => t.id == id);
      if (i != -1) _daftarTugas[i] = updated;
    });
  }

  Future<void> _bukaDetailTugas(Tugas tugas) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailTugasScreen(
          tugas: tugas,
          onToggleStatus: (id) => _toggleStatus(id),
          onHapus: (id) => _hapus(id),
          onUpdate: (id, updated) => _update(id, updated),
        ),
      ),
    );
    if (result != null && result['deleted'] == true) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final selesai = _daftarTugas.where((t) => t.status == StatusTugas.selesai).length;
    final total = _daftarTugas.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5ECE3),
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () {},
        ),
        title: _searchActive
            ? TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Cari tugas...',
                  border: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (v) => setState(() => _query = v),
              )
            : const Text('Reminder Tugas'),
        actions: [
          IconButton(
            icon: Icon(_searchActive ? Icons.close : Icons.search_rounded),
            onPressed: () => setState(() {
              _searchActive = !_searchActive;
              if (!_searchActive) _query = '';
            }),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting
          Container(
            color: Colors.white,
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Halo, Mahasiswa!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const Text('', style: TextStyle(fontSize: 20)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Jangan lupa selesaikan tugas hari ini yaa!',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          // Filter Tabs
          Container(
            color: Colors.white,
            padding:
                const EdgeInsets.only(left: 16, right: 16, bottom: 14),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Semua',
                  active: _filter == FilterTab.semua,
                  onTap: () => setState(() => _filter = FilterTab.semua),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Belum Selesai',
                  active: _filter == FilterTab.belumSelesai,
                  onTap: () =>
                      setState(() => _filter = FilterTab.belumSelesai),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Selesai',
                  active: _filter == FilterTab.selesai,
                  onTap: () => setState(() => _filter = FilterTab.selesai),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Task List
          Expanded(
            child: _filtered.isEmpty
                ? _EmptyState(filter: _filter)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final tugas = _filtered[i];
                      return _TugasCard(
                        tugas: tugas,
                        onTap: () => _bukaDetailTugas(tugas),
                        onToggle: () => _toggleStatus(tugas.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TambahTugasScreen(
                onSimpan: _tambah,
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFF8B5E3C),
        foregroundColor: Colors.white,
        elevation: 3,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}

// WIDGETS

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF8B5E3C) : const Color(0xFFF1E6D8),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : const Color(0xFF8B5E3C),
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _TugasCard extends StatelessWidget {
  final Tugas tugas;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const _TugasCard({
    required this.tugas,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final selesai = tugas.status == StatusTugas.selesai;
    final prioritasColor = _prioritasColor(tugas.prioritas);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left accent bar
            Container(
              width: 4,
              height: 80,
              decoration: BoxDecoration(
                color: selesai
                    ? const Color(0xFF22C55E)
                    : prioritasColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
            // Checkbox
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: selesai
                        ? const Color(0xFF22C55E)
                        : Colors.transparent,
                    border: Border.all(
                      color: selesai
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFCBD5E1),
                      width: 2,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: selesai
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 14)
                      : null,
                ),
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tugas.judul,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: selesai
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF1E293B),
                        decoration: selesai
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tugas.deskripsi,
                      style: TextStyle(
                        fontSize: 12,
                        color: selesai
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    if (tugas.deadline != null)
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 11,
                            color: _deadlineColor(tugas),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDeadline(tugas.deadline!),
                            style: TextStyle(
                              fontSize: 11,
                              color: _deadlineColor(tugas),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            // Arrow
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right_rounded,
                  color: Color(0xFFCBD5E1), size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Color _deadlineColor(Tugas t) {
    if (t.status == StatusTugas.selesai) return const Color(0xFFCBD5E1);
    if (t.deadline == null) return const Color(0xFF64748B);
    final diff = t.deadline!.difference(DateTime.now()).inDays;
    if (diff < 0) return const Color(0xFFEF4444);
    if (diff <= 2) return const Color(0xFFF59E0B);
    return const Color(0xFF64748B);
  }
}

class _EmptyState extends StatelessWidget {
  final FilterTab filter;
  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFF3E5D8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.assignment_outlined,
                size: 40, color: Color(0xFF2563EB)),
          ),
          const SizedBox(height: 16),
          Text(
            filter == FilterTab.selesai
                ? 'Belum ada tugas selesai'
                : filter == FilterTab.belumSelesai
                    ? 'Semua tugas sudah selesai!!'
                    : 'Belum ada tugas',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap tombol + untuk menambah tugas baru',
            style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }
}

// TAMBAH TUGAS
class TambahTugasScreen extends StatefulWidget {
  final void Function(Tugas) onSimpan;
  final Tugas? tugasEdit; // null = tambah baru, non-null = edit

  const TambahTugasScreen({
    super.key,
    required this.onSimpan,
    this.tugasEdit,
  });

  @override
  State<TambahTugasScreen> createState() => _TambahTugasScreenState();
}

class _TambahTugasScreenState extends State<TambahTugasScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulCtrl;
  late final TextEditingController _deskripsiCtrl;
  DateTime? _deadline;
  Prioritas? _prioritas;

  bool get isEdit => widget.tugasEdit != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tugasEdit;
    _judulCtrl = TextEditingController(text: t?.judul ?? '');
    _deskripsiCtrl = TextEditingController(text: t?.deskripsi ?? '');
    _deadline = t?.deadline;
    _prioritas = t?.prioritas;
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF2563EB),
          ),
        ),
        child: child!,
      ),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _deadline?.hour ?? 23,
        minute: _deadline?.minute ?? 59,
      ),
    );
    if (time == null) return;

    setState(() {
      _deadline =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    if (_prioritas == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih prioritas terlebih dahulu')),
      );
      return;
    }
    final tugas = Tugas(
      id: isEdit
          ? widget.tugasEdit!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      judul: _judulCtrl.text.trim(),
      deskripsi: _deskripsiCtrl.text.trim(),
      deadline: _deadline,
      prioritas: _prioritas!,
      status: isEdit ? widget.tugasEdit!.status : StatusTugas.belumSelesai,
    );
    widget.onSimpan(tugas);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Tugas' : 'Tambah Tugas'),
        leading: const BackButton(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Label('Judul Tugas'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _judulCtrl,
                decoration:
                    const InputDecoration(hintText: 'Masukkan judul tugas'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),
              _Label('Deskripsi'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _deskripsiCtrl,
                decoration: const InputDecoration(
                    hintText: 'Masukkan deskripsi tugas'),
                maxLines: 5,
                textInputAction: TextInputAction.newline,
              ),
              const SizedBox(height: 20),
              _Label('Deadline'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pilihDeadline,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _deadline != null
                              ? _formatDeadline(_deadline!)
                              : 'Pilih tanggal & waktu',
                          style: TextStyle(
                            color: _deadline != null
                                ? const Color(0xFF1E293B)
                                : const Color(0xFF94A3B8),
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Icon(Icons.calendar_month_outlined,
                          color: Color(0xFF94A3B8), size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _Label('Prioritas'),
              const SizedBox(height: 8),
              _PrioritasDropdown(
                value: _prioritas,
                onChanged: (v) => setState(() => _prioritas = v),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _simpan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5E3C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isEdit ? 'Simpan Perubahan' : 'Simpan Tugas',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 14,
        color: Color(0xFF1E293B),
      ),
    );
  }
}

class _PrioritasDropdown extends StatelessWidget {
  final Prioritas? value;
  final ValueChanged<Prioritas?> onChanged;

  const _PrioritasDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Prioritas>(
          isExpanded: true,
          value: value,
          hint: const Text(
            'Pilih prioritas',
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
          ),
          items: Prioritas.values.map((p) {
            return DropdownMenuItem(
              value: p,
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _prioritasColor(p),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _prioritasLabel(p),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// DETAIL TUGAS

class DetailTugasScreen extends StatefulWidget {
  final Tugas tugas;
  final void Function(String) onToggleStatus;
  final void Function(String) onHapus;
  final void Function(String, Tugas) onUpdate;

  const DetailTugasScreen({
    super.key,
    required this.tugas,
    required this.onToggleStatus,
    required this.onHapus,
    required this.onUpdate,
  });

  @override
  State<DetailTugasScreen> createState() => _DetailTugasScreenState();
}

class _DetailTugasScreenState extends State<DetailTugasScreen> {
  late Tugas _tugas;

  @override
  void initState() {
    super.initState();
    _tugas = widget.tugas;
  }

  void _toggle() {
    setState(() {
      _tugas.status = _tugas.status == StatusTugas.selesai
          ? StatusTugas.belumSelesai
          : StatusTugas.selesai;
    });
    widget.onToggleStatus(_tugas.id);
  }

  void _hapus() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Tugas',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
            'Yakin ingin menghapus tugas ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal',
                style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              widget.onHapus(_tugas.id);
              Navigator.pop(ctx);
              Navigator.pop(context, {'deleted': true});
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5E3C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TambahTugasScreen(
          tugasEdit: _tugas,
          onSimpan: (updated) {
            setState(() => _tugas = updated);
            widget.onUpdate(_tugas.id, updated);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selesai = _tugas.status == StatusTugas.selesai;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        leading: const BackButton(),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            onSelected: (v) {
              if (v == 'edit') _edit();
              if (v == 'hapus') _hapus();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 10),
                    Text('Edit Tugas'),
                  ])),
              const PopupMenuItem(
                  value: 'hapus',
                  child: Row(children: [
                    Icon(Icons.delete_outline, size: 18,
                        color: Color(0xFFEF4444)),
                    SizedBox(width: 10),
                    Text('Hapus Tugas',
                        style: TextStyle(color: Color(0xFFEF4444))),
                  ])),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E5D8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.description_outlined,
                        color: Color(0xFF2563EB), size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _tugas.judul,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: selesai
                                ? const Color(0xFFF0FDF4)
                                : const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selesai
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFFFBD38D),
                            ),
                          ),
                          child: Text(
                            selesai ? 'Selesai' : 'Belum Selesai',
                            style: TextStyle(
                              color: selesai
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFD97706),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Info Grid
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Deadline',
                    value: _tugas.deadline != null
                        ? _formatDeadline(_tugas.deadline!)
                        : 'Tidak ada deadline',
                    valueColor: _tugas.deadline != null
                        ? _deadlineColorFromDate(_tugas.deadline!, selesai)
                        : null,
                  ),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  _DetailRow(
                    icon: Icons.flag_outlined,
                    label: 'Prioritas',
                    value: _prioritasLabel(_tugas.prioritas),
                    valueColor: _prioritasColor(_tugas.prioritas),
                    valueBold: true,
                  ),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.notes_rounded,
                            color: Color(0xFF94A3B8), size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Deskripsi',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF94A3B8),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _tugas.deskripsi.isEmpty
                                    ? 'Tidak ada deskripsi'
                                    : _tugas.deskripsi,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF1E293B),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Status Toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        selesai ? 'Selesai' : 'Belum Selesai',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: selesai
                              ? const Color(0xFF16A34A)
                              : const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Switch.adaptive(
                    value: selesai,
                    onChanged: (_) => _toggle(),
                    activeColor: const Color(0xFF22C55E),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _hapus,
                    icon: const Icon(Icons.delete_outline,
                        color: Color(0xFFEF4444), size: 18),
                    label: const Text('Hapus Tugas'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _edit,
                    icon:
                        const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit Tugas'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5E3C),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBold;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF94A3B8), size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: valueColor ?? const Color(0xFF1E293B),
                  fontWeight:
                      valueBold ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// HELPERS

String _formatDeadline(DateTime dt) {
  const bulan = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  final jam = dt.hour.toString().padLeft(2, '0');
  final menit = dt.minute.toString().padLeft(2, '0');
  return '${dt.day} ${bulan[dt.month]} ${dt.year} $jam:$menit';
}

Color _prioritasColor(Prioritas p) {
  switch (p) {
    case Prioritas.tinggi:
      return const Color(0xFFEF4444);
    case Prioritas.sedang:
      return const Color(0xFFF59E0B);
    case Prioritas.rendah:
      return const Color(0xFF22C55E);
  }
}

String _prioritasLabel(Prioritas p) {
  switch (p) {
    case Prioritas.tinggi:
      return 'Tinggi';
    case Prioritas.sedang:
      return 'Sedang';
    case Prioritas.rendah:
      return 'Rendah';
  }
}

Color _deadlineColorFromDate(DateTime deadline, bool selesai) {
  if (selesai) return const Color(0xFF64748B);
  final diff = deadline.difference(DateTime.now()).inDays;
  if (diff < 0) return const Color(0xFFEF4444);
  if (diff <= 2) return const Color(0xFFF59E0B);
  return const Color(0xFF64748B);
}