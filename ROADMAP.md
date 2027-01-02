## 2027-01-02 — CI lint coverage
- [x] Added the existing `npm run lint` script to the `AquaFlow CI` validation job after dependency installation and before type-check/build, so lint regressions are checked on pushes and pull requests to `main`.
- [ ] Confirm the new workflow run completes successfully; existing CI previously ran TypeScript and production build but did not invoke the lint script.
**Test status:** Workflow YAML change reviewed against the existing package script and CI job; no local lint, TypeScript, or production build was run in this automation turn.

## 2027-01-01 — RLS inventory no-policy diagnostic
- [x] Fixed `policy_mode` so relations with no policy report `(no policy)` instead of being misleadingly labeled `RESTRICTIVE`; actual restrictive policies remain unchanged.
- [ ] Re-run the read-only inventory in the target Supabase SQL Editor and review tables with no policies separately from tables with restrictive policies.
**Test status:** Change reviewed statically against the LEFT JOIN behavior; not executed against PostgreSQL/Supabase in this run.

## 2026-12-30 — Tenant composite FK enforcement semantics audit
- [x] Added a read-only companion audit for the expected 23 tenant composite foreign keys; it reports missing/mismatched constraints and exposes actual DEFERRABLE, INITIALLY DEFERRED, MATCH type, and validation flags.
- [ ] Run in the target Supabase SQL Editor; review all findings before considering FK validation or data remediation.
**Test status:** SQL reviewed statically against the 23-name inventory in the existing relationship audit; not executed on PostgreSQL/Supabase in this run.

## 2026-12-27 — Tenant RLS policy inventory diagnostics
- [x] Added a read-only catalog inventory for the 14 tenant-scoped tables, showing RLS enabled/forced flags and each policy's command, mode, role set, USING expression, and WITH CHECK expression. Tables with no policies remain visible in the report.
- [ ] Run the inventory in the target Supabase SQL Editor and review write-policy coverage; this report is diagnostic and does not prove runtime isolation.
**Test status:** SQL reviewed statically for catalog joins and output fields; not executed against PostgreSQL/Supabase in this run.

## 2026-12-23 — Task assignment unique-index audit precision
- [x] Read-only catalog audit now rejects expression indexes and indexes with INCLUDE columns when checking the expected plain unique key on `profiles(id, company_id)`; it also reports the actual index DDL via `pg_get_indexdef` to aid diagnosis.
- [ ] Run the catalog audit in the target Supabase SQL Editor and review the real index definition/constraint validation state.
**Test status:** Statically checked against migration `20261127090000_enforce_task_assignment_tenant.sql`; SQL not executed against PostgreSQL/Supabase in this run.

## 2026-12-22 — Task assignment catalog audit: actual definition diagnostics
- [x] Read-only catalog report now includes actual index/FK child columns, actual FK reference columns/table, and actual deferrability/MATCH flags alongside expected values and status, making `MISMATCHED` results diagnosable from one report.
- [ ] Run the updated catalog audit in the target Supabase SQL Editor and confirm actual definitions and validation state.
**Test status:** Reviewed statically against the existing migration/catalog query; not executed against PostgreSQL/Supabase in this run.

## 2026-12-19 — Task assignment audit: bağımsız bulgu bayrakları
- [x] Read-only audit satırlarına bağımsız boolean bayraklar eklendi: eksik assignee profili, task tenant NULL, mevcut assignee profil tenant NULL ve cross-tenant atama. Böylece öncelikli `issue_type` tek bir koşulu seçse bile aynı satırdaki ikincil sorunlar kaybolmuyor.
- [ ] Audit hedef Supabase ortamında çalıştırılmalı; dönen tüm bulgular manuel incelenmeli.
- [ ] Bulgular temizlenmeden `tasks_assignee_company_fk` için VALIDATE veya veri düzeltmesi yapılmamalı.
**Test durumu:** SQL, GitHub dosyasındaki önceki LEFT JOIN/WHERE koşullarıyla statik olarak gözden geçirildi; PostgreSQL/Supabase çalıştırması yapılmadı.

# AquaFlow — Ürün ve Yazılım Geliştirme Yol Haritası

## 2026-12-12 — İlişkisel audit görünürlüğü
- [x] Composite tenant FK audit raporu artık beklenen 23 constraint envanterinden üretiliyor; constraint eksikse sessizce listeden kaybolmak yerine `MISSING` gösteriliyor.
- [x] Constraint durumu public şema + child tablo + constraint adı ile eşleştiriliyor; `VALIDATED` / `NOT VALIDATED` ayrımı korunuyor.
- [ ] Bu raporu Supabase SQL Editor'da çalıştırıp gerçek sonuçları incele; henüz canlı veritabanı sonucu alınmadı.


Bu belge, AquaFlow'un ilk prototipten güvenilir bir satış ve operasyon yönetim platformuna dönüşmesi için izlenecek planı gösterir. Tamamlandı olarak işaretlenen maddeler repo içinde temel uygulama/arayüz veya şema düzeyinde mevcut olabilir; `[x]` işaretleri tek başına canlı ortamda test edildiği anlamına gelmez. Test gerektiren maddeler ayrıca not edilmiştir.


## Son doğrulanan otomasyon sonucu

- [x] 2026-12-05: GitHub Actions `AquaFlow CI` doğrulandı; commit `165d96e220ae659b1e8333ee9708013914e94e92` için push tetiklemeli iki CI çalışması da başarılı tamamlandı. İlk çalışmanın `validate` job'unda bağımlılık kurulumu ve Next.js production build adımları başarılı.
- [ ] Supabase üzerinde tenant/RLS katalog kontrolü ve ilişkisel audit henüz çalıştırılmadı; canlı veritabanı doğrulaması bekliyor.

## Geliştirme stratejisi

Önce baştan sona çalışan temel iş akışını oluşturacağız. İlk hedef; **müşteri → sözleşme → sevkiyat planı → gerçekleşen sevkiyat → belge** sürecini çalışır hale getirmek. Finans, görevler ve raporlama bu sağlam kayıtların üzerine eklenecek.

---

## Faz 0 — Proje tanımı ve repo temeli
**Durum: Devam ediyor**

### Yapılacaklar
- [x] Proje amacı ve ilk kapsamı tanımlandı
- [x] Ana modüller belirlendi
- [x] Statik dashboard prototipi hazırlandı
- [x] GitHub reposu ve dokümantasyon oluşturuldu
- [x] Teknoloji ve canlıya alma yöntemi kararlaştırıldı: Supabase backend + Firebase Hosting/Next.js yayın
- [ ] Proje klasör yapısı ve geliştirme standartları oluşturulacak
- [ ] Ortam ayarları ve gizli bilgiler yönetimi kurulacak
- [ ] Uygun lint, format ve test altyapısı kurulacak
- [ ] Commit ve iş takibi standartları belirlenecek

### Tamamlanma kriterleri
- Teknoloji kararları belgelenmiş olmalı.
- Geliştirme ortamı yeniden kurulabilir olmalı.
- Proje klasör yapısı hazır olmalı.
- Prototip ve proje kapsamı repo içinde yer almalı.


## Faz 0.5 — Hosting ve yayın mimarisi
**Durum: Karar verildi; yapılandırma ve yayın henüz yapılmadı**

### Mimari kararı
- [x] Supabase PostgreSQL veritabanı korunacak
- [x] Supabase Auth korunacak
- [x] Supabase Storage dosya depolama için korunacak
- [x] Web yayın altyapısı Firebase tarafında olacak
- [ ] Next.js 15 uygulaması için Firebase'in uygun hosting yaklaşımı (App Hosting/Frameworks entegrasyonu) doğrulanacak
- [ ] Firebase projesi oluşturulacak ve repo ile bağlanacak
- [ ] Firebase yayın yapılandırması eklenecek
- [ ] Supabase ortam değişkenleri Firebase yayın ortamında güvenli şekilde tanımlanacak
- [ ] Preview/test yayını alınacak
- [ ] Auth, Storage, RLS ve tüm kritik iş akışları yayın ortamında test edilecek
- [ ] Production yayını ve domain bağlantısı yapılacak

### Tamamlanma kriterleri
- Next.js uygulaması seçilen Firebase hosting çözümünde başarıyla yayınlanmalı.
- Supabase oturum, veritabanı ve dosya erişimi canlı ortamda çalışmalı.
- Gizli anahtarlar repo içine konulmamalı.
- Şirket izolasyonu ve yetkilendirme yayın ortamında test edilmeli.

---
## Faz 1 — Güvenli uygulama altyapısı
**Öncelik: Kritik**

### Yapılacaklar
- [x] Kullanıcı girişi ve oturum sistemi (Supabase Auth arayüzü)
- [x] Şirket/tenant veri modeli (şema mevcut)
- [ ] Kullanıcı ve şirket üyelik yapısı
- [x] İlk rol ve yetki sistemi (temel rol alanı ve kullanıcı yönetimi mevcut; kapsamlı kontrol tamamlanmadı)
- [ ] Sunucu tarafında yetki kontrolü
- [ ] Şirket verilerinin birbirinden izolasyonu ve testleri
- [x] Ana uygulama ekranı, menüler ve responsive yapı (arayüz düzeyinde)
- [ ] Hata yönetimi ve log altyapısı
- [ ] Veritabanı şema ve migration yaklaşımı
- [ ] Belge dosyalarının saklanacağı altyapı

### İlk roller (gerektiğinde değiştirilecek)
- Şirket yöneticisi
- Yönetici/manager
- Personel
- Sadece görüntüleme yetkisi (gerektiğinde)

### Tamamlanma kriterleri
- Kullanıcı giriş yapabilmeli.
- Kullanıcı açıkça tanımlanmış bir şirket hesabına bağlı olmalı.
- Şirket verilerine erişim sunucu tarafında kontrol edilmeli.
- Ana uygulama iskeleti çalışmalı.
- Şirket izolasyonu testleri geçmeli.

## Faz 2 — Müşteri yönetimi
**Öncelik: Yüksek**

### Yapılacaklar
- [x] Müşteri listesi, arama ve filtreler (arayüz mevcut; tamamlanma kriterleri henüz doğrulanmadı)
- [x] Müşteri oluşturma, düzenleme ve görüntüleme (arayüz mevcut; test edilmedi)
- [ ] Müşteri yetkilileri/iletişim kişileri
- [ ] Ülke ve müşteri sınıflandırması
- [x] Müşteri notları (alan mevcut)
- [ ] İşlem geçmişi altyapısı
- [ ] Müşteri profilinde ticari, operasyon, belge ve finans alanları
- [x] Excel/CSV ile müşteri içe aktarma (eşleştirme/önizleme ve aktarım arayüzü mevcut; test edilmedi)
- [ ] Müşteri verilerini dışa aktarma

### Tamamlanma kriterleri
- Müşteriler oluşturulabilmeli, düzenlenebilmeli, aranabilmeli ve içe aktarılabilmeli.
- Müşteri profili ilişkili kayıtların merkezi olmalı.
- İçe aktarma hataları kullanıcıya anlaşılır şekilde gösterilmeli.

## Faz 3 — Ürün kataloğu, teklifler ve siparişler
**Öncelik: Yüksek**

### Yapılacaklar
- [ ] Ürün ve özellik kataloğu
- [ ] Tür, boy/kalibre alanları (gerektiğinde yapılandırılabilir)
- [ ] Birimler ve miktar doğrulama
- [ ] Fiyat ve para birimi alanları
- [x] Teklif oluşturma ve durumları (arayüz mevcut; test edilmedi)
- [x] Teklif takip sistemi (temel durum takibi mevcut; test edilmedi)
- [x] Sipariş kayıtları (arayüz mevcut; test edilmedi)
- [ ] Tekliften siparişe dönüşüm
- [ ] Ticari kayıt geçmişi

### Tamamlanma kriterleri
- Teklif ve siparişler müşteri ve ürünlerle bağlantılı olmalı.
- Ticari bilgiler sözleşme oluştururken kullanılabilmeli.
- Miktar ve para birimi verileri tutarlı tutulmalı.

## Faz 4 — Sözleşme yönetimi ve sevkiyat planı
**Öncelik: Kritik — İlk uçtan uca iş akışı**

### Yapılacaklar
- [x] Sözleşme oluşturma ve düzenleme (arayüz mevcut; test edilmedi)
- [x] Sözleşme numarası ve durumu (temel alanlar mevcut; test edilmedi)
- [ ] Sözleşme tarafları ve ticari şartlar
- [ ] Ürün, boy, miktar ve fiyat
- [ ] Para birimi
- [ ] Sözleşme tarihleri ve şartları
- [ ] Sözleşme içindeki sevkiyat takvimi
- [ ] Bir sözleşmeye birden fazla sevkiyat planı ekleme
- [ ] Sözleşme belgeleri
- [ ] Sözleşme özeti ve gerçekleşme takibi
- [ ] Sözleşmedeki planlardan otomatik sevkiyat kayıtları oluşturma/bağlama
- [ ] Aynı planın yanlışlıkla iki kez oluşturulmasını önleme
- [ ] Tarih veya miktar değişikliklerinin geçmişini koruma

### Tamamlanma kriterleri
- Bir sözleşmeye birden fazla planlı sevkiyat girilebilmeli.
- Planlar tekrar manuel giriş gerektirmeden sevkiyat ekranına yansıtılmalı.
- Sözleşme toplamları ve gerçekleşme özeti tutarlı olmalı.
- Plan değişiklikleri takip edilebilmeli.

## Faz 5 — Sevkiyat operasyonları
**Öncelik: Kritik**

### Yapılacaklar
- [x] Sevkiyat plan listesi ve takvimi (liste arayüzü mevcut; takvim kapsamı ayrıca doğrulanmalı)
- [ ] Müşteri, tarih, durum ve ülke filtreleri
- [ ] Sevkiyat detay ekranı
- [ ] Sevkiyat kontrol listesi
- [ ] Hazırlık durumları
- [x] Gerçekleşen sevkiyat tarihi ve miktarı (şema/arayüz alanları mevcut; test edilmedi)
- [ ] Planlanan-gerçekleşen karşılaştırması
- [x] Sevkiyat notları (alan mevcut)
- [ ] Sevkiyat belgeleri ve dosyaları
- [ ] Sevkiyat işlem geçmişi
- [ ] Sözleşme sevkiyat gerçekleşme özeti
- [ ] Geciken, yaklaşan ve tamamlanan sevkiyat göstergeleri

### Önerilen ilk durum akışı
Planlandı → Hazırlanıyor → Hazır → Sevk edildi → Tamamlandı

Durum isimleri gerçek operasyonla karşılaştırılarak netleştirilecek.

### Tamamlanma kriterleri
- Sevkiyat müşteri ve gerekiyorsa sözleşmeyle bağlı olmalı.
- Planlanan ve gerçekleşen değerler ayrı tutulmalı.
- Belgeler ve kontrol listesi sevkiyat ekranından erişilebilir olmalı.
- Durum ve geçmiş takip edilebilmeli.

## Faz 6 — Belge yönetimi
**Öncelik: Yüksek**

### Yapılacaklar
- [x] Merkezi belge listesi (arayüz mevcut; test edilmedi)
- [x] Belge kategorileri (alan mevcut; test edilmedi)
- [ ] Belgeleri müşteri, sözleşme ve sevkiyata bağlama
- [ ] Belge bilgileri (tarih, kategori, yükleyen, ilişkili kayıtlar)
- [ ] Arama ve filtreleme
- [x] Güvenli belge erişimi (Storage bucket/policy taslağı mevcut; doğrulanmadı)
- [ ] Sözleşme/sevkiyat belge kontrol listesi
- [ ] Dosya sürüm takibi yaklaşımı
- [ ] Uygun dosyalarda indirme ve önizleme
- [ ] Belge şablonları
- [ ] Şablonlar netleştikten sonra temel proforma/belge oluşturma

### Tamamlanma kriterleri
- Belgeler merkezi listeden veya ilişkili kayıtlardan bulunabilmeli.
- Dosya erişimi şirket ve kullanıcı yetkilerine uymalı.
- Belgeler kategorize edilip kayıtlarla ilişkilendirilebilmeli.

## Faz 7 — Finans ve alacak takibi
**Öncelik: Yüksek**

### Yapılacaklar
- [x] Finans kayıtları (arayüz mevcut; test edilmedi)
- [ ] Sözleşme/sevkiyat tutar özetleri
- [x] Ödemeler ve ödeme tarihleri (arayüz/şema mevcut; test edilmedi)
- [ ] Ödemelerin ilgili sözleşmelere bağlanması (gerektiğinde)
- [ ] Avans kayıtları
- [x] Kalan bakiye hesaplama (arayüz hesaplamaları mevcut; doğrulanmadı)
- [x] Vade tarihleri (alan/arayüz mevcut; test edilmedi)
- [ ] Gecikme durumu ve uyarılar
- [ ] Çoklu para birimi ve gerektiğinde açık kur yönetimi
- [ ] Müşteri bakiye ekranı
- [ ] Ödeme geçmişi
- [ ] Finans verilerini dışa aktarma

### Tamamlanma kriterleri
- Ödeme kayıtları ve kalan tutarlar anlaşılır ve izlenebilir olmalı.
- Vadesi yaklaşan ve geciken ödemeler görülebilmeli.
- Para birimi kuralları belgelenmeli.
- Modül resmi muhasebe değil, operasyonel finans takibi olarak kalmalı.

## Faz 8 — Ajanda, görevler, hatırlatmalar ve iletişim geçmişi
**Öncelik: Orta-Yüksek**

### Yapılacaklar
- [x] Görevler (oluşturma, durum değiştirme ve filtreler; test edilmedi)
- [ ] Görev atama
- [ ] Görev öncelikleri ve durumları
- [x] Son tarihe göre sıralama ve gecikmiş görev görünürlüğü (arayüz; test edilmedi)
- [ ] Son tarihler için otomatik hatırlatmalar
- [ ] Ortak ve kişisel ajanda
- [ ] Müşteri takip kayıtları
- [ ] İletişim notları
- [ ] Müşteri, sözleşme ve sevkiyata bağlı görevler
- [ ] Bildirim merkezi
- [ ] İşlem geçmişi

### Tamamlanma kriterleri
- Takip işleri atanıp izlenebilmeli.
- Görevler ilgili kayıtlara bağlı olmalı.
- Yaklaşan ve geciken işler görünür olmalı.

## Faz 9 — Dashboard ve raporlama
**Öncelik: Orta-Yüksek**

### Yapılacaklar
- [x] Gerçek verilerle çalışan dashboard (Supabase veri bağlantısı mevcut; doğrulanmadı)
- [x] Görev sayısının sınırlı liste yerine toplam kayıt sayısından hesaplanması (kod düzeyinde düzeltildi; test edilmedi)
- [x] Finans açık bakiye hesaplamasının mevcut payments şemasındaki amount/status alanlarına uyarlanması (kod düzeyinde düzeltildi; test edilmedi)
- [ ] Satış özeti ve trendler
- [ ] Sevkiyat özeti
- [ ] Yaklaşan sevkiyat paneli
- [ ] Sevkiyat gerçekleşme ve fark analizi
- [ ] Müşteri performansı
- [ ] Ülke/pazar raporları
- [ ] Ürün/boy raporları
- [ ] Alacak ve gecikmiş ödeme özetleri
- [ ] Tarih filtreleri
- [ ] Dışa aktarılabilir raporlar

### Tamamlanma kriterleri
- Dashboard göstergeleri gerçek kayıtlardan hesaplanmalı.
- Raporların tanımları ve filtreleri açık olmalı.
- Dışa aktarılan sonuçlar ekrandaki verilerle tutarlı olmalı.

## Faz 10 — İçe/dışa aktarma ve kullanım kalitesi
**Öncelik: Orta**

### Yapılacaklar
- [x] Excel/CSV içe aktarma altyapısı (müşteri içe aktarımı mevcut; test edilmedi)
- [x] İçe aktarma eşleştirme ve doğrulama (temel eşleştirme/önizleme mevcut; test edilmedi)
- [x] Yinelenen kayıt kontrolü (müşteri aktarımında şirket bazlı; test edilmedi)
- [ ] Önizleme ve hata raporu
- [ ] Excel/CSV dışa aktarma
- [ ] PDF/yazdırma uyumlu raporlar
- [ ] Boş, yükleniyor ve hata ekranları
- [ ] Mobil uyum
- [ ] Erişilebilirlik ve kullanım kolaylığı kontrolü
- [ ] Performans incelemesi

### Tamamlanma kriterleri
- Kullanıcı verileri güvenli şekilde içe aktarabilmeli ve dışa çıkarabilmeli.
- İçe aktarma hataları sessizce veri bozulmasına veya kayıtların çoğalmasına neden olmamalı.
- Ana ekranlar masaüstü ve mobil boyutlarda kullanılabilmeli.

## Faz 11 — Otomasyonlar ve entegrasyonlar
**Öncelik: Sonraki aşamalar**

### Planlanan özellik adayları
- [ ] Otomatik hatırlatmalar
- [ ] Sevkiyat ve ödeme tarihlerine bağlı bildirimler
- [ ] E-posta entegrasyonu (değerlendirilecek)
- [ ] Takvim entegrasyonu (değerlendirilecek)
- [ ] Mesajlaşma entegrasyonları (değerlendirilecek)
- [ ] Otomatik belge üretimi
- [ ] İş akışı kuralları

### Tamamlanma kriterleri
- Otomasyonlar güvenilir, yönetilebilir ve kayıt altına alınabilir olmalı.
- Hatalar görünür olmalı ve yeniden denenebilmeli.
- Entegrasyonlar yetki kontrollerini atlamamalı.

## Faz 12 — AI destekli özellikler
**Öncelik: Daha sonra; ilk geliştirme kapsamı değil**

### Özellik adayları
- [ ] Sözleşme PDF'lerinden veri çıkarma/OCR
- [ ] Çıkarılan sözleşme bilgilerini önerme
- [ ] Belge sınıflandırma
- [ ] Doğal dille arama
- [ ] Rapor özetleri
- [ ] Veri girişine yardımcı özellikler

### Güvenlik ve kontrol ilkeleri
- AI çıktısı, ana kayıtları değiştirmeden önce kullanıcı tarafından kontrol edilebilmeli.
- Mümkün olduğunda çıkarılan verinin kaynağı ve güven düzeyi tutulmalı.
- AI, sözleşme, sevkiyat veya finans verilerini sessizce değiştirmemeli.

## Faz 13 — SaaS'a hazır hale getirme
**Öncelik: İç kullanım süreçleri doğrulandıktan sonra**

### Yapılacaklar
- [ ] Yeni şirket hesabı açma süreci
- [ ] Şirket ayarları
- [ ] Kullanıcı davetleri ve yönetimi
- [ ] Yetki özelleştirme
- [ ] Abonelik ve ücretlendirme modelini değerlendirme
- [ ] Şirket bazlı yapılandırmalar
- [ ] Sistem izleme
- [ ] Yedekleme ve geri yükleme testleri
- [ ] Güvenlik incelemesi
- [ ] Kullanım ve destek süreçleri dokümantasyonu

### Tamamlanma kriterleri
- Yeni şirket, manuel veritabanı işlemleri gerektirmeden sisteme dahil edilebilmeli.
- Şirketler arası veri izolasyonu bağımsız olarak test edilmeli.
- Operasyon ve güvenlik prosedürleri belgelenmeli.

## Her fazda uygulanacak ortak kontroller

- [ ] Güvenlik ve yetki incelemesi
- [ ] Şirket izolasyonu kontrolü
- [ ] Veri doğrulama ve hata ekranları
- [ ] İşlem geçmişi değerlendirmesi
- [ ] Mobil uyum
- [ ] Kritik iş mantığı için testler
- [ ] Dokümantasyon güncellemesi
- [ ] Gizli bilgiler repo içine eklenmemeli
- [ ] İş mantığı mümkün olduğunca arayüzden ayrı tutulmalı

## İlk yapılacak işler

1. Teknoloji ve canlıya alma kararlarını netleştirmek.
2. Repo içindeki çalışma yapısını oluşturmak.
3. Güvenli şirket ve kullanıcı altyapısını geliştirmek.
4. Müşteri yönetimini geliştirmek.
5. Sözleşme oluşturma ve sevkiyat planı bağlantısını kurmak.
6. Sevkiyat planlama ve gerçekleşme modülünü geliştirmek.
7. Belgeleri bu kayıtlara bağlamak.

---

**Roadmap güncelleme kuralı:** Bir özellik yalnızca gerçekten geliştirilip tamamlanma kriterlerini karşılıyorsa tamamlandı olarak işaretlenir. Öncelikler gerçek operasyon ihtiyaçlarına göre değişebilir.

## Firebase App Hosting ön hazırlığı (2026-11-25)
- [x] Next.js 15 için Firebase App Hosting config taslağı (apphosting.yaml) eklendi; ortam değerleri backend ayarlarından sağlanmalı.
- [x] GitHub Actions build doğrulama workflow taslağı eklendi.
- [ ] Firebase App Hosting backend oluşturulmalı ve GitHub repo bağlanmalı.
- [ ] Supabase URL ve anon key Firebase App Hosting ortamına eklenmeli.
- [ ] CI build sonucu repo ortamında doğrulanmalı.
- [ ] Preview deployment ve oturum/DB/Storage akışları test edilmeli.


## Super-admin ilk ekran (2026-11-25)
- [x] Platform super-admin dashboard tenant sorgularından ayrıştırıldı; super-admin `/admin/companies` ekranına yönlendirilir.
- [x] Super-admin şirket ve ilk şirket yöneticisi oluşturma ekranı eklendi (mevcut `superadmin-create-company` Edge Function kullanılır).
- [ ] Canlı ortamda Edge Function deployment ve şirket oluşturma akışı doğrulanmalı.
- [ ] Şirket listeleme, durumu ve detay yönetimi sonraki iterasyonda eklenecek.


## Super-admin panel genişletme (2026-11-25)
- [x] Platform genel bakış sayaçları (şirket, kullanıcı, şirket yöneticisi ve tenant bağlantısız profiller)
- [x] Şirket listesi ve şirket başına kullanıcı/yönetici sayıları
- [x] Platform kullanıcı listesi, rol ve şirket bağlantısı görünümü
- [x] Arama ve liste yenileme
- [x] Şirket oluşturma akışında 25 saniyelik istemci zaman aşımı uyarısı ve işlem sonrası kayıtları yenileme
- [ ] Şirket durum/plan yönetimi ve güvenli yönetici işlemleri
- [ ] Audit log, platform destek/işlem geçmişi ve tenant güvenlik kontrolleri


## 2026-11-26 — Tenant ilişki bütünlüğü
- [x] Tek tenant içinde müşteri, teklif, sipariş, sözleşme, sevkiyat, tahsilat ve evrak bağlantıları için composite foreign key migration taslağı eklendi (NOT VALID ile mevcut kayıtları başlangıçta bloklamadan).
- [x] Teklif/sipariş kalemleri ve sözleşme dosyalarının parent tenant ilişkileri kısıtlandı.
- [x] Mevcut veri uyuşmazlıklarını tespit etmek için salt-okunur SQL audit dosyası eklendi.
- [ ] Audit sonuçları temizlendikten sonra kısıtlar VALIDATE CONSTRAINT ile doğrulanmalı; Supabase hedef ortamında migration uygulaması ayrıca yapılmalı.
- [ ] Tenant izolasyonunun gerçek iki-tenant testleri CI/DB test ortamında yürütülmeli.


## 2026-11-26 — Şirket oluşturma akışı hata görünürlüğü
- [x] Super-admin şirket oluşturma istemci timeout süresi 45 saniyeye çıkarıldı; timeout sonunda kontrol/yenileme uyarısı gösterilir.
- [x] Edge Function aşama bazlı loglama ve hata yanıtı (stage) eklendi.
- [x] Kullanıcı adı kontrolü ve rollback adımlarında hata durumları raporlanır.
- [x] README'ye login route'u ve kaynak kod bağlantısı eklendi.
- [ ] Edge Function Supabase'e deploy edilip canlı şirket oluşturma uçtan uca test edilmeli.
- [ ] Uygulama build/lint ve gerçek UI testi yapılmalı.


## 2026-11-26 — Aktif `/superadmin` oluşturma ekranı hata yönetimi
- [x] Ekran görüntüsünde kullanılan `app/superadmin/page.tsx` rotası doğrulandı; önceki düzeltme farklı panel dosyasındaydı.
- [x] Aktif route create akışına try/catch/finally, 45 saniye AbortController timeout ve oturum kontrolü eklendi.
- [x] Edge Function `stage` hata alanı kullanıcıya gösterilir; busy durumu finally ile temizlenir.
- [ ] Firebase App Hosting deploy sonrası canlı akış doğrulanmalı; sunucu tarafı işlemin timeout sonrası tamamlanmış olabileceği dikkate alınmalı.


## 2026-11-26 — Edge Function çağrı yöntemi değişikliği
- [x] Aktif `/superadmin` ekranındaki doğrudan `fetch()` çağrısı `supabase.functions.invoke()` SDK çağrısına dönüştürüldü; timeout ve hata yakalama eklendi.
- [ ] Deploy sonrası canlı test: Edge Function erişimi, CORS ve API başlıkları doğrulanmalı.


## 2026-11-27 — Tenant-safe task assignments
- [x] Görev atamalarında `assigned_to` kullanıcısının aynı `company_id` tenant'ına ait olmasını yeni/ değiştirilen kayıtlar için composite FK ile zorlayan `NOT VALID` migration eklendi.
- [x] Mevcut uygunsuz atamaları salt okunur biçimde tespit eden `supabase/task-assignment-audit.sql` eklendi.
- [ ] Audit çıktısı Supabase'te incelenmeli; mevcut kayıtlar temizlendikten sonra `tasks_assignee_company_fk` doğrulanmalı (`VALIDATE CONSTRAINT`).
- [ ] Migration Supabase hedef ortamında uygulanmalı ve iki-tenant atama testi yapılmalı.


## 2026-11-27 — Super-admin panel route alignment
- [x] Legacy `/superadmin` route redirected to `/admin/companies`, which contains the platform overview, company list, user list and company-creation tabs.
- [ ] Firebase deployment and browser verification of the redirected panel.


## 2026-11-27 — Super-admin list visibility fix
- [x] Added `superadmin-platform-data` Edge Function: authenticates caller and checks `super_admin` role, then fetches company/profile listing through service-role client.
- [x] Super-admin panel refresh now calls the validated Edge Function instead of querying tenant-wide companies/profiles directly under restrictive RLS.
- [ ] Deploy `superadmin-platform-data` in Supabase and verify live company/user listing.


## 2026-11-27 — Super-admin Edge Function role lookup hardening
- [x] Role doğrulaması, caller JWT ile Auth kullanıcı doğrulamasından sonra service-role client üzerinden profile role kontrolü yapacak şekilde değiştirildi; RLS kaynaklı role lookup engeli giderilmeye çalışıldı.
- [x] Panel hata gösterimi Edge Function'ın döndürdüğü detaylı hata metnine öncelik verir.
- [ ] Supabase'e güncel Edge Function deploy edilmeli ve canlı panel test edilmeli.


## 2026-11-27 — İlk giriş parola değişikliği RLS düzeltmesi
- [x] Parola değişimi sonrası profiles tablosuna doğrudan client UPDATE yerine yalnızca auth.uid() profili için flag temizleyen RPC eklendi.
- [x] RPC execute yetkisi authenticated ile sınırlandırıldı; anon/public erişimi kapatıldı.
- [ ] Supabase migration uygulanmalı; şirket yöneticisinin ilk giriş ve şifre değişimi canlı test edilmeli.


## 2026-11-27 — Şirket kullanıcı yönetimi UX iyileştirmesi
- [x] Çalışan hesabı oluşturma sırasında çift gönderimi engelleyen busy state eklendi.
- [x] Başarılı/başarısız Edge Function yanıtlarında işlem durumu kullanıcıya görünür hale getirildi.
- [x] Kullanıcı listesinde roller Türkçe açıklamalarla gösteriliyor.
- [ ] Canlı ortamda kullanıcı oluşturma ve rol listesi testi.


## 2026-11-27 — Ajanda etkinlik ve hatırlatma iyileştirmesi
- [x] Görev tablosuna etkinlik türü, açıklama ve hatırlatma dakika alanları için migration eklendi.
- [x] Görev ekranında toplantı/etkinlik/görev türü, açıklama ve hatırlatma seçimi.
- [x] Dashboard takviminde tarih seçimi ve seçilen günün planlarının listelenmesi.
- [x] Hatırlatma penceresi içinde yaklaşan planlar dashboard'da uyarı olarak gösterilir (dashboard açıkken).
- [ ] Migration Supabase'te uygulanmalı ve canlı verilerle test edilmeli.
- [ ] Build ve mobil cihaz testleri yapılmalı.


## 2026-11-27 — Dashboard referans tasarım revizyonu
- [x] Dashboard ana layout referans görseldeki 5 hızlı işlem butonu sırasına dönüştürüldü.
- [x] Sidebar şirket seçici görseli, logo alanı ve kullanıcı profil görünümü yenilendi.
- [x] Üst bar arama alanı, bildirim göstergesi ve kullanıcı avatarı tasarımına geçildi.
- [x] Dashboard KPI kartları, referansın açık renkli, renk kodlu ve kompakt kart yaklaşımına göre düzenlendi.
- [x] Dashboard ana panel, takvim ve sevkiyat alanlarının spacing, sınır, renk ve tipografi değerleri referansa yaklaştırıldı.
- [ ] Firebase deploy sonrası referansla ekran görüntüsü karşılaştırması; fotoğraf, responsive yerleşim ve gerçek verilerin kartlarda doğru gösterimi kontrol edilmeli.
- [ ] Build/lint ve mobil/masaüstü testleri yapılmalı.


## Dashboard — Referans görsel eşleştirme çalışması (27 Kasım 2026)
- [x] Referans dashboard için mevcut JSX/CSS yapısı incelendi; ekranın stil eklemeleriyle birden fazla katmanda değiştiği belirlendi.
- [x] Dashboard fotoğraf bannerı, sevkiyat tablosu, durum rozetleri/ilerleme, takvim seçimi, hatırlatma alanı, aktivite satırları ve responsive düzen için eşleştirme CSS pass'i eklendi.
- [x] Kullanıcı avatarlarında profil adından türetilen baş harfler kullanılmaya başlandı.
- [ ] Canlı deploy sonrası ekran görüntüsü ile referans karşılaştırması yapılacak; renk, boşluk, kolon oranı ve mobil kırılım düzeltmeleri canlı gözlemle tamamlanacak.
- [ ] Gerçek veri ile metrik, sevkiyat, takvim ve hatırlatmalar doğrulanacak.
**Test durumu:** Bu commit için build veya tarayıcı testi çalıştırılmadı; canlı deploy sonucu doğrulanmadı.


## 2026-11-27 — Dashboard veri erişimi düzeltmeleri (tasarım değişmedi)
- [x] Dashboard task sorgusundan şemada bulunmayan `event_type` alanı kaldırıldı; ajanda simgesi alan bağımlılığını kaldıracak şekilde güncellendi.
- [x] Sevkiyat ve audit log için authenticated SELECT izinleri ve şirket bazlı RLS okuma politikaları migration olarak eklendi.
- [ ] `20261127150000_dashboard_read_permissions.sql` migration canlı Supabase ortamında uygulanmalı.
- [ ] Dashboard canlı verilerle test edilmeli: müşteri, sipariş, sevkiyat, görev, evrak ve audit log.
- [ ] Build/test sonuçları doğrulanmalı; bu değişikliklerde henüz build veya canlı test çalıştırılmadı.


## 2026-11-28 — CI doğrulama hattı
- [x] GitHub Actions CI workflow eklendi: main branch push ve PR için Node 20 ile `npm ci`, `npx tsc --noEmit` ve `npm run build` çalıştırır.
- [ ] Workflow ilk çalıştırmasının GitHub Actions üzerinde başarılı olduğu doğrulanmalı.
- [ ] ESLint için repo uyumlu ESLint 9 flat config olmadığı için lint CI'ye dahil edilmedi; ayrı konfigürasyon işi olarak planlanmalı.
- [ ] Canlı Supabase migration ve dashboard doğrulaması bekliyor; CI bunları doğrulamaz.


## 2026-11-29 — Company tablosu tenant RLS ve katalog kontrolü
- [x] `companies` tablosuna RLS açıldı; authenticated SELECT yalnızca `current_company_id()` ile eşleşen şirketi görür.
- [x] Şirket kaydını güncelleme `company_admin` rolü ve aynı tenant ID ile sınırlandı; doğrudan INSERT/DELETE yetkileri kaldırıldı (bootstrap RPC SECURITY DEFINER akışı korunur).
- [x] RLS/policy katalog kontrolü SQL dosyası eklendi: `supabase/tests/tenant_rls_catalog_check.sql`.
- [ ] Migration canlı Supabase'e uygulanmalı.
- [ ] Katalog kontrol SQL'i canlı ortamda çalıştırılmalı; gerçek iki-tenant kullanıcı testi ayrıca yapılmalı.


## 2026-11-30 — Tenant ilişkisel bütünlük için legacy veri denetimi
- [x] `supabase/tests/tenant_relationship_integrity_audit.sql` read-only audit eklendi; müşteri, teklif, sipariş, sözleşme, sevkiyat, ödeme, belge ve alt kayıt ilişkilerinde tenant/customer eşleşme hatalarını listeler.
- [x] Audit ayrıca composite tenant FK'larının `convalidated` durumunu raporlar; `NOT VALID` FK'ların yeni yazmaları korurken mevcut kayıtları henüz doğrulamadığı açıkça belirtilir.
- [ ] SQL audit canlı Supabase SQL Editor'da çalıştırılmalı ve ihlal sonuçları sıfır olduğu doğrulanmalı (veya legacy kayıtlar temizlenmeli).
- [ ] Uygun constraint'ler audit temizlendikten sonra ayrı, kontrollü VALIDATE CONSTRAINT adımıyla doğrulanmalı.
- [ ] İki tenant ile gerçek runtime testleri yapılmalı.
**Test durumu:** Bu turda SQL dosyası statik olarak gözden geçirildi; canlı DB'de çalıştırılmadı.


## 2026-12-01 — RLS katalog regression kontrolü güçlendirildi
- [x] `supabase/tests/tenant_rls_catalog_check.sql` her tenant tablosunda RLS etkinliğinin yanı sıra `authenticated` rolünün SELECT grant'ini de assert edecek şekilde genişletildi.
- [x] Tenant kapsamlı SELECT policy kontrolü korunuyor; kontrol policy varlığı/şekli ve grant katmanını birlikte doğruluyor.
- [ ] SQL kontrolü canlı Supabase SQL Editor'da yetkili rol ile çalıştırılmalı.
- [ ] İki tenant kullanıcısıyla runtime izolasyon testi yapılmalı; katalog kontrolü bu testi tek başına yerine geçmez.
**Test durumu:** Dosya değişikliği statik olarak gözden geçirildi; SQL canlı veritabanında çalıştırılmadı.


## 2026-12-02 — Companies doğrudan yazma ve bootstrap RPC regresyon kontrolleri
- [x] Tenant RLS katalog kontrolüne `companies` tablosu için authenticated UPDATE grant'i, doğrudan INSERT/DELETE yetkisinin bulunmaması ve şirket yöneticisi kapsamlı UPDATE policy kontrolleri eklendi.
- [x] Şirket oluşturma yolunun `SECURITY DEFINER` `bootstrap_company(text,text)` RPC üzerinden kalması, authenticated rolünün çalıştırabilmesi ve anon rolünün çalıştıramaması denetleniyor.
- [x] Commit sonrası diff kontrolünde fark edilen DO bloğu kapanış işareti düzeltildi (`$;`).
- [ ] Genişletilmiş SQL kontrolü canlı Supabase SQL Editor'da yetkili rol ile çalıştırılmalı.
- [ ] İki tenant hesabıyla şirket oluşturma, şirket adı güncelleme ve başka tenant kaydına erişememe runtime testleri yapılmalı.
**Test durumu:** SQL değişikliği statik olarak gözden geçirildi; canlı PostgreSQL/Supabase üzerinde çalıştırılmadı.


## 2026-12-03 — Tenant composite FK regresyon kontrolü
- [x] `tenant_rls_catalog_check.sql` içine 23 beklenen composite tenant foreign key'in katalogda mevcut olduğunu doğrulayan kontrol eklendi.
- [ ] Kontrol SQL'i canlı/test Supabase veritabanında çalıştırılmalı; bu değişiklik yalnızca GitHub dosyası olarak commit edildi.
- [ ] `tenant_relationship_integrity_audit.sql` çıktısı temizlenmeli ve uygun legacy constraint'ler ayrı bakım adımında `VALIDATE CONSTRAINT` ile doğrulanmalı.


## 2026-12-04 — Tenant RLS regression SQL sözdizimi düzeltmesi
- [x] `tenant_rls_catalog_check.sql` içindeki PL/pgSQL blok yapısı düzeltildi: değişken bildirimleri tek dış `DECLARE` bölümüne taşındı; yürütme bölümündeki geçersiz iç içe `DECLARE/BEGIN` kaldırıldı.
- [x] 23 beklenen composite foreign key kontrolü aynı kontrol mantığı korunarak dış blokta çalışacak hale getirildi.
- [ ] SQL kontrolü Supabase SQL Editor'da çalıştırılmalı; katalog sonuçları doğrulanmalı.
- [ ] İki tenant hesabıyla gerçek RLS izolasyon testi yapılmalı.
**Test durumu:** GitHub dosyası yeniden okundu; tek DECLARE ve tek constraint listesi bulunduğu metinsel olarak kontrol edildi. PostgreSQL üzerinde çalıştırılmadı.

## 2026-12-06 — RLS SELECT policy regresyon kontrolü
- [x] Tenant SELECT policy kataloğu kontrolü, yalnızca `authenticated` rolüne atanmış ve `current_company_id()` koşulu taşıyan **permissive** policy'leri kabul edecek şekilde sıkılaştırıldı. Restrictive policy tek başına satır erişimi sağlamadığından yanlış pozitif engellendi.
- [ ] SQL kontrolü Supabase SQL Editor'da yetkili rol ile çalıştırılmalı.
- [ ] İki tenant kullanıcısıyla runtime izolasyon testi yapılmalı; katalog kontrolü gerçek veri erişim testinin yerine geçmez.
**Test durumu:** Değişiklik GitHub dosyasında yapıldı; PostgreSQL/Supabase üzerinde çalıştırılmadı.

## 2026-12-07 — RLS policy rol kapsamı regresyon düzeltmesi
- [x] Tenant SELECT ve companies UPDATE policy katalog kontrolleri, yalnızca doğrudan `authenticated` rolüne atanmış policy'leri değil, `PUBLIC` ve authenticated rolünün üyesi olduğu grup rollerine atanmış policy'leri de hesaba katacak şekilde düzeltildi.
- [x] Böylece PostgreSQL'in policy rol eşleşmesiyle katalog kontrolünün rol kapsamı uyumlu hale getirildi; geçerli PUBLIC/grup policy'leri yanlışlıkla eksik sayılmamalı.
- [ ] SQL kontrolü Supabase SQL Editor'da yetkili rol ile çalıştırılmalı; gerçek rol üyelikleri ve policy kapsamı canlı katalogda doğrulanmalı.
- [ ] İki ayrı tenant hesabıyla runtime RLS izolasyon testi yapılmalı.
**Test durumu:** Değişiklik öncesi/sonrası predicate'ler statik olarak kontrol edildi; PostgreSQL/Supabase üzerinde çalıştırılmadı.


## 2026-12-08 — Companies UPDATE policy regresyon kontrolü
- [x] `tenant_rls_catalog_check.sql` içindeki `companies` UPDATE policy kontrolü yalnızca permissive policy'yi kabul edecek şekilde sıkılaştırıldı; restrictive policy tek başına UPDATE izni sağlamadığından yanlış pozitif önlendi.
- [ ] Kontrol SQL'i Supabase SQL Editor'da yetkili rolle çalıştırılmalı.
- [ ] İki tenant hesabıyla şirket güncelleme ve tenant izolasyonu runtime testleri yapılmalı.
**Test durumu:** GitHub dosya değişikliği commit edildi; bu turda PostgreSQL/Supabase çalıştırma ve CI sonucu doğrulanmadı.



## 2026-12-11 — Composite FK kolon ve hedef tablo doğrulaması
- [x] 23 tenant foreign key kontrolü artık child tablo/kolon sırasını, referans verilen parent tabloyu ve parent kolon sırasını da migration tanımıyla karşılaştırır.
- [ ] Kontrol SQL'i PostgreSQL/Supabase üzerinde çalıştırılmalı; katalog eşleşmeleri canlı şemada doğrulanmalı.
- [ ] Legacy ilişki audit'i temizlenmeden hiçbir constraint VALIDATE edilmemeli.
**Test durumu:** Beklenen kolon eşleşmeleri mevcut tenant ilişki migration'ından çıkarıldı ve SQL metnine işlendi; bu turda PostgreSQL çalıştırması yapılmadı.

## 2026-12-10 — Composite FK katalog kontrolü tablo kapsamı
- [x] Tenant RLS regresyon kontrolü artık her beklenen composite foreign key adını doğru child tabloyla eşleştiriyor; başka tabloda aynı isimli bir FK bulunması kontrolü geçiremiyor.
- [ ] Güncellenen SQL, Supabase SQL Editor veya izole PostgreSQL test veritabanında çalıştırılmalı.
- [ ] Canlı constraint kolon eşleşmeleri ve `convalidated` durumları ayrıca audit çıktısıyla doğrulanmalı.
**Test durumu:** SQL değişikliği statik olarak incelendi; PostgreSQL üzerinde çalıştırılmadı.

## 2026-12-13 — İlişkisel audit constraint tanım doğrulaması
- [x] Beklenen 23 composite FK envanterine child kolonları, parent tablo ve parent kolonları eklendi.
- [x] Audit raporu aynı isimli fakat yanlış tablo/kolon eşleşmesine sahip constraint'leri artık `MISMATCHED` olarak ayırıyor; doğru eşleşmeler için `VALIDATED` / `NOT VALIDATED`, bulunmayanlar için `MISSING` gösteriyor.
- [x] Gerçek constraint tanımı `pg_get_constraintdef` ile rapora eklendi; audit salt-okunur kaldı.
- [ ] SQL Supabase/PostgreSQL üzerinde çalıştırılmalı; katalog sonuçları canlı şemada doğrulanmalı.
- [ ] Legacy ilişki ihlalleri sıfırlanmadan constraint'ler VALIDATE edilmemeli.
**Test durumu:** Değişiklik GitHub dosyasına commit edildi ve envanter, mevcut RLS katalog testindeki 23 eşleşmeyle karşılaştırıldı. PostgreSQL/Supabase üzerinde çalıştırılmadı.


## 2026-12-14 — Task assignee tenant audit completeness
- [x] Task assignment audit now uses LEFT JOIN and reports both missing assignee profiles and cross-tenant assignments; the audit remains read-only.
- [ ] Run the audit in the target Supabase environment and review every returned row before validating `tasks_assignee_company_fk`.
**Test status:** SQL diff was checked against the existing audit query; it was not executed against PostgreSQL/Supabase in this run.


## 2026-12-15 — Task assignment tenant constraint catalog audit
- [x] `supabase/tests/task_assignment_constraint_audit.sql` eklendi; `profiles_id_company_uq` destekleyici unique index'inin tam olarak (id, company_id) kolonlarını kapsadığını, unique/valid/ready olduğunu ve partial olmadığını salt-okunur denetler.
- [x] `tasks_assignee_company_fk` constraint'inin public.tasks → public.profiles yönünü ve (assigned_to, company_id) → (id, company_id) kolon sırasını doğrular; eksik/yanlış tanımı ve NOT VALID durumunu ayrı raporlar.
- [ ] Audit SQL'i hedef Supabase veritabanında çalıştırılmalı; gerçek katalog durumu doğrulanmalı.
- [ ] Önce task-assignment data audit sonuçları incelenmeli; ihlal yoksa FK ayrı bakım adımında VALIDATE edilmeli.
**Test durumu:** SQL ve mevcut migration tanımı statik olarak karşılaştırıldı; PostgreSQL/Supabase üzerinde çalıştırılmadı.

## 2026-12-16 — Task assignment audit finding classification
- [x] Read-only task assignment audit now labels each returned row as `MISSING_ASSIGNEE_PROFILE` or `CROSS_TENANT_ASSIGNEE` and includes the matched profile ID when present, making manual remediation review unambiguous.
- [ ] Run the audit in the target Supabase environment; review every finding before validating `tasks_assignee_company_fk`.
**Test status:** SQL change was checked against the existing LEFT JOIN predicate and migration column names; it was not executed against PostgreSQL/Supabase.


## 2026-12-17 — Task assignment FK enforcement flags audit
- [x] Read-only catalog audit now also checks that `tasks_assignee_company_fk` is non-deferrable, not initially deferred, and uses PostgreSQL SIMPLE match semantics, matching the migration defaults explicitly.
- [ ] Run the task-assignment catalog audit in the target Supabase database and review its reported status before any validation or remediation.
**Test status:** SQL was statically compared with the migration; no PostgreSQL/Supabase execution was performed in this run.


## 2026-12-18 — Task assignment audit NULL tenant-key visibility
- [x] Read-only task assignment audit now explicitly reports `NULL_TENANT_KEY` when either the task or assignee profile tenant key is NULL, including the both-NULL case. This closes a visibility gap because PostgreSQL composite foreign keys using MATCH SIMPLE skip validation when any referencing key is NULL.
- [ ] Run the audit against the target Supabase database; inspect all findings before any data repair or FK validation.
**Test status:** SQL change was statically reviewed against the existing composite FK's MATCH SIMPLE semantics; not executed against PostgreSQL/Supabase.

## 2026-12-21 — Task assignment audit NULL tenant bulgularını ayrıştırma
- [x] Öncelikli `issue_type`, görev tenant anahtarı NULL ise `NULL_TASK_TENANT_KEY`, mevcut assignee profilinin tenant anahtarı NULL ise `NULL_ASSIGNEE_TENANT_KEY` gösterecek şekilde ayrıştırıldı; bağımsız boolean bulgu bayrakları korundu.
- [ ] Audit hedef Supabase ortamında çalıştırılmalı; dönen kayıtlar manuel incelenmeden veri düzeltmesi veya FK VALIDATE yapılmamalı.
**Test durumu:** CASE sıralaması ve mevcut WHERE koşulları statik incelendi; PostgreSQL/Supabase üzerinde çalıştırılmadı.


## 2026-12-24 — Tenant NULL company_id audit
- [x] Added a read-only SQL audit listing tenant-owned business rows with `company_id IS NULL` across customers, offers, orders, contracts, shipments, payments, documents, offer items, order items, and contract files; output is limited to table name and record ID.
- [ ] Run in the target Supabase SQL Editor; inspect findings before any data repair or FK validation.
**Test status:** SQL reviewed statically against the table inventory used by the existing tenant relationship migration; not executed against PostgreSQL/Supabase in this run.


## 2026-12-25 — NULL tenant audit kapsamına tasks eklendi
- [x] `supabase/tests/tenant_null_company_id_audit.sql` artık `public.tasks` kayıtlarını da `company_id IS NULL` açısından tarıyor; rapor hâlâ yalnızca tablo adı ve kayıt ID'si döndürüyor.
- [ ] Audit hedef Supabase SQL Editor'da çalıştırılmalı; bulgular incelenmeden veri düzeltmesi veya FK VALIDATE yapılmamalı.
**Test durumu:** SQL değişikliği statik olarak kontrol edildi (tasks SELECT/UNION kolu ve sıralama); PostgreSQL/Supabase üzerinde çalıştırılmadı.


## 2026-12-28 — Tenant RLS inventory relation-existence clarity
- [x] RLS policy inventory now emits `table_exists` separately from `rls_enabled`, so missing tenant relations are not mistaken for existing tables with RLS disabled.
- [x] Catalog lookup includes both ordinary and partitioned tables (`relkind r/p`).
- [ ] Run the inventory in target Supabase SQL Editor and review missing relations, RLS flags, and write-policy coverage; catalog output still does not prove runtime tenant isolation.
**Test status:** SQL reviewed statically; PostgreSQL/Supabase execution was not available in this run.


## 2026-12-29 — Tenant RLS owner/bypass diagnostics
- [x] Read-only policy inventory now reports relation kind, table owner, and whether the owner role has BYPASSRLS, alongside the existing RLS enabled/forced and policy fields. This helps flag owner-role bypass exposure for review; it does not claim to prove runtime isolation.
- [ ] Run the inventory against the target Supabase project and review owner/bypass findings under the actual execution role.
**Test status:** SQL changes were statically checked against the existing catalog query; PostgreSQL/Supabase execution was not available in this run.
