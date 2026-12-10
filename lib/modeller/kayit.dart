import 'package:cloud_firestore/cloud_firestore.dart';

/// Kan bağışı, geri dönüşüm, eşya ve gönüllülük kayıtlarının ortak modeli.
/// Hepsi kullanicilar/{uid}/kayitlar koleksiyonunda durur, "modul" alanıyla ayrılır.
class Kayit {
  final String? id;
  final String modul;
  final DateTime tarih;
  final String tur;
  final double miktar;
  final String birim;
  final String? noktaId;
  final bool qrIle;
  final String not;
  final int puan;

  const Kayit({
    this.id,
    required this.modul,
    required this.tarih,
    this.tur = '',
    this.miktar = 1,
    this.birim = '',
    this.noktaId,
    this.qrIle = false,
    this.not = '',
    this.puan = 0,
  });

  /// Aynı kaydın puanı hesaplanmış hali.
  Kayit puanIle(int yeniPuan) => Kayit(
        id: id,
        modul: modul,
        tarih: tarih,
        tur: tur,
        miktar: miktar,
        birim: birim,
        noktaId: noktaId,
        qrIle: qrIle,
        not: not,
        puan: yeniPuan,
      );

  /// Firestore'a yazmak için nesneyi sözlüğe (Map) çevirir.
  /// Firestore belgeleri "alan adı: değer" çiftlerinden oluşuyor.
  Map<String, dynamic> haritaya() => {
        'modul': modul,
        'tarih': Timestamp.fromDate(tarih),
        'tur': tur,
        'miktar': miktar,
        'birim': birim,
        'noktaId': noktaId,
        'qrIle': qrIle,
        'not': not,
        'puan': puan,
      };

  /// İsimli yapıcı: Firestore'dan gelen belgeden Kayit nesnesi oluşturur.
  /// Alan boşsa ?? ile varsayılan değer verilir, böylece uygulama çökmez.
  factory Kayit.belgeden(DocumentSnapshot<Map<String, dynamic>> belge) {
    final d = belge.data() ?? <String, dynamic>{};
    final t = d['tarih'];
    return Kayit(
      id: belge.id,
      modul: d['modul'] as String? ?? '',
      tarih: t is Timestamp ? t.toDate() : DateTime.now(),
      tur: d['tur'] as String? ?? '',
      miktar: (d['miktar'] as num?)?.toDouble() ?? 0,
      birim: d['birim'] as String? ?? '',
      noktaId: d['noktaId'] as String?,
      qrIle: d['qrIle'] as bool? ?? false,
      not: d['not'] as String? ?? '',
      puan: (d['puan'] as num?)?.toInt() ?? 0,
    );
  }
}
