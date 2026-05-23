// Models matching website database schema (edumanage.sql)
// Removed: Pengumuman, KandidatOsis (not in website)

class ProfilSekolah {
  final int? id;
  final String namaSekolah;
  final String? npsn;
  final String? jenisSekolah;
  final String? akreditasi;
  final String? tahunBerdiri;
  final String? kurikulum;
  final String? alamat;
  final String? telepon;
  final String? fax;
  final String? email;
  final String? website;
  final String? jamOperasional;
  final String? visi;
  final String? misi;

  ProfilSekolah({this.id, required this.namaSekolah, this.npsn, this.jenisSekolah, this.akreditasi, this.tahunBerdiri, this.kurikulum, this.alamat, this.telepon, this.fax, this.email, this.website, this.jamOperasional, this.visi, this.misi});

  factory ProfilSekolah.fromMap(Map<String, dynamic> map) => ProfilSekolah(
    id: map['id'] as int?,
    namaSekolah: map['nama_sekolah'] ?? 'SMK Telkom',
    npsn: map['npsn'],
    jenisSekolah: map['jenis_sekolah'],
    akreditasi: map['akreditasi'],
    tahunBerdiri: map['tahun_berdiri'],
    kurikulum: map['kurikulum'],
    alamat: map['alamat'],
    telepon: map['telepon'],
    fax: map['fax'],
    email: map['email'],
    website: map['website'],
    jamOperasional: map['jam_operasional'],
    visi: map['visi'],
    misi: map['misi'],
  );

  Map<String, dynamic> toMap() => {
    'nama_sekolah': namaSekolah, 'npsn': npsn, 'jenis_sekolah': jenisSekolah,
    'akreditasi': akreditasi, 'tahun_berdiri': tahunBerdiri, 'kurikulum': kurikulum,
    'alamat': alamat, 'telepon': telepon, 'fax': fax, 'email': email,
    'website': website, 'jam_operasional': jamOperasional, 'visi': visi, 'misi': misi,
  };
}

class KalenderEvent {
  final int? id;
  final String tanggal;
  final String kegiatan;
  final String? keterangan;

  KalenderEvent({this.id, required this.tanggal, required this.kegiatan, this.keterangan});

  factory KalenderEvent.fromMap(Map<String, dynamic> map) => KalenderEvent(
    id: map['id'] as int?,
    tanggal: map['tanggal'] ?? '',
    kegiatan: map['kegiatan'] ?? '',
    keterangan: map['keterangan'],
  );
}
