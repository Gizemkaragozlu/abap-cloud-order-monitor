# abap-cloud-order-monitor

ABAP Cloud / S/4HANA Public Cloud için **O2C sipariş takibi + proaktif uyarı** uygulaması.

Amaç: Satış siparişi → teslimat → fatura → tahsilat zincirini tek ekranda göstermek ve
sorunlu kayıtlar için kullanıcının sistemi sürekli kontrol etmesine gerek kalmadan
uyarı üretmek. GUI modification yok, `abap2xlsx` yok, released API/CDS dışında nesne yok.

> Bu repo, önceki `abap-cloud-xlsx` çalışmasının üzerine gelir. Oradaki XLSX/CSV
> yükleme katmanı ile toplu sipariş creating → buradaki takip/uyarı akışı birleşir.

## Durum

**Faz 1 iskeleti kuruldu.** Şu an hazır olan:

- `ZCL_ORDER_ALERT_RULES` → saf ABAP kural değerlendirme motoru (CDS/job/Fiori'den bağımsız)
- 3 kural tipi: `DELIVERY_OVERDUE`, `PAYMENT_DUE`, `ORDER_BLOCKED`
- key user için varsayılan kural kataloğu (`RULE_CATALOG`)
- dedup anahtarı: `object_type#object_key#rule_type#trigger_date`
- uyarı veri modeli (`ty_result`: severity, recipient, days_delta, snapshot)
- `ZIF_ORDER_ALERT_STORE` + `ZCL_ORDER_ALERT_STORE_MEMORY` → kalıcılık sözleşmesi ve test store'u
- `ZCL_ORDER_ALERT_JOB_RUNNER` → değerlendir + dedup et + kaydet orkestrasyonu
- `ZCL_ORDER_ALERT_JOB` → gerçek application job (`IF_APJ_RT_RUN`, `IF_APJ_DT_DEFAULTS`)
- `ZC_ORDER_FLOW` → CDS view entity (released `I_SalesOrder`, `#MANDATORY` + DCL)
- 11 unit test + console smoke test

**Sırada:** `ZC_ORDER_FLOW` içindeki TODO'ları ADT'de alan adlarına göre tamamlamak
(teslimat / fatura / tahsilat association'ları), RAP rule + alert entity'leri,
DCL'yi `SalesOrganization` PFCG kısıtıyla güçlendirmek ve Fiori Elements uygulaması.

## Neden bu kapsam?

Kullanıcı eksikleri uzun bir liste; hepsini aynı anda yapmak projeyi dağıtır. Bu yüzden:

| İhtiyaç | Karar |
|---|---|
| Proaktif uyarı | **MVP** |
| Uçtan uca süreç takibi | **MVP** |
| Key user kural yönetimi | **MVP**, ama katalog + parametre (serbest formül değil) |
| Değişiklik geçmişi | Faz 2 |
| Müşteri/tedarikçi 360 | Faz 2/3 |
| E-posta bildirim | Faz 2 |
| Vekâlet / eskalasyon / özel onay | Kapsam dışı, mevcut flexible workflow'a entegrasyon |

## Mimari

```text
Released CDS view'ler (I_SalesOrder, I_DeliveryDocument, I_BillingDocument, ...)
        ↓
ZC_ORDER_FLOW  →  Fiori Elements List Report / Object Page  (durum renkleri)
                              ↑
                    ZCL_ORDER_ALERT_RULES  (saf ABAP, test edilebilir)
                              ↑
        RAP rule entity (key user)   ←   Application job (periyodik tarama)
                              ↓
                    RAP alert entity (açık / onaylandı / çözüldü)
                              ↓
        DCL + IAM app + business role (satış / finans / yönetici)
```

Kritik tasarım kararı: **rule evaluation mantığı saf ABAP sınıfında.**
CDS, job ve Fiori katmanları değişse bile iş kuralları yerel `skybox` ile test edilebilir.
Bu, önceki projede XCO adaptörü için kullandığımız "provider arkasına bağımlılık" deseninin aynısı.

## Kural modeli

Key user'a serbest ifade yazdırılmıyor. Önceden tanımlı kural tipleri + parametre:

```text
rule_type      = DELIVERY_OVERDUE
threshold_days = 3
status_filter  = OPEN
severity       = HIGH
recipient_role = SALES_MANAGER
active         = true
valid_from / valid_to
```

Yeni kural tipi gerekiyorsa geliştirici katalog'a ekler; key user sadece eşiği,
rolü ve aktiflik durumunu yönetir. Bu hem güvenli hem denetlenebilir.

Uyarı üretimi idempotent: aynı sipariş + kural + gün için ikinci uyarı açılmaz.
Açık uyarı varsa güncellenir; çözüldükten sonra tekrar bozulursa yeni uyarı açılır.
Tetiklenen anki değerler `snapshot` alanında saklanır.

## Klasör yapısı

```text
.abapgit.xml
skybox.yaml
docs/discovery.md          tenant keşif listesi
src/package.devc.xml
src/zc_order_flow.ddls.asddls             CDS view entity (O2F akışı)
src/zc_order_flow.ddls.xml
src/zc_order_flow.dcls.asdcls             DCL role (#MANDATORY için tam erişim)
src/zc_order_flow.dcls.xml
src/zcl_order_alert_rules.clas.abap       kural motoru
src/zcl_order_alert_rules.clas.testclasses.abap
src/zcl_order_alert_job_runner.clas.abap  dedup + kayıt orkestrasyonu
src/zcl_order_alert_job_runner.clas.testclasses.abap
src/zcl_order_alert_store_memory.clas.abap
src/zcl_order_flow_sample.clas.abap       örnek süreç verisi
src/zcl_order_alert_job.clas.abap         application job (cloud-only)
src/zcl_order_monitor_console.clas.abap   yerel smoke test
src/zif_order_alert_store.intf.abap       kalıcılık sözleşmesi
```

## Yerel çalıştırma

```powershell
cd C:\Users\Teampro1\abap-cloud-order-monitor

.\skybox.exe test -dir .
.\skybox.exe run  -dir .
```

`skybox.exe` 35 MB olduğu için `.gitignore` ile repo dışında tutulur. `ZCL_ORDER_ALERT_JOB`
released APJ/BAL arayüzlerine bağımlı olduğu için `skybox.yaml` içinde `exclude` edilir;
kural motoru, runner ve testler yerel olarak çalışır. Konsol çıktısı 3 örnek sipariş
için üretilen uyarıları, dedup anahtarlarını ve snapshot'ları gösterir.

## abapGit

Repo kökü `/src/`. Kurulum için abapGit'te şu URL kullanılır:

```text
https://github.com/Gizemkaragozlu/abap-cloud-order-monitor
```

Repo: **public**, branch `main`, package `ZABAP_CLOUD_ORDER_MONITOR`.
Public olduğu için abapGit HTTPS tarafında kullanıcı/şifre veya PAT gerekmez.

Paket: `ZABAP_CLOUD_ORDER_MONITOR` (Development).

## Sınırlar / kurallar

- Sadece released CDS view ve released API kullanılacak.
- Released olmayan nesneye bağımlılık yok; keşif listesi `docs/discovery.md`.
- Özel onay motoru yazılmıyor; mevcut flexible workflow entegre edilecek.
- Fiori tarafı veri odaklı: renk/kritiklik, filtre, drill-down; serbest form tasarımı yok.
- Uyarı doğruluk oranı ölçülmeden mail bildirim açılmıyor (gürültü riski).
