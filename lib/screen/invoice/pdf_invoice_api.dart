import 'dart:io';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'file_handle_api.dart';

class PdfInvoiceApi {
  static Future<File> generate(var list, List data) async {
    final pdf = pw.Document();

    final iconImage =
        (await rootBundle.load('assets/top1.jpeg')).buffer.asUint8List();

    // STANDARD Table
    final tableHeaders = [
      'SR NO.',
      'PARTICULAR',
      'QTY',
      'RATE',
      'AMOUNT',
    ];

    final amountFormat =
        NumberFormat.currency(symbol: '', decimalDigits: 1, locale: 'Hi');

    final tableData = <List<String>>[];

    for (int index = 0; index < data.length; index++) {
      final item = data[index];
      final String name = item["item_name"].toString();
      // Older invoices were saved without quantity; treat them as qty 1.
      final num qty = num.tryParse('${item["item_quantity"] ?? ''}') ?? 1;
      final num rate = num.tryParse('${item["item_price"]}') ?? 0;
      final num amount =
          num.tryParse('${item["item_total"] ?? ''}') ?? (qty * rate);

      tableData.add([
        '${index + 1}',
        name,
        qty % 1 == 0 ? qty.toInt().toString() : qty.toString(),
        amountFormat.format(rate),
        amountFormat.format(amount),
      ]);
    }

    pdf.addPage(
      pw.MultiPage(
        header: (context) {
          // PDF y-axis points up, so a positive y offset moves the image up.
          return pw.Transform.translate(
            offset: const PdfPoint(0, 10),
            child: pw.Image(pw.MemoryImage(iconImage)),
          );
        },
        build: (context) {
          return [
            pw.Padding(
              padding:
                  pw.EdgeInsets.only(left: 20, top: 20, right: 20, bottom: 10),
              child: pw.Row(
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "${list[0]['name']}",
                        style: pw.TextStyle(
                            fontSize: 20, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(
                        height: 5,
                      ),
                      pw.Text("${list[0]['address']}"),
                      pw.SizedBox(
                        height: 5,
                      ),

                      // - ${list[0]['time']}"),
                    ],
                  ),
                  pw.Spacer(),
                  pw.Text("${list[0]['date']}"),
                  // pw.Image(
                  //   pw.MemoryImage(iconImage),
                  //   height: 72,
                  //   width: 72,
                  // ),
                ],
              ),
            ),

            pw.SizedBox(height: 1 * PdfPageFormat.mm),
            // pw.Divider(),
            // pw.SizedBox(height: 1 * PdfPageFormat.mm),
            // pw.Text(
            //   'Dear John,\nLorem ipsum dolor sit amet consectetur adipisicing elit. Maxime mollitia, molestiae quas vel sint commodi repudiandae consequuntur voluptatum laborum numquam blanditiis harum quisquam eius sed odit fugiat iusto fuga praesentium optio, eaque rerum! Provident similique accusantium nemo autem. Veritatis obcaecati tenetur iure eius earum ut molestias architecto voluptate aliquam nihil, eveniet aliquid culpa officia aut! Impedit sit sunt quaerat, odit, tenetur error',
            //   textAlign: pw.TextAlign.justify,
            // ),

            pw.SizedBox(height: 1 * PdfPageFormat.mm),
            pw.Divider(),
            pw.SizedBox(height: 1 * PdfPageFormat.mm),

            pw.Table.fromTextArray(
              headers: tableHeaders,
              data: tableData,
              border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.5),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.grey300),
              cellHeight: 20.0,
              cellAlignments: {
                0: pw.Alignment.center,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.center,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerRight,
              },
              columnWidths: {
                0: const pw.FixedColumnWidth(60),
                1: const pw.FlexColumnWidth(200),
                2: const pw.FlexColumnWidth(50),
                3: const pw.FlexColumnWidth(80),
                4: const pw.FlexColumnWidth(90),
              },
            ),

            pw.Spacer(),
            pw.SizedBox(height: 1 * PdfPageFormat.mm),
            pw.Divider(),
            pw.SizedBox(height: 1 * PdfPageFormat.mm),
            pw.Container(
              padding: pw.EdgeInsets.only(right: 20),
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                "Total :${NumberFormat.currency(symbol: '', decimalDigits: 1, locale: 'Hi').format(num.parse(list[0]['total'].toString()))}",
                style:
                    pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.SizedBox(height: 1 * PdfPageFormat.mm),
            pw.Divider(),
            pw.SizedBox(height: 1 * PdfPageFormat.mm),

            // pw.SizedBox(height: 2 * PdfPageFormat.mm),
            // pw.Container(height: 1, color: PdfColors.grey400),
            // pw.SizedBox(height: 0.5 * PdfPageFormat.mm),
            // pw.Container(height: 1, color: PdfColors.grey400),
            // pw.SizedBox(height: 2 * PdfPageFormat.mm),
          ];
        },
        // footer: (context) {
        //   return pw.Column(
        //     mainAxisSize: pw.MainAxisSize.min,
        //     children: [
        //       pw.Divider(),
        //       pw.SizedBox(height: 2 * PdfPageFormat.mm),
        //       pw.Text(
        //         'Flutter Approach',
        //         style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        //       ),
        //       pw.SizedBox(height: 1 * PdfPageFormat.mm),
        //       pw.Row(
        //         mainAxisAlignment: pw.MainAxisAlignment.center,
        //         children: [
        //           pw.Text(
        //             'Address: ',
        //             style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        //           ),
        //           pw.Text(
        //             'Merul Badda, Anandanagor, Dhaka 1212',
        //           ),
        //         ],
        //       ),
        //       pw.SizedBox(height: 1 * PdfPageFormat.mm),
        //       pw.Row(
        //         mainAxisAlignment: pw.MainAxisAlignment.center,
        //         children: [
        //           pw.Text(
        //             'Email: ',
        //             style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        //           ),
        //           pw.Text(
        //             'flutterapproach@gmail.com',
        //           ),
        //         ],
        //       ),
        //     ],
        //   );
        // },
      ),
    );

    return FileHandleApi.saveDocument(name: '${list[0]['name']}.pdf', pdf: pdf);
  }
}
