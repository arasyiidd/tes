import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OurStoryApp());
}

class AppColors {
  static const bgCream = Color(0xFFFDFBF7);
  static const surface = Color(0xFFFFFFFF);
  static const rose = Color(0xFFD96B52);
  static const roseDark = Color(0xFFC25A42);
  static const blush = Color(0xFFFBF0EC);
  static const sage = Color(0xFF5E8B6A);
  static const sageSoft = Color(0xFFEAF4EC);
  static const charcoal = Color(0xFF2D2A26);
  static const muted = Color(0xFF7D746D);
  static const border = Color(0xFFEFE7DF);
  static const inputFill = Color(0xFFFAF6F1);
}

const kCategories = ['Semua', 'Kuliner', 'Date Night', 'Travel', 'Aktivitas', 'Belanja'];
const kMoods = ['😊 Senang', '🥰 Romantis', '🍔 Kenyang', '✨ Seru', '🥹 Haru'];

String formatDateIndo(DateTime? d) {
  if (d == null) return 'Fleksibel';
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

class WishComment {
  final String id;
  final String author;
  final String text;
  WishComment({required this.id, required this.author, required this.text});
}

class WishItem {
  final String id;
  final String title;
  final String category;
  final DateTime? targetDate;
  final String location;
  final String notes;
  final String createdBy;
  bool isCompleted;
  DateTime? completedAt;
  String? photoPath;
  String photoCaption;
  String diaryEntry;
  String mood;
  final List<WishComment> comments;

  WishItem({
    required this.id,
    required this.title,
    required this.category,
    this.targetDate,
    this.location = '',
    this.notes = '',
    required this.createdBy,
    this.isCompleted = false,
    this.completedAt,
    this.photoPath,
    this.photoCaption = '',
    this.diaryEntry = '',
    this.mood = '',
    List<WishComment>? comments,
  }) : comments = comments ?? [];
}

class AppStore extends ChangeNotifier {
  bool isEntered = false;
  String partnerA = 'Kamu';
  String partnerB = 'Pasangan';
  String activeUser = 'Kamu';
  String inviteCode = 'LUV842';
  DateTime anniversaryDate = DateTime(2025, 12, 12);

  final List<WishItem> wishes = [
    WishItem(
      id: 'w-1',
      title: 'Makan Burger Bareng',
      category: 'Kuliner',
      targetDate: DateTime(2026, 12, 12),
      location: 'Blok M, Jakarta Selatan',
      notes: 'Cobain smash burger double cheese dan iced lemon tea bareng!',
      createdBy: 'Kamu',
    ),
    WishItem(
      id: 'w-2',
      title: 'Nonton Konser Akustik Malam Minggu',
      category: 'Date Night',
      targetDate: DateTime(2026, 12, 24),
      location: 'Senayan Park',
      notes: 'Cari kursi paling depan biar suasananya syahdu.',
      createdBy: 'Pasangan',
    ),
    WishItem(
      id: 'w-3',
      title: 'Road Trip Akhir Pekan ke Bandung',
      category: 'Travel',
      targetDate: DateTime(2027, 1, 10),
      location: 'Lembang & Braga',
      notes: 'Ngopi pagi di hutan pinus terus foto-foto sore di Braga.',
      createdBy: 'Kamu',
    ),
    WishItem(
      id: 'w-4',
      title: 'Piknik Sore & Es Kopi Susu',
      category: 'Aktivitas',
      targetDate: DateTime(2026, 11, 28),
      location: 'Taman Kota BSD',
      notes: 'Bawa tikar, croissant, dan kamera Polaroid.',
      createdBy: 'Pasangan',
      isCompleted: true,
      completedAt: DateTime(2026, 11, 28),
      photoCaption: 'Golden hour-nya cakep banget, croissant-nya ludes duluan!',
      diaryEntry: 'Akhirnya kesampaian juga piknik santai tanpa buru-buru sampai matahari terbenam.',
      mood: '🥰 Romantis',
      comments: [
        WishComment(id: 'c-1', author: 'Kamu', text: 'Next time bawa tikar lebih gede ya haha'),
        WishComment(id: 'c-2', author: 'Pasangan', text: 'Deal! Tapi kamu yang traktir croissant lagi 🥐'),
      ],
    ),
  ];

  int get daysTogether {
    final d = DateTime.now().difference(anniversaryDate).inDays;
    return d < 1 ? 1 : d;
  }

  void enter({String? a, String? b, String? code}) {
    if (a != null && a.trim().isNotEmpty) partnerA = a.trim();
    if (b != null && b.trim().isNotEmpty) partnerB = b.trim();
    if (code != null && code.trim().isNotEmpty) inviteCode = code.trim().toUpperCase();
    activeUser = partnerA;
    isEntered = true;
    notifyListeners();
  }

  void signOut() {
    isEntered = false;
    notifyListeners();
  }

  void switchUser(String name) {
    activeUser = name;
    notifyListeners();
  }

  void addWish({
    required String title,
    required String category,
    DateTime? targetDate,
    String location = '',
    String notes = '',
  }) {
    wishes.insert(
      0,
      WishItem(
        id: 'w-${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        category: category,
        targetDate: targetDate,
        location: location.trim(),
        notes: notes.trim(),
        createdBy: activeUser,
      ),
    );
    notifyListeners();
  }

  void deleteWish(String id) {
    wishes.removeWhere((w) => w.id == id);
    notifyListeners();
  }

  void markAchieved({
    required String id,
    required DateTime completedAt,
    required String caption,
    required String diaryEntry,
    required String mood,
    String? photoPath,
  }) {
    final idx = wishes.indexWhere((w) => w.id == id);
    if (idx == -1) return;
    final w = wishes[idx];
    w.isCompleted = true;
    w.completedAt = completedAt;
    w.photoPath = photoPath ?? w.photoPath;
    w.photoCaption = caption.trim().isNotEmpty ? caption.trim() : w.title;
    w.diaryEntry = diaryEntry.trim().isNotEmpty ? diaryEntry.trim() : 'Momen seru yang akhirnya terwujud bareng!';
    w.mood = mood;
    notifyListeners();
  }

  void addComment(String wishId, String text) {
    if (text.trim().isEmpty) return;
    final idx = wishes.indexWhere((w) => w.id == wishId);
    if (idx == -1) return;
    wishes[idx].comments.add(
          WishComment(
            id: 'c-${DateTime.now().millisecondsSinceEpoch}',
            author: activeUser,
            text: text.trim(),
          ),
        );
    notifyListeners();
  }

  static String randomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random();
    return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
  }
}

final store = AppStore();

class OurStoryApp extends StatelessWidget {
  const OurStoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OurStory',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bgCream,
        colorScheme: const ColorScheme.light(
          primary: AppColors.rose,
          secondary: AppColors.sage,
          surface: AppColors.surface,
          onPrimary: Colors.white,
          onSurface: AppColors.charcoal,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.rose, width: 1.5),
          ),
        ),
      ),
      home: ListenableBuilder(
        listenable: store,
        builder: (_, __) => store.isEntered ? const MainShell() : const PairingScreen(),
      ),
    );
  }
}

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  final _aCtrl = TextEditingController(text: 'Kamu');
  final _bCtrl = TextEditingController(text: 'Pasangan');
  final _codeCtrl = TextEditingController();
  bool _joining = false;

  @override
  void dispose() {
    _aCtrl.dispose();
    _bCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.blush,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.favorite_rounded, color: AppColors.rose, size: 36),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'OurStory',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'serif', fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Wishlist & Photo Diary privat khusus berdua',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 26),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Buat Ruang')),
                        ButtonSegment(value: true, label: Text('Gabung Kode')),
                      ],
                      selected: {_joining},
                      onSelectionChanged: (v) => setState(() => _joining = v.first),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _aCtrl,
                      decoration: const InputDecoration(labelText: 'Nama Panggilanmu'),
                    ),
                    const SizedBox(height: 12),
                    if (!_joining)
                      TextField(
                        controller: _bCtrl,
                        decoration: const InputDecoration(labelText: 'Nama Pasanganmu'),
                      )
                    else
                      TextField(
                        controller: _codeCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(labelText: 'Kode Ruang 6 Karakter'),
                      ),
                    const SizedBox(height: 18),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.rose,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        final code = _joining
                            ? (_codeCtrl.text.trim().isEmpty ? 'LUV842' : _codeCtrl.text)
                            : AppStore.randomCode();
                        store.enter(a: _aCtrl.text, b: _bCtrl.text, code: code);
                      },
                      child: Text(
                        _joining ? 'Gabung ke Ruang' : 'Mulai Ruang Pasangan',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(onTab: (i) => setState(() => _tab = i)),
      WishlistTab(onOpenDiary: () => setState(() => _tab = 2)),
      const DiaryTab(),
      const ProfileTab(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_tab]),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.rose,
        foregroundColor: Colors.white,
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.bgCream,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          builder: (_) => const AddWishSheet(),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Wish', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.blush,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.rose),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline_rounded),
            selectedIcon: Icon(Icons.favorite_rounded, color: AppColors.rose),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories_rounded, color: AppColors.rose),
            label: 'Diary',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded, color: AppColors.rose),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  final ValueChanged<int> onTab;
  const HomeTab({super.key, required this.onTab});

  @override
  Widget build(BuildContext context) {
    final total = store.wishes.length;
    final completed = store.wishes.where((w) => w.isCompleted).toList();
    final planned = store.wishes.where((w) => !w.isCompleted).toList()
      ..sort((a, b) => (a.targetDate ?? DateTime(2099)).compareTo(b.targetDate ?? DateTime(2099)));
    final progress = total == 0 ? 0.0 : completed.length / total;
    final nextWish = planned.isNotEmpty ? planned.first : null;
    final latest = completed.isNotEmpty ? completed.first : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RUANG PASANGAN • #${store.inviteCode}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.muted),
                ),
                Text(
                  '${store.partnerA} & ${store.partnerB}',
                  style: const TextStyle(fontFamily: 'serif', fontSize: 25, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            GestureDetector(
              onTap: () => onTab(3),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.rose,
                child: Text(
                  store.partnerA.isNotEmpty ? store.partnerA[0].toUpperCase() : 'K',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.rose, AppColors.roseDark]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(50),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '✨ ${store.daysTogether} Hari Bersama',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}% Tercapai',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('Progres Wishlist Kita', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                '${completed.length} dari $total Keinginan',
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.white.withAlpha(65),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Wishlist Terdekat', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            TextButton(
              onPressed: () => onTab(1),
              child: const Text('Lihat semua', style: TextStyle(color: AppColors.rose, fontSize: 12)),
            ),
          ],
        ),
        if (nextWish != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(20)),
                      child: Text(nextWish.category,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.rose)),
                    ),
                    Text(formatDateIndo(nextWish.targetDate),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.rose)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(nextWish.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                if (nextWish.location.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('📍 ${nextWish.location}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
                if (nextWish.notes.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(nextWish.notes, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.charcoal,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: AppColors.bgCream,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                      ),
                      builder: (_) => AchieveWishSheet(wish: nextWish, onSaved: () => onTab(2)),
                    ),
                    icon: const Icon(Icons.camera_alt_outlined, size: 17),
                    label: const Text('Tandai Tercapai & Upload Foto', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
          )
        else
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Semua wishlist sudah tercapai! Tambah baru lewat + Wish.', textAlign: TextAlign.center),
            ),
          ),
        if (latest != null) ...[
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Kenangan Terbaru di Diary', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              TextButton(
                onPressed: () => onTab(2),
                child: const Text('Buka Diary', style: TextStyle(color: AppColors.rose, fontSize: 12)),
              ),
            ],
          ),
          InkWell(
            onTap: () => onTab(2),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: _buildLocalPhoto(latest.photoPath, width: 72, height: 72),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${formatDateIndo(latest.completedAt)} • ${latest.mood}',
                            style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        Text(latest.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        Text(latest.diaryEntry,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class WishlistTab extends StatefulWidget {
  final VoidCallback onOpenDiary;
  const WishlistTab({super.key, required this.onOpenDiary});

  @override
  State<WishlistTab> createState() => _WishlistTabState();
}

class _WishlistTabState extends State<WishlistTab> {
  String _status = 'all';
  String _cat = 'Semua';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final list = store.wishes.where((w) {
      final sOk = _status == 'all' || (_status == 'planned' && !w.isCompleted) || (_status == 'done' && w.isCompleted);
      final cOk = _cat == 'Semua' || w.category == _cat;
      final q = _query.trim().toLowerCase();
      final qOk = q.isEmpty || w.title.toLowerCase().contains(q) || w.location.toLowerCase().contains(q);
      return sOk && cOk && qOk;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        const Text('Wishlist Kita', style: TextStyle(fontFamily: 'serif', fontSize: 25, fontWeight: FontWeight.bold)),
        const Text('Daftar keinginan yang mau diwujudkan bareng', style: TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Cari wishlist atau tempat...'),
        ),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'all', label: Text('Semua')),
            ButtonSegment(value: 'planned', label: Text('Rencana')),
            ButtonSegment(value: 'done', label: Text('Tercapai')),
          ],
          selected: {_status},
          onSelectionChanged: (v) => setState(() => _status = v.first),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = kCategories[i];
              final sel = _cat == c;
              return ChoiceChip(
                label: Text(c, style: const TextStyle(fontSize: 12)),
                selected: sel,
                selectedColor: AppColors.rose,
                labelStyle: TextStyle(color: sel ? Colors.white : AppColors.charcoal, fontWeight: FontWeight.w600),
                onSelected: (_) => setState(() => _cat = c),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        ...list.map((w) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(20)),
                        child: Text(w.category,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.rose)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        w.isCompleted ? '✓ Tercapai' : formatDateIndo(w.targetDate),
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: w.isCompleted ? AppColors.sage : AppColors.muted),
                      ),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.muted),
                        onPressed: () => store.deleteWish(w.id),
                      ),
                    ],
                  ),
                  Text(w.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  if (w.location.isNotEmpty)
                    Text('📍 ${w.location}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  if (w.notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(w.notes, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ],
                  const Divider(height: 20, color: AppColors.border),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Oleh ${w.createdBy}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                      if (!w.isCompleted)
                        FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: AppColors.rose),
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: AppColors.bgCream,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                            ),
                            builder: (_) => AchieveWishSheet(wish: w, onSaved: widget.onOpenDiary),
                          ),
                          icon: const Icon(Icons.camera_alt_outlined, size: 15),
                          label: const Text('Tandai Tercapai', style: TextStyle(fontSize: 11)),
                        )
                      else
                        TextButton(
                          onPressed: widget.onOpenDiary,
                          child: const Text('Lihat di Diary', style: TextStyle(color: AppColors.sage, fontSize: 12)),
                        ),
                    ],
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class DiaryTab extends StatelessWidget {
  const DiaryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final memories = store.wishes.where((w) => w.isCompleted).toList()
      ..sort((a, b) => (b.completedAt ?? DateTime(2000)).compareTo(a.completedAt ?? DateTime(2000)));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        const Text('Diary Kenangan', style: TextStyle(fontFamily: 'serif', fontSize: 25, fontWeight: FontWeight.bold)),
        Text('${memories.length} momen tercapai bersama', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 16),
        ...memories.map((m) => _PolaroidCard(memory: m)),
      ],
    );
  }
}

class _PolaroidCard extends StatefulWidget {
  final WishItem memory;
  const _PolaroidCard({required this.memory});

  @override
  State<_PolaroidCard> createState() => _PolaroidCardState();
}

class _PolaroidCardState extends State<_PolaroidCard> {
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.memory;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => showDialog(
              context: context,
              barrierColor: Colors.black87,
              builder: (_) => Dialog(
                backgroundColor: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    InteractiveViewer(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: _buildLocalPhoto(m.photoPath, width: double.infinity, height: 320),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(m.photoCaption, style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ],
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: _buildLocalPhoto(m.photoPath, width: double.infinity, height: 200),
                      ),
                      if (m.mood.isNotEmpty)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                            child: Text(m.mood, style: const TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '"${m.photoCaption}"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'serif', fontStyle: FontStyle.italic, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('${formatDateIndo(m.completedAt)} • ${m.location}',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.sage)),
          Text(m.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(m.diaryEntry, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CATATAN BERDUA (${m.comments.length})',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.muted)),
                const SizedBox(height: 6),
                ...m.comments.map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('${c.author}: ${c.text}', style: const TextStyle(fontSize: 12)),
                    )),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentCtrl,
                        style: const TextStyle(fontSize: 12),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Balas sebagai ${store.activeUser}...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.rose),
                      onPressed: () {
                        store.addComment(m.id, _commentCtrl.text);
                        _commentCtrl.clear();
                      },
                      child: const Text('Kirim', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final done = store.wishes.where((w) => w.isCompleted).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        const Text('Ruang Pasangan', style: TextStyle(fontFamily: 'serif', fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text('${store.partnerA} & ${store.partnerB}',
                  style: const TextStyle(fontFamily: 'serif', fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Kode: ${store.inviteCode}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2)),
                  IconButton(
                    icon: const Icon(Icons.copy, color: AppColors.rose),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: store.inviteCode));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode disalin!')));
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: AppColors.charcoal),
                    onPressed: () => Share.share('Kode ruang OurStory kita: ${store.inviteCode}'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text('Total Wishlist: ${store.wishes.length}  •  Foto Kenangan: $done',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Ganti Peran Aktif', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: store.partnerA, label: Text(store.partnerA)),
                  ButtonSegment(value: store.partnerB, label: Text(store.partnerB)),
                ],
                selected: {store.activeUser},
                onSelectionChanged: (v) => store.switchUser(v.first),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(onPressed: store.signOut, child: const Text('Keluar dari Ruang')),
      ],
    );
  }
}

class AddWishSheet extends StatefulWidget {
  const AddWishSheet({super.key});

  @override
  State<AddWishSheet> createState() => _AddWishSheetState();
}

class _AddWishSheetState extends State<AddWishSheet> {
  final _title = TextEditingController();
  final _loc = TextEditingController();
  final _notes = TextEditingController();
  String _cat = 'Kuliner';
  DateTime _date = DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _title.dispose();
    _loc.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Tambah Wishlist Baru',
                style: TextStyle(fontFamily: 'serif', fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(controller: _title, decoration: const InputDecoration(labelText: 'Judul Keinginan *')),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _cat,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: kCategories.where((c) => c != 'Semua').map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _cat = v ?? 'Kuliner'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () async {
                final p = await showDatePicker(
                    context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2035));
                if (p != null) setState(() => _date = p);
              },
              child: Text('Target Tanggal: ${formatDateIndo(_date)}'),
            ),
            const SizedBox(height: 10),
            TextField(controller: _loc, decoration: const InputDecoration(labelText: 'Lokasi (Opsional)')),
            const SizedBox(height: 10),
            TextField(controller: _notes, maxLines: 2, decoration: const InputDecoration(labelText: 'Catatan')),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.rose),
              onPressed: () {
                if (_title.text.trim().isEmpty) return;
                store.addWish(title: _title.text, category: _cat, targetDate: _date, location: _loc.text, notes: _notes.text);
                Navigator.pop(context);
              },
              child: const Text('Simpan ke Wishlist'),
            ),
          ],
        ),
      ),
    );
  }
}

class AchieveWishSheet extends StatefulWidget {
  final WishItem wish;
  final VoidCallback onSaved;
  const AchieveWishSheet({super.key, required this.wish, required this.onSaved});

  @override
  State<AchieveWishSheet> createState() => _AchieveWishSheetState();
}

class _AchieveWishSheetState extends State<AchieveWishSheet> {
  final _caption = TextEditingController();
  final _diary = TextEditingController();
  final _picker = ImagePicker();
  String? _photoPath;
  String _mood = kMoods[2];

  @override
  void dispose() {
    _caption.dispose();
    _diary.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource src) async {
    final x = await _picker.pickImage(source: src, maxWidth: 1600, imageQuality: 85);
    if (x != null) setState(() => _photoPath = x.path);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Tercapai: ${widget.wish.title}',
                style: const TextStyle(fontFamily: 'serif', fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _buildLocalPhoto(_photoPath, width: double.infinity, height: 170),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pick(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined, size: 16),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 16),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(controller: _caption, decoration: const InputDecoration(labelText: 'Caption Polaroid')),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _mood,
              decoration: const InputDecoration(labelText: 'Mood'),
              items: kMoods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _mood = v ?? kMoods[0]),
            ),
            const SizedBox(height: 10),
            TextField(controller: _diary, maxLines: 2, decoration: const InputDecoration(labelText: 'Cerita Singkat')),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.sage),
              onPressed: () {
                HapticFeedback.mediumImpact();
                store.markAchieved(
                  id: widget.wish.id,
                  completedAt: DateTime.now(),
                  caption: _caption.text,
                  diaryEntry: _diary.text,
                  mood: _mood,
                  photoPath: _photoPath,
                );
                Navigator.pop(context);
                widget.onSaved();
              },
              child: const Text('Simpan Kenangan ke Diary'),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildLocalPhoto(String? path, {required double width, required double height}) {
  if (path != null && File(path).existsSync()) {
    return Image.file(File(path), width: width, height: height, fit: BoxFit.cover);
  }
  return Container(
    width: width,
    height: height,
    color: AppColors.blush,
    child: const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.photo_camera_outlined, size: 36, color: AppColors.rose),
        SizedBox(height: 4),
        Text('Foto Kenangan', style: TextStyle(fontSize: 12, color: AppColors.muted)),
      ],
    ),
  );
}
