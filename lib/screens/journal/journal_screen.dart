
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

// ======================================================
// JOURNAL DATABASE SERVICE
// ======================================================

class JournalDatabaseService {
  JournalDatabaseService._();

  static final JournalDatabaseService instance =
  JournalDatabaseService._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final dbPath = await getDatabasesPath();

    final databasePath = p.join(
      dbPath,
      'lanka_explore_journal.db',
    );

    _database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE journal_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            destination TEXT NOT NULL,
            entryDate TEXT NOT NULL,
            content TEXT NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  Future<int> addEntry(Map<String, dynamic> entry) async {
    final db = await database;
    return db.insert('journal_entries', entry);
  }

  Future<List<Map<String, dynamic>>> getEntries() async {
    final db = await database;

    return db.query(
      'journal_entries',
      orderBy: 'entryDate DESC, id DESC',
    );
  }

  Future<int> updateEntry(
      int id,
      Map<String, dynamic> entry,
      ) async {
    final db = await database;

    return db.update(
      'journal_entries',
      entry,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteEntry(int id) async {
    final db = await database;

    return db.delete(
      'journal_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}

// ======================================================
// JOURNAL SCREEN
// ======================================================

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  static const Color forestGreen = Color(0xFF174B35);
  static const Color cream = Color(0xFFF6F1E7);
  static const Color gold = Color(0xFFD6AD55);

  List<Map<String, dynamic>> entries = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  // ====================================================
  // LOAD JOURNAL ENTRIES
  // ====================================================

  Future<void> _loadEntries() async {
    try {
      final result =
      await JournalDatabaseService.instance.getEntries();

      if (!mounted) return;

      setState(() {
        entries = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load memories: $error'),
        ),
      );
    }
  }

  // ====================================================
  // ADD OR EDIT JOURNAL ENTRY
  // ====================================================

  Future<void> _showEntryDialog({
    Map<String, dynamic>? entry,
  }) async {
    final bool isEditing = entry != null;

    final bool? saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _JournalEntryDialog(
          entry: entry,
          onSave: (data) async {
            if (isEditing) {
              await JournalDatabaseService.instance.updateEntry(
                entry['id'] as int,
                data,
              );
            } else {
              await JournalDatabaseService.instance.addEntry(data);
            }
          },
        );
      },
    );

    if (!mounted || saved != true) return;

    await _loadEntries();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing
              ? 'Memory updated successfully!'
              : 'Memory saved successfully!',
        ),
      ),
    );
  }

  // ====================================================
  // DELETE JOURNAL ENTRY
  // ====================================================

  Future<void> _deleteEntry(int id) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,
          title: const Text(
            'Delete Memory?',
            style: TextStyle(
              color: forestGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this travel memory?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await JournalDatabaseService.instance.deleteEntry(id);

      await _loadEntries();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Memory deleted successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete memory: $error'),
        ),
      );
    }
  }

  // ====================================================
  // MAIN SCREEN UI
  // ====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: forestGreen,
          onRefresh: _loadEntries,
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: forestGreen,
            ),
          )
              : entries.isEmpty
              ? _buildEmptyState()
              : _buildEntryList(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: forestGreen,
        foregroundColor: Colors.white,
        onPressed: () => _showEntryDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Memory'),
      ),
    );
  }

  // ====================================================
  // EMPTY STATE
  // ====================================================

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 110),
        const Icon(
          Icons.menu_book_outlined,
          size: 75,
          color: forestGreen,
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'Your Travel Story Starts Here!',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: forestGreen,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 35),
          child: Text(
            'Save your favourite travel memories, '
                'special moments and experiences around Sri Lanka.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  // ====================================================
  // JOURNAL ENTRY LIST
  // ====================================================

  Widget _buildEntryList() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
      children: [
        const Text(
          'My Travel Journal',
          style: TextStyle(
            color: forestGreen,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Keep the memories of every adventure.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: forestGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.auto_stories,
                color: gold,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Memories',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '${entries.length} '
                          '${entries.length == 1 ? 'entry' : 'entries'} saved',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ...entries.map(_buildEntryCard),
      ],
    );
  }

  // ====================================================
  // INDIVIDUAL JOURNAL CARD
  // ====================================================

  Widget _buildEntryCard(Map<String, dynamic> entry) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE1F0E7),
                  child: Icon(
                    Icons.menu_book,
                    color: forestGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    entry['title'] as String,
                    style: const TextStyle(
                      color: forestGreen,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEntryDialog(entry: entry);
                    } else if (value == 'delete') {
                      _deleteEntry(entry['id'] as int);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color: forestGreen,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    entry['destination'] as String,
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: forestGreen,
                ),
                const SizedBox(width: 5),
                Text(
                  entry['entryDate'] as String,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              entry['content'] as String,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// ADD / EDIT JOURNAL DIALOG
// ======================================================

class _JournalEntryDialog extends StatefulWidget {
  final Map<String, dynamic>? entry;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const _JournalEntryDialog({
    this.entry,
    required this.onSave,
  });

  @override
  State<_JournalEntryDialog> createState() =>
      _JournalEntryDialogState();
}

class _JournalEntryDialogState extends State<_JournalEntryDialog> {
  static const Color forestGreen = Color(0xFF174B35);
  static const Color cream = Color(0xFFF6F1E7);

  late final TextEditingController titleController;
  late final TextEditingController destinationController;
  late final TextEditingController contentController;

  late DateTime selectedDate;

  bool isSaving = false;

  bool get isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();

    final entry = widget.entry;

    titleController = TextEditingController(
      text: entry?['title']?.toString() ?? '',
    );

    destinationController = TextEditingController(
      text: entry?['destination']?.toString() ?? '',
    );

    contentController = TextEditingController(
      text: entry?['content']?.toString() ?? '',
    );

    selectedDate = entry == null
        ? DateTime.now()
        : DateTime.tryParse(
      entry['entryDate']?.toString() ?? '',
    ) ??
        DateTime.now();
  }

  @override
  void dispose() {
    titleController.dispose();
    destinationController.dispose();
    contentController.dispose();
    super.dispose();
  }

  // ====================================================
  // FORMAT DATE
  // ====================================================

  String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // ====================================================
  // SELECT TRAVEL DATE
  // ====================================================

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked == null || !mounted) return;

    setState(() {
      selectedDate = picked;
    });
  }

  // ====================================================
  // SAVE MEMORY
  // ====================================================

  Future<void> _saveMemory() async {
    final title = titleController.text.trim();
    final destination = destinationController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty || destination.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final data = <String, dynamic>{
      'title': title,
      'destination': destination,
      'entryDate': _formatDate(selectedDate),
      'content': content,
    };

    try {
      await widget.onSave(data);

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save memory: $error'),
        ),
      );
    }
  }

  // ====================================================
  // DIALOG UI
  // ====================================================

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: cream,
      title: Text(
        isEditing ? 'Edit Memory' : 'New Travel Memory',
        style: const TextStyle(
          color: forestGreen,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              enabled: !isSaving,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Memory Title',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: destinationController,
              enabled: !isSaving,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Destination',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: isSaving ? null : _selectDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Travel Date',
                  prefixIcon: Icon(Icons.calendar_month_outlined),
                ),
                child: Text(_formatDate(selectedDate)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentController,
              enabled: !isSaving,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Your Travel Experience',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.book_outlined),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving
              ? null
              : () {
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: forestGreen,
            foregroundColor: Colors.white,
          ),
          onPressed: isSaving ? null : _saveMemory,
          child: isSaving
              ? const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
              : Text(
            isEditing ? 'Update Memory' : 'Save Memory',
          ),
        ),
      ],
    );
  }
}
