class StatusTugas {
  static const String belumDikerjakan = 'Belum Dikerjakan';
  static const String sedangDikerjakan = 'Sedang Dikerjakan';
  static const String selesai = 'Selesai';

  static const List<String> semuaStatus = [
    belumDikerjakan,
    sedangDikerjakan,
    selesai,
  ];
}

class PrioritasTugas {
  static const String tinggi = 'Tinggi';
  static const String sedang = 'Sedang';
  static const String rendah = 'Rendah';

  static const List<String> semuaPrioritas = [tinggi, sedang, rendah];
}
