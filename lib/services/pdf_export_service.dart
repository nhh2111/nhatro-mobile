import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/models.dart';
import '../utils/formatters.dart';

class PdfExportService {
  static Future<void> generateAndShareContract(Contract contract) async {
    final pdf = pw.Document();

    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();
    final fontItalic = await PdfGoogleFonts.robotoItalic();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(
                    'CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM',
                    style: pw.TextStyle(font: fontBold, fontSize: 13),
                  ),
                  pw.Text(
                    'Độc lập - Tự do - Hạnh phúc',
                    style: pw.TextStyle(font: fontBold, fontSize: 13),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Container(width: 150, height: 1, color: PdfColors.black),
                  pw.SizedBox(height: 24),
                  pw.Text(
                    'HỢP ĐỒNG THUÊ PHÒNG TRỌ',
                    style: pw.TextStyle(font: fontBold, fontSize: 18),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Mã hợp đồng: #${contract.id} - Phòng: ${contract.room?.roomNumber ?? ""}',
                    style: pw.TextStyle(font: fontItalic, fontSize: 12),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),

            pw.Text(
              'Hôm nay, hai bên chúng tôi gồm có:',
              style: pw.TextStyle(font: fontItalic, fontSize: 12),
            ),
            pw.SizedBox(height: 12),

            pw.Text(
              'BÊN CHO THUÊ (BÊN A):',
              style: pw.TextStyle(font: fontBold, fontSize: 12),
            ),
            pw.Text(
              'Đại diện Khu trọ: ${contract.room?.house?.name ?? "Hệ thống quản lý"}',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.Text(
              'Địa chỉ khu trọ: ${contract.room?.house?.address ?? ""}, ${contract.room?.house?.district ?? ""}',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.SizedBox(height: 12),

            pw.Text(
              'BÊN THUÊ (BÊN B):',
              style: pw.TextStyle(font: fontBold, fontSize: 12),
            ),
            pw.Text(
              'Ông/Bà: ${contract.tenant?.fullName ?? "........................................"}',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.Text(
              'CCCD/CMND số: ${contract.tenant?.cccd ?? "........................................"}',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.Text(
              'Số điện thoại: ${contract.tenant?.phone ?? "........................................"}',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.SizedBox(height: 20),

            pw.Text(
              'Sau khi bàn bạc, hai bên thống nhất ký kết hợp đồng thuê phòng với các điều khoản sau:',
              style: pw.TextStyle(font: fontBold, fontSize: 12),
            ),
            pw.SizedBox(height: 12),

            pw.Text(
              'Điều 1: Vị trí và Hiện trạng',
              style: pw.TextStyle(font: fontBold, fontSize: 12),
            ),
            pw.Text(
              '- Bên A đồng ý cho bên B thuê phòng số: ${contract.room?.roomNumber ?? ""}.',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.Text(
              '- Sức chứa tối đa của phòng: ${contract.room?.maxOccupants ?? ""} người.',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.SizedBox(height: 8),

            pw.Text(
              'Điều 2: Giá thuê, Tiền cọc và Thời hạn',
              style: pw.TextStyle(font: fontBold, fontSize: 12),
            ),
            pw.Text(
              '- Giá thuê cơ bản: ${Formatters.currency(contract.room?.basePrice ?? 0)}/tháng (Chưa bao gồm các dịch vụ phát sinh).',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.Text(
              '- Tiền đặt cọc giữ phòng: ${Formatters.currency(contract.depositAmount)}.',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.Text(
              '  (Tiền cọc sẽ được hoàn trả khi kết thúc hợp đồng đúng hạn và không gây hư hại tài sản).',
              style: pw.TextStyle(font: fontItalic, fontSize: 11),
            ),
            pw.Text(
              '- Thời hạn thuê: Từ ngày ${contract.startDate} đến ngày ${contract.endDate}.',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.SizedBox(height: 8),

            pw.Text(
              'Điều 3: Trách nhiệm của các bên',
              style: pw.TextStyle(font: fontBold, fontSize: 12),
            ),
            pw.Text(
              '- Bên A: Đảm bảo cung cấp điện, nước, tiện ích theo thỏa thuận. Giao phòng đúng hiện trạng.',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.Text(
              '- Bên B: Đóng tiền phòng và các chi phí dịch vụ đúng hạn. Chấp hành nội quy khu trọ, giữ gìn an ninh trật tự và vệ sinh chung.',
              style: pw.TextStyle(font: fontRegular, fontSize: 12),
            ),
            pw.SizedBox(height: 8),

            pw.Text(
              'Điều 4: Điều khoản bổ sung',
              style: pw.TextStyle(font: fontBold, fontSize: 12),
            ),
            pw.Text(
              contract.terms.isNotEmpty
                  ? contract.terms
                  : "- Không có điều khoản bổ sung nào khác.",
              style: pw.TextStyle(
                font: contract.terms.isNotEmpty ? fontRegular : fontItalic,
                fontSize: 12,
                color: contract.terms.isNotEmpty
                    ? PdfColors.black
                    : PdfColors.grey700,
              ),
            ),
            pw.SizedBox(height: 24),

            pw.Text(
              'Hợp đồng được lập thành 02 bản, mỗi bên giữ 01 bản có giá trị pháp lý như nhau.',
              style: pw.TextStyle(font: fontItalic, fontSize: 12),
            ),
            pw.SizedBox(height: 40),

            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                pw.Column(
                  children: [
                    pw.Text(
                      'ĐẠI DIỆN BÊN A',
                      style: pw.TextStyle(font: fontBold, fontSize: 12),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '(Ký và ghi rõ họ tên)',
                      style: pw.TextStyle(font: fontItalic, fontSize: 11),
                    ),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text(
                      'ĐẠI DIỆN BÊN B',
                      style: pw.TextStyle(font: fontBold, fontSize: 12),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '(Ký và ghi rõ họ tên)',
                      style: pw.TextStyle(font: fontItalic, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 60),
          ];
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File(
      '${output.path}/HopDong_Phong${contract.room?.roomNumber ?? ''}_${contract.tenant?.fullName ?? ''}.pdf',
    );
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles([
      XFile(file.path),
    ], text: 'Gửi bạn File Hợp Đồng Thuê Phòng');
  }
}
