# kanata setup — Türkçe klavye, one-shot sembol layer, Windows-uyumlu caps

## Ne yapıldı

- kanata 1.12.0 (kanata-bin, AUR) bu makineye `~/.local/bin/kanata` olarak kuruldu (sisteme
  kurulmadı, sudo istemeyen local kurulum).
- Resmi kanata simülasyon aracı (`kanata_simulated_input`) kaynaktan derlendi ve `config.kbd`
  gerçek kanata state machine'i üzerinden uçtan uca test edildi — gerçek klavyeye dokunulmadan.
  Kanıt ve komutlar: `test-evidence/RESULTS.md`.
- **Arkadaşının Windows'ta yaşadığı "caps'ten elimi kaldırıp tekrar basmam gerekiyordu" sorunu
  bulundu ve tekrar üretildi**: sebep `tap-hold` action'ının hızlı basışlarda (hold-time
  dolmadan) tap'e düşmesi. Bu config `tap-hold-press` kullanıyor (kesinti anında hold'u erken
  tetikler) — `ctrl+t` sonra `ctrl+w`'yi caps'ten el kaldırmadan art arda basınca çalıştığı
  simülasyonla doğrulandı (`test-evidence/RESULTS.md` bölüm 1).
- Sembol one-shot layer (`ralt` tap → 800ms içinde a/s/d/f/j/k → `* - \ | ~ \``) simülasyonla
  doğrulandı, hem tetiklenme hem timeout senaryosu.

## Ne yapılMADI (bilerek)

Bu makinede **keyd şu an aktif ve gerçek klavyeni yönetiyor**. keyd'i durdurup kanata'yı canlıya
almak, sen yokken klavye davranışını anlık değiştiren, ters giderse müdahale etmeni zorlaştıran bir
işlem — o yüzden bunu otomatik çalıştırmadım. `linux/install.sh` hazır, istediğinde kendin
çalıştırırsın (script `keyd`'i durdurup kanata'yı systemd user service olarak başlatıyor, geri alma
komutu da script çıktısında yazıyor).

## Dosyalar

```
config.kbd                  tek config, Linux + Windows'ta aynı dosya

linux/install.sh             keyd -> kanata gecisi, systemd --user service, oturum acilinca otomatik baslar
linux/uninstall.sh           install.sh'in tersi: service'i kaldirir, keyd'i geri acar
linux/kanata.service         systemd --user unit dosyası
linux/run.sh                 OTOMATIK BASLAMAZ - terminalde elle calistir, terminal/Ctrl+C kapatinca durur
linux/run-in-terminal.sh     cift-tikla: yeni terminal penceresi acar, icinde run.sh calisir

windows/install-kanata.ps1   otomatik baslatma: indir + Task Scheduler (oturum acilinca sessiz baslar)
windows/uninstall-kanata.ps1 install-kanata.ps1'in tersi: gorevi + kurulum klasorunu kaldirir
windows/run-kanata.bat       OTOMATIK BASLAMAZ - cift tikla, acilan cmd penceresi kapaninca kanata durur
windows/README.md            arkadaşın icin adim adim talimat

test-evidence/RESULTS.md     tum test senaryolari + ciktilari + bozuk-config karsilastirmasi
```

**Otomatik başlatma (`install.sh` / `install-kanata.ps1`) ile manuel çalıştırma (`run.sh` /
`run-in-terminal.sh` / `run-kanata.bat`) arasındaki fark:** otomatik olanlar systemd
service / Task Scheduler kaydı yapar, oturum her açıldığında arka planda kendiliğinden başlar.
Manuel olanlar hiçbir kayıt yapmaz — sadece açtığın pencere/terminal açık kaldığı sürece çalışır,
kapatınca (veya Ctrl+C) kanata da durur. Sistem geneline hiçbir iz bırakmaz.

## Kendi makinende aktive etmek istersen

**Otomatik (oturum açılışında hep çalışsın):**
```bash
bash linux/install.sh
```
Geri almak: `bash linux/uninstall.sh` (ya da elle: `systemctl --user disable --now kanata && sudo systemctl enable --now keyd`)

**Manuel (sadece istediğinde, bir terminal açıkken):**
```bash
bash linux/run-in-terminal.sh    # yeni terminal penceresi acar
# veya zaten bir terminaldeysen:
bash linux/run.sh
```
Not: keyd hâlâ aktifken kanata'yı da çalıştırmak iki remapper'ın aynı anda klavyeyi
yakalamaya çalışmasına yol açar — `run.sh` çalışırken `sudo systemctl stop keyd` ile
keyd'i geçici durdur, `kanata`'yı kapatınca `sudo systemctl start keyd` ile geri aç.

## Config'i özelleştirme

- `os-timeout` (800ms): sembol layer'ın tetikleyici tuş bırakıldıktan sonra ne kadar açık
  kalacağı. Çok erken kapanıyorsa artır.
- `sym` layer'daki semboller: `(unicode c)` action kullanılıyor, layout'tan bağımsız.
  Sıralama rastgele değil — SADECE SOL EL, index+orta parmak (sağ el AltGr'ye gittiği için
  onunla çakışmasın diye), en kolay tuşa en sık sembol:
  `f`=`-` `d`=`_` (home satır, en kolay) → `r`=`*` `e`=`?` (üst satır) → `v`=`\` `c`=`|`
  (alt satır) → `g`=`~` `w`=`"` (home-yan/üst-yan, en zor). `j`/`k` sağ elde `g`/`t`'nin kopyası
  (deneme için, hangisi daha iyi hissettiriyor zamanla karar verilecek — `j`=`~` `k`=`` ` ``).
  `s`=`(` `a`=`)` (parantez çifti, kod yazarken en sık kullanılan semboller arasında, home-row'da
  boş kalan yüzük/serçe parmağa bitişik tuş oldukları için atandı).
  `"` `(` `)` gibi kanata parser'ın kendi syntax'ıyla çakışan karakterler için `(unicode c)`
  yerine hex notasyon kullanılıyor: `(unicode U+0022)`, `(unicode U+0028)`, `(unicode U+0029)`.
- **Türkçe klavyenin kendi AltGr kombolarının bozulmaması**: `ralt`'ı `defsrc`'e alıp yeniden
  tanımlamak, listelenmeyen HER AltGr kombosunu kırar (rakamlar dışında `q`=`@`, `-`=`*`(fiziksel
  tuş), `[`=`ü`, `,` gibi tuşlar da). Bunlar sym layer'da `(multi ralt X)` ile tek tek explicit
  korunuyor — yeni bir AltGr kombosu bozulursa aynı deseni uygulayıp o tuşu da `defsrc`'e +
  `(multi ralt X)` olarak sym layer'a eklemek gerekir.
- **kitty terminalinde unicode giriş**: sembol tuşları basılırken (tap veya chord fark etmez)
  ASLA gerçek RAlt gönderilmiyor — Linux'ta `unicode` action Ctrl+Shift+U simüle ediyor,
  RAlt aynı anda basılı kalırsa bu enjekte edilen tuşlar AltGr katmanından geçip bozuluyor
  (kitty'de "emoji picker gibi bir şey anlık görünüp kayboluyor" olarak görünüyordu). AltGr+rakam
  kombosu (`4`=`$` gibi) için rakamlar ayrıca `defsrc`'e eklenip sym layer'da `(multi ralt N)`
  olarak tanımlandı — gerçek RAlt sadece rakam basıldığında gönderiliyor. Detay:
  `test-evidence/RESULTS.md` bölüm 11.
  Kendi sembollerini değiştirmek istersen `deflayer sym` satırındaki `(unicode X)`
  parantezlerinin içini değiştir. **Sakın `S-8`, `\`, `S-\` gibi US-keycode isimlerine dönme** —
  Türkçe Q layout'unda bunlar OS tarafından farklı karaktere çevriliyor (bkz.
  `test-evidence/RESULTS.md` bölüm 4, gerçek makinede tekrar üretilen bug).
