/// Format angka menjadi rupiah sederhana tanpa dependency tambahan.
String formatRupiah(num nominal) {
  final angka = nominal.round().toString();
  final hasil = angka.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp$hasil';
}
