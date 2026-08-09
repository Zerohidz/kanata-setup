# Test kanıtı — kanata_simulated_input (resmi kanata test aracı)

Araç: `kanata_simulated_input` (kanata repo'sunda `simulated_input/` crate'i, kaynaktan derlendi).
Bu, kanata'nın kendi test suite'inin kullandığı **resmi** simülasyon motoru — gerçek klavyeye
ya da gerçek input cihazına ihtiyaç duymadan config'i, verilen tuş basma/bırakma dizisine göre
gerçek kanata state machine'i çalıştırarak sonucu üretir. Config dosyası olduğu gibi (`config.kbd`)
kullanıldı, hiçbir sadeleştirme yapılmadı.

## 1. caps basılı tut, t sonra w bas (arkadaşın Windows'ta yaşadığı sorunun testi)

Girdi (`caps_ctrl_chord.txt`): `d:caps t:10 d:t t:10 u:t t:10 d:w t:10 u:w t:10 u:caps t:50`
(caps bas, 10ms sonra t bas-bırak, 10ms sonra w bas-bırak, sonra caps bırak — elden caps hiç kalkmıyor)

**`tap-hold-press` ile (config.kbd'deki gerçek ayar) — DOĞRU:**
```
out:↓LCtrl
out:↓T
out:↑T
out:↓W
out:↑W
out:↑LCtrl
```
Ctrl, caps basılı kaldığı sürece aralıksız basılı kalıyor. `ctrl+t` sonra `ctrl+w`, elden caps
kalkmadan çalışıyor.

**Aynı senaryo eski `tap-hold` ile (arkadaşın muhtemel Windows config'i) — BOZUK, tekrar üretildi:**
```
out:↓Escape
out:↓T
out:↑T
out:↓W
out:↑W
out:↑Escape
```
`tap-hold`, hold-time (200ms) dolmadan gelen kesintiyi (t basışı) hold olarak saymıyor,
tap (Escape) olarak çözüyor. Yani `t` caps'ten hemen sonra basılırsa ctrl değil Escape+t çıkıyor —
arkadaşının "elimi kaldırıp tekrar basmam gerekiyordu" dediği şey birebir bu: yeterince yavaş
basarsa (200ms+) hold tetikleniyordu, hızlı basınca tap'e düşüyordu. **Kök neden: yanlış tap-hold
varyantı.** `tap-hold-press` kesinti anında hold'u erken tetikler, bu sorunu ortadan kaldırır.

## 2. caps tek başına tap (esc bekleniyor)

Girdi: `d:caps t:5 u:caps t:50`
```
out:↓Escape
out:↑Escape
```
Doğru.

## 3. caps tek başına basılı tut, kimse kesmiyor (lctl bekleniyor)

Girdi: `d:caps t:300 u:caps t:50`
```
out:↓LCtrl
out:↑LCtrl
```
Doğru.

## 4. Sembol layer one-shot: ralt tap, sonra 800ms içinde 'a' bas → '*' bekleniyor

**İlk versiyon (`S-8` action) — BOZUK, gerçek makinede tekrar üretildi:** kanata `S-8` gibi
US-keycode isimlerini scancode olarak gönderiyor; OS Türkçe Q layout'unda o scancode'u
`(`, `,`, `é`, `"` gibi farklı karakterlere çeviriyor (test: `a s d f j k` sırasıyla
`( * , ; é "` üretti — hiçbiri istenen `* - \ | ~ \`` değil). **Kök neden: layout-bağımlı
keycode action kullanmak.** simulated_input aracı bunu göstermiyordu çünkü o da scancode
seviyesinde çalışıp OS layout çevirisini simüle etmiyor — hata gerçek klavyede ortaya çıktı.

**Fix: `(unicode c)` action** — layout'tan bağımsız, doğrudan karakteri gönderir.

Girdi (`oneshot_sym.txt`, altı tuş ayrı ayrı ralt-tap ile test edildi):
`d:ralt u:ralt t:50 d:a u:a t:50` (aynısı s/d/f/j/k için tekrarlandı)
```
outU:*     ;; a
outU:-     ;; s
outU:\     ;; d
outU:|     ;; f
outU:~     ;; j
outU:`     ;; k
```
Doğru — `outU:` (unicode output), scancode değil, doğrudan karakter gönderiyor; Türkçe Q
layout'unda da aynı sonucu verir.

## 5. Sembol layer one-shot timeout: ralt tap, 900ms bekle (800ms limitini aş), sonra 'a' bas → düz 'a' bekleniyor

Girdi (`oneshot_timeout.txt`): `d:ralt t:5 u:ralt t:900 d:a t:5 u:a t:50`
```
out:↓A
out:↑A
```
Doğru — timeout dolunca layer kendiliğinden kapanıyor, 'a' harfi olarak basılıyor.

## 6. ralt basılı tutup AltGr kombosu (AltGr+4=$, AltGr+3=# bozulmasın)

**İlk versiyon — BOZUK, kullanıcı fark etti:** `osym` alias'ı `(one-shot ... (layer-while-held sym))`
idi, yani `ralt`'a her basışta kanata onu tamamen yutup layer tetikleyicisine çeviriyordu —
gerçek AltGr sinyali hiç OS'e gitmiyordu. `ralt` basılı tutup `4`/`3` basmak normal AltGr+4=$,
AltGr+3=# yerine sembol-layer davranışına giriyordu. **Kök neden: ralt'ı defsrc'e alıp tek bir
one-shot action'a bağlamak, orijinal AltGr fonksiyonunu tamamen ortadan kaldırıyor.**

**Fix:** `osym` artık `tap-hold-press` — tap: sembol layer one-shot (değişmedi), hold: gerçek `ralt`.

Girdi A (`d:ralt u:ralt t:50 d:a u:a t:50` — tap, sembol beklenir):
```
outU:*
```
Girdi B (`d:ralt t:10 d:4 u:4 t:10 u:ralt t:50` — hold+4, gerçek AltGr+4 beklenir):
```
out:↓RAlt
out:↓Kb4
out:↑Kb4
out:↑RAlt
```
Doğru — hold durumunda gerçek RAlt gönderiliyor, OS bunu Türkçe layout'ta her zamanki gibi
AltGr+4=$ olarak yorumluyor. `tap-hold-press` sayesinde `4` tuşu ralt'ı kestiği an hold hemen
tetikleniyor, gecikme hissedilmiyor.

## 7. ralt basılı tutup a/s/d/f/j/k'e basmak (chord) — tap-then-release'e ek olarak

Kullanıcı isteği: sadece "tap-bırak-sonra-bas" değil, ralt'ı basılı tutarken de sembol
tuşuna basınca (chord, elden ralt kalkmadan) sembol çıksın istedi. Hold action
`(multi ralt (layer-while-held sym))` yapıldı — hem gerçek RAlt gönderiyor hem sym layer'ı
açıyor aynı anda; sym layer'da tanımsız tuşlar (numaralar gibi) ham geçtiği için RAlt hâlâ
basılı olduğundan OS AltGr kombolarını normal işliyor.

Girdi A (`d:ralt t:10 d:a u:a t:10 u:ralt t:50` — chord, sembol beklenir):
```
out:↓RAlt
outU:*
out:↑RAlt
```
Girdi B (`d:ralt t:10 d:4 u:4 t:10 u:ralt t:50` — chord, gerçek AltGr+4 beklenir):
```
out:↓RAlt
out:↓Kb4
out:↑Kb4
out:↑RAlt
```
Girdi C (`d:ralt u:ralt t:50 d:a u:a t:50` — eski tap-bırak-sonra-bas akışı, hâlâ çalışmalı):
```
outU:*
```
Üçü de doğru — chord da, eski tap-then-release akışı da, AltGr passthrough da aynı anda çalışıyor.

## 8. Sembol-parmak eşlemesi güncellendi (parmak gücüne göre sıklık sıralaması)

Kullanıcı sembol kullanım sıklığına göre parmak gücüne eşlemek istedi: `f`/`j` (işaret, en
güçlü) -> en sık kullanılanlar, `a` (serçe, en zayıf) -> en nadir. Sıralama (çok->az):
`-` `*` `\` `|` `~` `` ` ``. Eşleme: f=`-` j=`*` d=`\` k=`|` s=`~` a=`` ` ``.
(Bölüm 4/6/7'deki eski `a=* s=- d=\ f=| j=~ k=\`` eşlemesi artık geçerli değil, orada test
edilen mekanizma — `unicode` action, tap-hold-press, chord+AltGr — aynı kaldı, sadece hangi
tuşa hangi sembol atandığı değişti.)

Girdi (altı tuş ayrı ayrı ralt-tap ile):
```
outU:`     ;; a
outU:~     ;; s
outU:\     ;; d
outU:-     ;; f
outU:*     ;; j
outU:|     ;; k
```
Doğru — yeni sıralamayla eşleşiyor.

## 9. Sembol layer genişletildi: `_` `?` eklendi, sadece SOL EL index+orta parmak, j/k'ye deneme kopyası

Kullanıcı `_` ve `?`'yi de sıklık sıralamasına dahil etti, sonra sağ elin AltGr'yle aynı anda
zor kullanıldığını belirtti — tüm sembol tuşları SOL ELE (index+orta parmak, home+üst+alt satır)
taşındı: `defsrc` artık `e r t d f g v c j k` (10 tuş — `j`/`k` sağ elde ama `g`/`t`'nin birebir
kopyası, kullanıcı zamanla hangisinin daha iyi hissettirdiğine karar verecek).

Eşleme (zorluk kolay->zor: f,d home > r,e üst satır > v,c alt satır > g home-yan):
```
f = -   d = _   r = *   e = ?   v = \   c = |   g = ~   j = ~ (g'nin kopyası)   t = `   k = ` (t'nin kopyası)
```

Girdi (on tuş ayrı ayrı ralt-tap ile, sıra: e r t d f g v c j k):
```
outU:?   ;; e
outU:*   ;; r
outU:`   ;; t
outU:_   ;; d
outU:-   ;; f
outU:~   ;; g
outU:\   ;; v
outU:|   ;; c
outU:~   ;; j (g ile ayni)
outU:`   ;; k (t ile ayni)
```
Doğru. Ayrıca ralt basılmadan bu harflerin normal yazıda etkilenmediği doğrulandı
(`d:e u:e`, `d:g u:g`, `d:j u:j` → düz `E`/`G`/`J` çıktı, sembol layer devreye girmedi).

**Chord (basılı tutarken) ve tap (bırakıp-sonra-basarken) ikisi de yeni tuşlarda çalışıyor mu?**
Mekanizma (`osym` alias) tek, hangi tuşun sym layer'da olduğuna bakmıyor — otomatik tüm 10 tuşa
uygulanıyor. İki örnekle doğrulandı:

Chord `d:ralt t:10 d:d u:d t:10 u:ralt` (ralt basılıyken `d`, `_` beklenir):
```
out:↓RAlt
outU:_
out:↑RAlt
```
Chord `d:ralt t:10 d:k u:k t:10 u:ralt` (ralt basılıyken `k`, `` ` `` beklenir):
```
out:↓RAlt
outU:`
out:↑RAlt
```
Tap `d:ralt u:ralt t:50 d:c u:c` (ralt bırak-sonra `c`, `|` beklenir):
```
outU:|
```
Üçü de doğru.

## 10. `w` tuşu eklendi: `"` (çift tırnak)

`"` karakteri kanata parser'ının string delimiter'ıyla çakışıyor — `(unicode ")` ve
`(unicode \")` ikisi de "Unterminated string" parse hatası verdi. **Fix: hex notasyon**,
`(unicode U+0022)` (0022 = `"` karakterinin unicode codepoint'i). Parser kaynağı
(`parser/src/cfg/unicode.rs`) incelendi: `U+XXXX` formatını da kabul ediyor, quote çakışması
olmadan. (İlk denemede tetikleyici tuş `b` seçilmişti, kullanıcı sonra `w`'ye çevirdi — mekanizma
aynı, sadece hangi fiziksel tuş değişti.)

Tap `d:ralt u:ralt t:50 d:w u:w` (`"` beklenir):
```
outU:"
```
Chord `d:ralt t:10 d:w u:w t:10 u:ralt` (`"` beklenir):
```
out:↓RAlt
outU:"
out:↑RAlt
```
Ralt olmadan düz `d:w u:w` (`W` beklenir, sembol layer devreye girmemeli):
```
out:↓W
out:↑W
```
Üçü de doğru.

## 11. kitty'de "emoji picker gibi bir şey anlık görünüp kayboluyor" bug'ı — kök neden ve fix

Kullanıcı kitty terminalinde ralt basılı tutup sembol tuşuna basınca (chord, örn. AltGr+f) bir
overlay'in anlık görünüp kaybolduğunu bildirdi; tap ile sorun yoktu. Araştırma
(`docs/config.adoc` + kovidgoyal/kitty#7089): kanata Linux'ta `unicode` action için **Ctrl+Shift+U**
(IBus/kitty'nin kendi unicode-giriş yöntemi) simüle ediyor. Bizim chord tasarımımızda hold action
`(multi ralt (layer-while-held sym))` idi — sembol basılırken gerçek RAlt de fiilen basılı
kalıyordu. Kanata Ctrl+Shift+U + hex rakamları + Enter'ı art arda gönderirken, RAlt hâlâ basılı
olduğu için bu rakam tuşları da AltGr katmanından geçip yanlış karaktere dönüşüyordu — unicode-giriş
overlay'i beklediğini alamayınca iptal oluyordu (flash-vanish). Tap'te ralt hiç basılı tutulmadığı
için sorun yoktu. **Kök neden: unicode enjeksiyonu sırasında gerçek bir modifier tuşun (RAlt) da
basılı tutulması.**

**Fix:** `osym`'in hold action'ından `ralt`'ı tamamen çıkardım (artık tap ile hold aynı
`layer-while-held sym`'i açıyor, ikisi de RAlt'sız). AltGr+rakam kombosu (4=$ gibi) için rakamlar
(`1`-`0`) `defsrc`'e eklenip sym layer'da `(multi ralt N)` olarak tanımlandı — sadece rakam
basıldığında, sadece o an için gerçek RAlt gönderiliyor, sembol harflerinde asla.

Chord `d:ralt t:10 d:f u:f t:10 u:ralt` (RAlt event'i OLMADAN sadece unicode `-` beklenir):
```
outU:-
```
(Önceki versiyonda burada `out:↓RAlt ... out:↑RAlt` de vardı, şimdi tamamen yok — fix'in kanıtı.)

Chord `d:ralt t:10 d:4 u:4 t:10 u:ralt` (gerçek AltGr+4 hâlâ çalışmalı):
```
out:↓RAlt
out:↓Kb4
out:↑RAlt
out:↑Kb4
```
Ralt olmadan düz `4` (AltGr yok, sade rakam beklenir):
```
out:↓Kb4
out:↑Kb4
```
Tüm sembol harfleri (e r t d f g v c j k w) chord modunda tekrar test edildi — hepsi doğru
unicode çıktı verdi, hiçbirinde RAlt event'i yok. Doğru.

## 12. `q`/`-`/`[`/`,` AltGr passthrough + `s`/`a` parantez

**Bulunan yeni regresyon:** `ralt`'ın hold action'ından gerçek RAlt'ı tamamen kaldırınca (bölüm
11'deki fix), sadece rakamlar değil, Türkçe klavyenin TÜM diğer AltGr kombolarının bozulduğu
ortaya çıktı — kullanıcı `AltGr+q` (normalde `@`) çalışmadığını fark etti. Kök neden aynı:
`ralt` `defsrc`'e alınıp yeniden tanımlandığı için, listelenmeyen hiçbir tuş artık gerçek RAlt
görmüyor. **Fix:** rakamlarla aynı desen — `q` (`@`), `-` (fiziksel "*" tuşu), `[` (`ü`), `,`
tuşları da `defsrc`'e eklenip sym layer'da `(multi ralt X)` olarak explicit korundu.

**Ek:** home-row'da boş kalan `s`/`a` tuşlarına önce parantez atanmıştı, sonra kullanıcı vazgeçip
onun yerine zaten var olan sembollerin bir kopyasını daha istedi: `s`=`~` `a`=`` ` `` (g/t/j/k
ile aynı — artık `~` üç, `` ` `` üç farklı tuşta, hangisi en rahat hangi elde/parmakta karar
verilecek zamanla).

Chord `s`/`a` (`~`/`` ` `` beklenir):
```
outU:~
outU:`
```
Chord `q`/`-`/`[`/`,` (gerçek AltGr passthrough beklenir, dört ayrı test):
```
out:↓RAlt  out:↓Q       out:↑RAlt  out:↑Q
out:↓RAlt  out:↓Minus   out:↑RAlt  out:↑Minus
out:↓RAlt  out:↓LBracket out:↑RAlt out:↑LBracket
out:↓RAlt  out:↓Comma   out:↑RAlt  out:↑Comma
```
Ralt olmadan düz `s a q - [ ,` (hiçbiri etkilenmemeli):
```
out:↓S out:↑S  out:↓A out:↑A  out:↓Q out:↑Q  out:↓Minus out:↑Minus
out:↓LBracket out:↑LBracket  out:↓Comma out:↑Comma
```
Regresyon: caps chord (bölüm 1), caps tap, caps hold-alone tekrar çalıştırıldı — hepsi hâlâ
doğru. Tüm testler geçti.

## Doğrulama komutu (tekrar çalıştırmak için)

```bash
SIMBIN=<repo>/target/release/kanata_simulated_input
kanata --cfg config.kbd --check   # syntax doğrulama (gerçek kanata binary)
$SIMBIN --cfg config.kbd --sim test-evidence/caps_ctrl_chord.txt
$SIMBIN --cfg config.kbd --sim test-evidence/caps_tap.txt
$SIMBIN --cfg config.kbd --sim test-evidence/caps_hold_alone.txt
$SIMBIN --cfg config.kbd --sim test-evidence/oneshot_sym.txt
$SIMBIN --cfg config.kbd --sim test-evidence/oneshot_timeout.txt
```
