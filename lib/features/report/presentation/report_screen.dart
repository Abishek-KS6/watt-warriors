import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String _selectedPeriod = 'This Week';
  final _periods = ['Today', 'This Week', 'This Month'];
  bool _isGenerating = false;

  Future<void> _generatePDF() async {
    setState(() => _isGenerating = true);

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('WattWarriors',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    )),
                  pw.Text('Campus Energy Monitor',
                    style: const pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey600,
                    )),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Energy Report',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    )),
                  pw.Text('Period: $_selectedPeriod',
                    style: const pw.TextStyle(
                      fontSize: 11,
                      color: PdfColors.grey600,
                    )),
                  pw.Text(
                    'Generated: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                    style: const pw.TextStyle(
                      fontSize: 11,
                      color: PdfColors.grey600,
                    )),
                ],
              ),
            ],
          ),

          pw.Divider(thickness: 1, color: PdfColors.grey400),
          pw.SizedBox(height: 16),

          // Summary Stats
          pw.Text('Summary',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            )),
          pw.SizedBox(height: 12),

          pw.Row(children: [
            _pdfStatBox('Total kWh', '842 kWh'),
            pw.SizedBox(width: 12),
            _pdfStatBox('Total Cost', '₹6,734'),
            pw.SizedBox(width: 12),
            _pdfStatBox('Active Rooms', '18'),
            pw.SizedBox(width: 12),
            _pdfStatBox('Alerts', '3'),
          ]),

          pw.SizedBox(height: 24),

          // Room Usage Table
          pw.Text('Room-wise Usage',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            )),
          pw.SizedBox(height: 12),

          pw.Table(
            border: pw.TableBorder.all(
              color: PdfColors.grey300,
              width: 0.5,
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(1.5),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(1),
              4: const pw.FlexColumnWidth(1),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey200,
                ),
                children: [
                  _tableCell('Room', isHeader: true),
                  _tableCell('Current (kW)', isHeader: true),
                  _tableCell('Today (kWh)', isHeader: true),
                  _tableCell('Devices', isHeader: true),
                  _tableCell('Status', isHeader: true),
                ],
              ),
              // Data rows
              _tableRow('Lab 301', '4.2', '38', '12', 'High'),
              _tableRow('Hall B', '3.1', '28', '8', 'Mid'),
              _tableRow('Library', '1.8', '16', '6', 'Low'),
              _tableRow('Server Room', '5.1', '46', '15', 'High'),
              _tableRow('Canteen', '2.4', '22', '10', 'Mid'),
              _tableRow('Lab 205', '1.2', '11', '4', 'Low'),
              _tableRow('Admin Block', '2.8', '25', '9', 'Mid'),
              _tableRow('Mech Lab', '3.5', '32', '11', 'High'),
            ],
          ),

          pw.SizedBox(height: 24),

          // Top Consumers
          pw.Text('Top Energy Consumers',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            )),
          pw.SizedBox(height: 12),

          _pdfBarChart(),

          pw.SizedBox(height: 24),

          // Efficiency Leaderboard
          pw.Text('Department Efficiency Rank',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            )),
          pw.SizedBox(height: 12),

          pw.Table(
            border: pw.TableBorder.all(
              color: PdfColors.grey300, width: 0.5),
            columnWidths: {
              0: const pw.FlexColumnWidth(0.5),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(1),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                    color: PdfColors.grey200),
                children: [
                  _tableCell('Rank', isHeader: true),
                  _tableCell('Department', isHeader: true),
                  _tableCell('kWh Saved', isHeader: true),
                  _tableCell('Change', isHeader: true),
                ],
              ),
              _leaderRow('1', 'CS Department', '320 kWh', '-18%'),
              _leaderRow('2', 'Library', '210 kWh', '-12%'),
              _leaderRow('3', 'Admin Block', '180 kWh', '-9%'),
              _leaderRow('4', 'Mech Dept', '90 kWh', '-4%'),
              _leaderRow('5', 'Canteen', '-20 kWh', '+2%'),
            ],
          ),

          pw.SizedBox(height: 30),

          // Footer
          pw.Divider(color: PdfColors.grey400),
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Text(
              'Generated by WattWarriors — Campus Energy Monitor',
              style: const pw.TextStyle(
                fontSize: 10,
                color: PdfColors.grey500,
              ),
            ),
          ),
        ],
      ),
    );

    setState(() => _isGenerating = false);

    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
      name: 'WattWarriors_Report_$_selectedPeriod.pdf',
    );
  }

  pw.Widget _pdfStatBox(String label, String value) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label,
              style: const pw.TextStyle(
                fontSize: 9, color: PdfColors.grey600)),
            pw.SizedBox(height: 4),
            pw.Text(value,
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              )),
          ],
        ),
      ),
    );
  }

  pw.Widget _pdfBarChart() {
    final data = {
      'Server Rm': 46.0,
      'Lab 301': 38.0,
      'Mech Lab': 32.0,
      'Admin': 25.0,
      'Canteen': 22.0,
    };
    final maxVal = 46.0;
    final barWidth = 80.0;

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
      children: data.entries.map((e) {
        final height = (e.value / maxVal) * 80;
        return pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text('${e.value.toInt()}',
              style: const pw.TextStyle(fontSize: 8)),
            pw.SizedBox(height: 2),
            pw.Container(
              width: barWidth / data.length * 1.5,
              height: height,
              color: PdfColors.teal,
            ),
            pw.SizedBox(height: 4),
            pw.Text(e.key,
              style: const pw.TextStyle(
                fontSize: 8, color: PdfColors.grey600)),
          ],
        );
      }).toList(),
    );
  }

  pw.TableRow _tableRow(String room, String kw,
      String kwh, String devices, String status) {
    return pw.TableRow(children: [
      _tableCell(room),
      _tableCell(kw),
      _tableCell(kwh),
      _tableCell(devices),
      _tableCell(status),
    ]);
  }

  pw.TableRow _leaderRow(
      String rank, String dept, String saved, String change) {
    return pw.TableRow(children: [
      _tableCell(rank),
      _tableCell(dept),
      _tableCell(saved),
      _tableCell(change),
    ]);
  }

  pw.Widget _tableCell(String text,
      {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(
          horizontal: 8, vertical: 6),
      child: pw.Text(text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: isHeader
              ? pw.FontWeight.bold
              : pw.FontWeight.normal,
          color: isHeader
              ? PdfColors.black
              : PdfColors.grey800,
        )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Header ──────────────────────────────────
            const Text('Export Report',
              style: TextStyle(fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white)),
            const SizedBox(height: 4),
            const Text('Generate PDF energy summary',
              style: TextStyle(
                  fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 24),

            // ── Period Selector ──────────────────────────
            const Text('SELECT PERIOD',
              style: TextStyle(fontSize: 11,
                color: Colors.grey, letterSpacing: 1)),
            const SizedBox(height: 10),
            ..._periods.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () =>
                    setState(() => _selectedPeriod = p),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _selectedPeriod == p
                        ? const Color(0xFF00D4FF)
                            .withOpacity(0.1)
                        : const Color(0xFF1A1A1A),
                    borderRadius:
                        BorderRadius.circular(14),
                    border: Border.all(
                      color: _selectedPeriod == p
                          ? const Color(0xFF00D4FF)
                          : const Color(0xFF2E2E2E),
                    ),
                  ),
                  child: Row(children: [
                    Icon(
                      _selectedPeriod == p
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: _selectedPeriod == p
                          ? const Color(0xFF00D4FF)
                          : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(p,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _selectedPeriod == p
                            ? const Color(0xFF00D4FF)
                            : Colors.white,
                      )),
                  ]),
                ),
              ),
            )),

            const SizedBox(height: 24),

            // ── Report Preview ───────────────────────────
            const Text('REPORT INCLUDES',
              style: TextStyle(fontSize: 11,
                color: Colors.grey, letterSpacing: 1)),
            const SizedBox(height: 10),

            _previewItem(Icons.electric_bolt,
                'Energy Summary', 'Total kWh, cost, rooms'),
            _previewItem(Icons.table_chart_outlined,
                'Room-wise Table',
                'All rooms with usage details'),
            _previewItem(Icons.bar_chart,
                'Usage Chart',
                'Top consuming rooms'),
            _previewItem(Icons.emoji_events_outlined,
                'Efficiency Ranks',
                'Department leaderboard'),

            const SizedBox(height: 32),

            // ── Generate Button ──────────────────────────
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF00D4FF),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                icon: _isGenerating
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ))
                    : const Icon(
                        Icons.picture_as_pdf,
                        size: 20),
                label: Text(
                  _isGenerating
                      ? 'Generating...'
                      : 'Generate PDF Report',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  )),
                onPressed:
                    _isGenerating ? null : _generatePDF,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _previewItem(
      IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: const Color(0xFF2E2E2E)),
        ),
        child: Row(children: [
          Icon(icon,
              color: const Color(0xFF00D4FF), size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                )),
              Text(subtitle,
                style: const TextStyle(
                  fontSize: 11, color: Colors.grey)),
            ],
          ),
          const Spacer(),
          const Icon(Icons.check_circle,
              color: Color(0xFF44CC88), size: 16),
        ]),
      ),
    );
  }
}