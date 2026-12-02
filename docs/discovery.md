# Tenant keşif listesi (Faz 0)

Bu dosyayı ABAP Cloud tenant'ında dolduracağız. CDS/RAP yazmaya başlamadan önce
**released** nesnelerin netleşmesi şart.

## 1) Released CDS view'ler

Public Edition kataloğundan doğrulandı (Release State: Released / Released for Key User
and Developer). ADT tarafında da View Browser ile teyit etmek iyi olur.

| İhtiyaç | Nesne | Released? | Kullanım |
|---|---|---|---|
| Satış siparişi başlık | `I_SalesOrder` | Evet | `ZC_ORDER_FLOW` ana kaynağı |
| Satış siparişi kalem | `I_SalesOrderItem` | Evet | Kaldırıldı; `_Item` association artık expose edilmiyor |
| Doc flow | `I_SalesOrderSubsqntProcFlow` | Evet | `_SubsequentProcFlowDoc`; alanlar: `SalesOrder`, `DocRelationshipUUID`, `SubsequentDocument`, `SubsequentDocumentCategory`, `ProcessFlowLevel` |
| Teslimat başlık | `I_DeliveryDocument` | Evet | item association üzerinden dolaylı; `DeliveryDate`, `ActualGoodsMovementDate`, `OverallGoodsMovementStatus` |
| Teslimat kalem | `I_DeliveryDocumentItem` | Evet | `_DeliveryItem`; `ReferenceSDDocument` = satış siparişi |
| Fatura başlık | `I_BillingDocument` | Evet | item association üzerinden; `BillingDocumentDate`, `InvoiceClearingStatus`, `AccountingDocument`, `CompanyCode`, `FiscalYear` |
| Fatura kalem | `I_BillingDocumentItem` | Evet | `_BillingItem`; `SalesDocument`, `ReferenceSDDocument` |
| Tahsilat / muhasebe kalem | `I_OperationalAcctgDocItem` | Evet | `_PaymentItem`; `SalesDocument`, `BillingDocument`, `ClearingDate`, `DueCalculationBaseDate`, `NetPaymentDays`, `Customer` |
| Tahsilat geçmişi (alternatif) | `I_OplAcctgDocItemClrgHist` | Evet | `ClearedAccountingDocument` + `ClearedCompanyCode` + `ClearedFiscalYear` ile fatura→tahsilat; tek başına ödeme tarihi alanı yok |
| Müşteri | `I_Customer` | Evet | ileride text/label için |
| Satış organizasyonu | `I_SalesOrganization` | Evet | DCL kısıtı için aday |
| Değişiklik geçmişi | `I_ChangeDocument...` | Faz 2 | henüz seçilmedi |

### `ZC_ORDER_FLOW` içinde doğrulanan alan adları

`I_SalesOrder`: `SalesOrder`, `SalesOrganization`, `SoldToParty`, `CreationDate`,
`RequestedDeliveryDate`, `BillingDocumentDate`, `TotalNetAmount`,
`TransactionCurrency`, `OverallDeliveryStatus`, `OverallOrdReltdBillgStatus`,
`TotalBlockStatus`, `DeliveryBlockReason`, `HeaderBillingBlockReason`,
`CustomerPaymentTerms`, `FixedValueDate`, `AdditionalValueDays`,
`OverallSDProcessStatus`.

> Dikkat: `OverallBillingStatus` alanı `I_SalesOrder` içinde **yok**. Doğrusu
> `OverallOrdReltdBillgStatus`. `OverallBillingStatus` yalnızca
> `I_BillingDocument` / `I_BillingDocumentItem` içinde var.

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
