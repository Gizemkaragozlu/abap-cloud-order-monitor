@EndUserText.label: 'Order flow for alert monitoring'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@UI: { headerInfo: { typeName: 'Order Flow', typeNamePlural: 'Order Flows' } }
define view entity ZC_ORDER_FLOW
  as select from I_SalesOrder as so
{
      key so.SalesOrder            as SalesOrder,
          so.SalesOrganization     as SalesOrganization,
          so.SoldToParty           as SoldToParty,
          so.CreationDate          as OrderDate,
          so.TotalNetAmount        as Amount,
          so.TransactionCurrency   as Currency,
          so.OverallDeliveryStatus as DeliveryStatus,
          so.OverallOrdReltdBillgStatus as BillingStatus,

          case when so.OverallDeliveryStatus = 'C' then 1
               when so.OverallDeliveryStatus = 'A' then 2
               else 3 end           as DeliveryCriticality,

          case when so.OverallOrdReltdBillgStatus = 'C' then 1
               when so.OverallOrdReltdBillgStatus = 'A' then 2
               else 3 end           as BillingCriticality
}
// TODO Faz 1b (after ADT field verification):
//   - associate I_DeliveryDocument for delivery document / due / actual date
//   - associate I_BillingDocument for invoice number and date
//   - associate the released payment source for payment due / paid date
//   - replace #NOT_REQUIRED with a DCL role restricted by SalesOrganization
