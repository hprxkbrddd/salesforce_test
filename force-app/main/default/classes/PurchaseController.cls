/**
 * Created by hprxkbrd on 2/3/26.
 */

public with sharing class PurchaseController {
    public class CheckoutRequest{
        @AuraEnabled public Id clientId {get; set;}
        @AuraEnabled public List<CartPosition> cart {get; set;}
    }

    public class CartPosition{
        @AuraEnabled public Id itemId {get; set;}
        @AuraEnabled public Integer amount {get; set;}
        @AuraEnabled public Decimal unitCost {get; set;}
    }

    @AuraEnabled
    public static Id checkoutCart(CheckoutRequest req){
        if (req == null) {
            throw new AuraHandledException('request is null');
        }

        if (req.clientId == null) {
            throw new AuraHandledException('client id is required');
        }

        if (req.cart == null || req.cart.isEmpty()){
            throw new AuraHandledException('shopping cart is empty');
        }

        Set<Id> itemIds = new Set<Id>();
        for (CartPosition pos : req.cart) {
            if (pos == null || pos.itemId == null) {
                throw new AuraHandledException('item id is required');
            }
            if (pos.amount == null || pos.amount <= 0) {
                throw new AuraHandledException('amount must be > 0');
            }
            itemIds.add(pos.itemId);
        }

        Map<Id, Item__c> itemsById = new Map<Id, Item__c>([
                SELECT Id, Name
                FROM Item__c
                WHERE Id IN :itemIds
        ]);

        Purchase__c purchase = new Purchase__c(
                Name = 'Purchase-' + String.valueOf(Datetime.now().getTime()),
                ClientId__c = req.clientId
        );
        insert purchase;

        List<PurchaseLine__c> lines = new List<PurchaseLine__c>();
        for (CartPosition pos : req.cart) {
            Item__c item = itemsById.get(pos.itemId);
            if (item == null) {
                throw new AuraHandledException('item not found: ' + String.valueOf(pos.itemId));
            }

            lines.add(new PurchaseLine__c(
                    // Name можно убрать полностью, если не нужно
                    Name = item.Name + '-' + purchase.Id,
                    PurchaseId__c = purchase.Id,
                    ItemId__c = pos.itemId,
                    Amount__c = pos.amount,
                    UnitCost__c = pos.unitCost
            ));
        }

        insert lines;
        return purchase.Id;
    }
}