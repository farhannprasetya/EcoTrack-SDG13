
class EcoAction {
  final int id;
  final String title;
  final String category;
  final String note;
  final DateTime date;

  EcoAction({
    required this.id,
    required this.title,
    required this.category,
    required this.note,
    required this.date,
  });

  factory EcoAction.fromMap(Map<String, dynamic> map) {
    return EcoAction(
      id: (map['id'] as num).toInt(),
      title: map['nama_aksi'] as String,
      category: map['kategori'] as String,
      note: (map['catatan'] ?? '') as String,
      date: DateTime.parse(map['tanggal'] as String),
    );
  }
}
