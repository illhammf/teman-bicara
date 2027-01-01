import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/utils/caption_transcript.dart';

void main() {
  late CaptionTranscript caption;
  late DateTime now;

  setUp(() {
    caption = CaptionTranscript();
    now = DateTime(2027, 1, 1, 8);
  });

  void after(int milliseconds) =>
      now = now.add(Duration(milliseconds: milliseconds));
  void partial(String words) => caption.hear(words, now: now);
  void result(String words) => caption.hear(words, now: now, isFinal: true);

  test('pembetulan mengganti kata, bukan menambah', () {
    partial('pagi');
    after(300);
    partial('bagi semua');
    after(300);
    partial('selamat pagi semua');
    after(300);
    partial('selamat pagi');
    after(800);
    result('Selamat pagi semua.');
    expect(caption.text, 'Selamat pagi semua.');
  });

  test('hasil kosong tidak menghapus apa pun', () {
    partial('saya lapar');
    partial('');
    result('  ');
    expect(caption.text, 'saya lapar');
  });

  test('jeda pendek memberi spasi, jeda lama memberi baris kosong', () {
    result('halo');
    caption.endSession();
    after(1000);
    result('apa kabar');
    caption.endSession();
    after(CaptionTranscript.longPause.inMilliseconds);
    partial('saya mau');
    after(400);
    partial('saya mau makan');
    expect(caption.text, 'halo apa kabar\n\nsaya mau makan');
  });

  test('mesin mulai dari kosong tanpa memberi tanda: ucapan lama disimpan', () {
    partial('halo apa kabar');
    after(1600);
    partial('saya');
    after(300);
    partial('saya mau makan');
    expect(caption.text, 'halo apa kabar saya mau makan');
  });

  test('ucapan baru dengan kata pertama yang sama tetap ditambahkan', () {
    partial('saya mau makan nasi');
    after(2000);
    partial('saya');
    after(300);
    partial('saya haus');
    expect(caption.text, 'saya mau makan nasi saya haus');
  });

  test('mesin mengirim ulang seluruh sesi: tidak dobel', () {
    partial('halo apa kabar');
    caption.closePhrase();
    after(500);
    partial('Halo apa kabar saya');
    after(300);
    partial('halo apa kabar saya mau makan');
    caption.closePhrase();
    after(300);
    result('saya mau makan');
    expect(caption.text, 'halo apa kabar saya mau makan');
  });

  test('mesin menyambung ucapan setelah jeda lama: jedanya tetap terlihat', () {
    partial('halo apa kabar');
    after(4000);
    partial('halo apa kabar saya');
    after(300);
    partial('halo apa kabar saya mau makan');
    after(300);
    result('halo apa kabar saya mau makan');
    expect(caption.text, 'halo apa kabar\n\nsaya mau makan');
  });

  test('kata yang sama diucapkan dua kali tidak dianggap ulangan', () {
    result('mama');
    caption.endSession();
    after(2000);
    result('mama');
    expect(caption.text, 'mama mama');
  });

  test('clear mengosongkan semuanya', () {
    result('halo');
    caption.clear();
    after(5000);
    partial('hai');
    expect(caption.text, 'hai');
  });
}
