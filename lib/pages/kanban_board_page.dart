import 'package:flutter/material.dart';

import '../models/mata_kuliah.dart';
import '../models/status_tugas.dart';
import '../models/tugas.dart';

class KanbanBoardPage extends StatelessWidget {
  final List<Tugas> daftarTugas;
  final MataKuliah Function(String idMk) cariMk;
  final ValueChanged<Tugas> onBukaDetail;
  final void Function(Tugas tugas, String statusBaru) onUbahStatus;

  const KanbanBoardPage({
    super.key,
    required this.daftarTugas,
    required this.cariMk,
    required this.onBukaDetail,
    required this.onUbahStatus,
  });

  Color _warnaHeader(String status) {
    switch (status) {
      case StatusTugas.belumDikerjakan:
        return Colors.red.shade600;
      case StatusTugas.sedangDikerjakan:
        return Colors.amber.shade700;
      default:
        return Colors.green.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kanban Board',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: StatusTugas.semuaStatus.map((status) {
                final items = daftarTugas
                    .where((t) => t.idStatus == status)
                    .toList();
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              status,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: _warnaHeader(status),
                              ),
                            ),
                            Text(
                              '${items.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.builder(
                            itemCount: items.length,
                            itemBuilder: (ctx, idx) {
                              final t = items[idx];
                              final mk = cariMk(t.idMataKuliah);
                              final tgl =
                                  '${t.deadline.day.toString().padLeft(2, '0')}/${t.deadline.month.toString().padLeft(2, '0')}/${t.deadline.year}';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: InkWell(
                                  onTap: () => onBukaDetail(t),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.judul,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${mk.namaMataKuliah} · $tgl',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      DropdownButton<String>(
                                        value: t.idStatus,
                                        isExpanded: true,
                                        isDense: true,
                                        underline: const SizedBox.shrink(),
                                        items: StatusTugas.semuaStatus
                                            .map(
                                              (s) => DropdownMenuItem(
                                                value: s,
                                                child: Text(
                                                  s,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (baru) {
                                          if (baru != null) {
                                            onUbahStatus(t, baru);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
