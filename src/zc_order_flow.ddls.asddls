@AccessControl.authorizationCheck: #MANDATORY
@EndUserText.label: 'Order flow for alert monitoring'
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.usageType: { dataClass: #MIXED, serviceQuality: #X, sizeCategory: #S }

define view entity ZC_ORDER_FLOW
  as select from I_SalesOrder as so

  association [0..*] to I_SalesOrderSubsqntProcFlow as _SubsequentProcFlowDoc
    on $projection.SalesOrder = _SubsequentProcFlowDoc.SalesOrder

  association [0..*] to I_DeliveryDocumentItem as _DeliveryItem
    on $projection.SalesOrder = _DeliveryItem.ReferenceSDDocument

  association [0..*] to I_BillingDocumentItem as _BillingItem
    on $projection.SalesOrder = _BillingItem.SalesDocument

  association [0..*] to I_OperationalAcctgDocItem as _PaymentItem
    on $projection.SalesOrder = _PaymentItem.SalesDocument
{
      key so.SalesOrder                 as SalesOrder,
          so.SalesOrganization          as SalesOrganization,
          so.SoldToParty                as SoldToParty,
          so.CreationDate               as OrderDate,
          so.RequestedDeliveryDate      as DeliveryDueDate,
          so.BillingDocumentDate        as BillingDate,
          @Semantics.amount.currencyCode: 'Currency'
          so.TotalNetAmount             as Amount,
          so.TransactionCurrency        as Currency,
          so.OverallDeliveryStatus      as DeliveryStatus,
          so.OverallOrdReltdBillgStatus as BillingStatus,
          so.TotalBlockStatus           as TotalBlockStatus,
          so.DeliveryBlockReason        as DeliveryBlockReason,
          so.HeaderBillingBlockReason   as BillingBlockReason,
          so.CustomerPaymentTerms       as PaymentTerms,
          so.FixedValueDate             as FixedValueDate,
          so.AdditionalValueDays        as AdditionalValueDays,
          so.OverallSDProcessStatus     as OverallProcessStatus,

          cast( case when so.DeliveryBlockReason is not initial
                       or so.HeaderBillingBlockReason is not initial
                     then 'X' else '' end as abap.char(1) ) as Blocked,

          cast( case when so.DeliveryBlockReason is not initial then so.DeliveryBlockReason
                     when so.HeaderBillingBlockReason is not initial then so.HeaderBillingBlockReason
                     else '' end as abap.char(4) ) as BlockedReason,

          cast( case when so.DeliveryBlockReason is not initial
                       or so.HeaderBillingBlockReason is not initial then 'BLOCKED'
                     when so.OverallSDProcessStatus = 'C' then 'COMPLETED'
                     else 'OPEN' end as abap.char(10) ) as OrderStatus,

          case when so.OverallDeliveryStatus = 'C' then 1
               when so.OverallDeliveryStatus = 'A' then 2
               else 3 end                as DeliveryCriticality,

          case when so.OverallOrdReltdBillgStatus = 'C' then 1
               when so.OverallOrdReltdBillgStatus = 'A' then 2
               else 3 end                as BillingCriticality,

          _SubsequentProcFlowDoc,
          _DeliveryItem,
          _BillingItem,
          _PaymentItem
}
// Faz 1b notları:
//   - Teslimat / fatura / tahsilat belge no ve gerçek tarihler association üzerinden
//     erişiliyor. Header grain korunuyor; join yok, satır çoğalması yok.
//   - PAYMENT_DUE hesabı (DueCalculationBaseDate + NetPaymentDays) bir sonraki adımda
//     ZC_ORDER_ALERT_SOURCE içinde yapılacak.
//   - I_SalesOrderItem association'ı (_Item) kaldırıldı; item detayı bu view'den
//     expose edilmiyor. Header grain korunuyor.
//   - @AccessControl.authorizationCheck: #MANDATORY; DCL mevcut. SalesOrganization
//     PFCG kısıtı bir sonraki adımda eklenecek.
