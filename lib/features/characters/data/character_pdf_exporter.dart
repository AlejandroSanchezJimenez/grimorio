import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../domain/volkrum_character.dart';

class CharacterPdfExporter {
  CharacterPdfExporter._();

  static String _fmtMod(int v) => v >= 0 ? '+$v' : '$v';

  static Future<void> shareCharacterPdf(CharacterSheet sheet) async {
    final doc = pw.Document();

    const terracotta = PdfColor.fromInt(0xFF7A3B2E);
    const parchment = PdfColor.fromInt(0xFFF7F1E3);
    const border = PdfColor.fromInt(0xFFB38B45);
    const ink = PdfColor.fromInt(0xFF2B2118);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          // Cabecera
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: terracotta,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      sheet.survivorName,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      [
                        'Nivel ${sheet.level}',
                        if (sheet.characterClass.isNotEmpty)
                          sheet.characterClass,
                        if (sheet.sendero.isNotEmpty) sheet.sendero,
                        if (sheet.origin.isNotEmpty) sheet.origin,
                        if (sheet.background.isNotEmpty) sheet.background,
                      ].join(' · '),
                      style: const pw.TextStyle(
                        color: parchment,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  'GRIMORIO',
                  style: pw.TextStyle(
                    color: border,
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),

          // Combate y Atributos
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: parchment,
                    border: pw.Border.all(color: border),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'ATRIBUTOS',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: terracotta,
                          fontSize: 11,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      ...Ability.values.map(
                        (a) => pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 3),
                          child: pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(a.fullName, style: const pw.TextStyle(color: ink, fontSize: 10)),
                              pw.Text(
                                '${sheet.abilityScore(a)} (${_fmtMod(sheet.abilityModifier(a))})',
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                flex: 4,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: parchment,
                    border: pw.Border.all(color: border),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'COMBATE Y RECURSOS',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: terracotta,
                          fontSize: 11,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        'CA: ${sheet.armorClass}   ·   Iniciativa: ${_fmtMod(sheet.initiative)}   ·   Velocidad: ${sheet.speed}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'PG: ${sheet.currentHp} / ${sheet.maxHp} (Temp: ${sheet.tempHp})   ·   Dados: ${sheet.hitDiceRemaining}/${sheet.level} (${sheet.hitDice})',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Competencia: ${_fmtMod(sheet.proficiencyBonus)}   ·   Perc. Pasiva: ${sheet.passivePerception}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        '${sheet.classResourceName} (CD ${sheet.classSaveDc}): ${sheet.classResourceMax - sheet.classResourceUsed}/${sheet.classResourceMax}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Corrupción: ${sheet.corruptionLevel}/6   ·   Monedas: ${sheet.currency.po} PO, ${sheet.currency.dp} DP, ${sheet.currency.pc} PC',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),

          // Habilidades
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: parchment,
              border: pw.Border.all(color: border),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'HABILIDADES',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: terracotta,
                    fontSize: 11,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Wrap(
                  spacing: 16,
                  runSpacing: 3,
                  children: volkrumSkills.map((skill) {
                    final entry = sheet.skills[skill.id] ?? const SkillEntry();
                    final mark = entry.proficiency == SkillProficiency.expertise
                        ? '★★'
                        : (entry.proficiency == SkillProficiency.proficient
                            ? '●'
                            : '○');
                    return pw.SizedBox(
                      width: 165,
                      child: pw.Text(
                        '$mark ${_fmtMod(sheet.skillBonus(skill.id))} ${skill.name}',
                        style: const pw.TextStyle(fontSize: 9.5),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),

          // Ataques
          if (sheet.attacks.isNotEmpty) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: parchment,
                border: pw.Border.all(color: border),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ATAQUES Y ARMAS',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      color: terracotta,
                      fontSize: 11,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  ...sheet.attacks.map(
                    (a) => pw.Text(
                      '• ${a.name}: ${a.attackBonus}  |  ${a.damage}  |  ${a.rangeAndReload}',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
          ],

          // Equipo
          if (sheet.inventory.isNotEmpty) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: parchment,
                border: pw.Border.all(color: border),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'EQUIPO E INVENTARIO',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      color: terracotta,
                      fontSize: 11,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  ...sheet.inventory.map(
                    (item) => pw.Text(
                      '• [${item.equipped ? "Equipado" : "Mochila"}] ${item.name} (x${item.quantity})',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
          ],

          // Rasgos e Historia
          if (sheet.featuresAndTraits.isNotEmpty ||
              sheet.backstory.isNotEmpty)
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: parchment,
                border: pw.Border.all(color: border),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (sheet.featuresAndTraits.isNotEmpty) ...[
                    pw.Text(
                      'RASGOS Y CAPACIDADES',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        color: terracotta,
                        fontSize: 11,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      sheet.featuresAndTraits,
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                    pw.SizedBox(height: 8),
                  ],
                  if (sheet.backstory.isNotEmpty) ...[
                    pw.Text(
                      'HISTORIA',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        color: terracotta,
                        fontSize: 11,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      sheet.backstory,
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );

    final safeName = sheet.survivorName
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_')
        .toLowerCase();

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'grimorio_$safeName.pdf',
    );
  }
}
