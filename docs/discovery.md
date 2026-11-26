# Tenant keşif listesi (Faz 0)

Bu dosyayı ABAP Cloud tenant'ında dolduracağız. CDS/RAP yazmaya başlamadan önce
**released** nesnelerin netleşmesi şart.

## 1) Released CDS view'ler

"Released Objects" uygulaması / ADT ile kontrol et:

| İhtiyaç | Aday nesne | Released? | Not |
|---|---|---|---|
| Satış siparişi başlık | `I_SalesOrder` |  |  |
| Satış siparişi kalem | `I_SalesOrderItem` |  |  |
| Teslimat başlık | `I_DeliveryDocument` |  |  |
| Teslimat kalem | `I_DeliveryDocumentItem` |  |  |
| Fatura başlık | `I_BillingDocument` |  |  |
| Fatura kalem | `I_BillingDocumentItem` |  |  |
| Tahsilat / muhasebe belgesi | `I_AccountingDocument` / `I_Payment` |  | Hangisi released? |
| Müşteri | `I_Customer` / `I_BusinessPartner` |  |  |
| Satış organizasyonu | `I_SalesOrganization` |  |  |
| Değişiklik geçmişi | `I_ChangeDocument...` |  | Faz 2 |

Kural: Released olmayan hiçbir nesneye doğrudan bağımlı olmayacağız. Gerekirse
custom CDS view ile sadece released view'ler üzerine association kuracağız.

## 2) Application job

| Kontrol | Sonuç |
|---|---|
| Job exit arayüzü tam adı (`IF_APJ_JOB_EXIT`?) |  |
| Job template oluşturma yetkisi |  |
| "Manage Application Jobs" uygulaması erişimi |  |
| Parametre aktarımı için önerilen desen |  |

## 3) RAP / UI / auth

| Kontrol | Sonuç |
|---|---|
| RAP managed + draft ile custom table oluşturma |  |
| OData V4 service exposure |  |
| Fiori Elements List Report + Object Page |  |
| DCL ile satış organizasyonu kısıtı |  |
| IAM app + business role ataması |  |
| Business event / event broker erişimi (Faz 2) |  |

## 4) İş doğrulaması (key user)

Sorulacak sorular:

1. Sabah ilk iş hangi ekrana bakıyorsun ve neyi arıyorsun?
2. "Bu sipariş nerede takıldı?" sorusunu hangi ekranlar arasında giderek cevaplıyorsun?
3. Hangi gecikmeler gerçekten aksiyon gerektiriyor, hangileri gürültü?
4. Uyarıyı kim almalı: satışçı mı, finans mı, yönetici mi?
5. Kaç günlük eşik yanlış alarm üretmeden çalışır?

## 5) Başarı metrikleri

| Metrik | Hedef |
|---|---|
| Günlük elle kontrol edilen ekran sayısı | Azalacak |
| Uyarı doğruluk oranı (false positive) | Ölçülecek, düşürülecek |
| Uyarı → aksiyon süresi | Kısalacak |
| Tekrar eden "nerede bu kayıt?" talepleri | Azalacak |
