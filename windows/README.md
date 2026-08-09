# Windows kurulum (arkadaşının bilgisayarı)

1. Bu klasördeki `install-kanata.ps1` ve üst klasördeki `config.kbd` dosyasını aynı repo yapısıyla
   bilgisayara kopyala (ya da tüm repoyu indir).
2. PowerShell aç (admin gerekmez), `windows/` klasörüne git, çalıştır:
   ```
   powershell -ExecutionPolicy Bypass -File install-kanata.ps1
   ```
   Bu script:
   - GitHub'dan resmi kanata Windows release'ini indirir (`kanata_windows_gui_winIOv2_x64.exe` —
     sürücü kurulumu istemeyen, varsayılan low-level-hook modu),
   - `%LOCALAPPDATA%\kanata\` içine `kanata.exe` + `config.kbd` olarak yerleştirir,
   - oturum açılınca sessizce (pencere göstermeden) başlayan bir Task Scheduler görevi kurar.
3. Hemen şimdi başlatmak için (yeniden oturum açmayı beklemeden):
   ```
   Start-ScheduledTask -TaskName kanata
   ```
4. Test et: Caps Lock'a bas bırak → Escape gelmeli. Caps Lock'u basılı tutup **elini kaldırmadan**
   `t` sonra `w` bas → ikisi de Ctrl+tuş olarak gelmeli (örn. tarayıcıda yeni sekme aç/kapat).
   Önceki denemende ("elimi kaldırıp tekrar basmam gerekiyordu") bu tam olarak çalışmıyordu çünkü
   muhtemelen `tap-hold` kullanılmıştı — bu config `tap-hold-press` kullanıyor, bkz.
   `../test-evidence/RESULTS.md` bölüm 1 (kök neden + kanıt).

## Manuel mod (oturum açılışında otomatik başlamasın istiyorsan)

`install-kanata.ps1` yerine (veya onun yanında) `run-kanata.bat`'ı kullan:

1. `run-kanata.bat`'a çift tıkla.
2. İlk çalıştırmada kanata'yı `%LOCALAPPDATA%\kanata-manual\` içine indirir (tty sürümü —
   konsol penceresine bağlı çalışır), `config.kbd`'yi kopyalar, çalıştırır.
3. Açılan cmd penceresi kanata'nın kendisidir. **Pencereyi kapatırsan (veya içinde Ctrl+C
   basarsan) kanata durur.** Task Scheduler'a hiçbir kayıt yapmaz, oturum açılışını etkilemez.
4. Bir daha çalıştırmak istediğinde yine çift tıkla — ikinci seferden sonra tekrar indirmez
   (`kanata.exe` zaten klasörde).
5. Tamamen kaldırmak istersen `%LOCALAPPDATA%\kanata-manual\` klasörünü sil.

`install-kanata.ps1` ile kurduysan ve otomatik başlamasını istemiyorsan, onu şu şekilde
kaldır: `windows/uninstall-kanata.ps1` çalıştır (aşağıya bak).

## Sorun giderme

- **AltGr / sağ Alt tuşu tuhaf davranıyor**: config'te zaten `windows-altgr add-lctl-release`
  açık. Hâlâ sorun varsa (özellikle GWSL/VcXsrv gibi WH_KEYBOARD_LL kullanan uygulamalarda)
  sembol-layer tetikleyicisini `ralt` yerine başka bir tuşa taşı (`config.kbd` içinde `defalias`
  altındaki `osym` satırının bağlı olduğu tuşu `defsrc`/`deflayer` içinde değiştir).
- **Admin uygulamasında (ör. bir admin olarak açılmış program) kanata çalışmıyor**: Task
  Scheduler görevini admin yetkisiyle çalışacak şekilde ayarla (`install-kanata.ps1` içindeki
  yorumdaki notu oku) ya da görevi manuel "Run with highest privileges" işaretle.
- **Kaldırmak/geri almak istersen** (Task Scheduler kurulumunu tamamen söker, kurulum
  klasörünü de siler):
  ```
  powershell -ExecutionPolicy Bypass -File uninstall-kanata.ps1
  ```
