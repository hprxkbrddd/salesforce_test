/**
 * Created by hprxkbrd on 2/3/26.
 */

public with sharing class PurchaseTriggerService {
    public static void recalculate(Set<Id> purchaseIds) {
        List<PurchaseLine__c> pls = [
                SELECT PurchaseId__c, Amount__c, UnitCost__c
                FROM PurchaseLine__c
                WHERE PurchaseId__c IN :purchaseIds
        ];

        Map<Id, Decimal> totalItems = new Map<Id, Decimal>();
        Map<Id, Decimal> grandTotal = new Map<Id, Decimal>();

        for (PurchaseLine__c pl : pls) {
            Id pid = pl.PurchaseId__c;
            Decimal amount = pl.Amount__c == null ? 0 : pl.Amount__c;
            Decimal unit = pl.UnitCost__c == null ? 0 : pl.UnitCost__c;

            totalItems.put(pid, (totalItems.get(pid) == null ? 0 : totalItems.get(pid)) + amount);
            grandTotal.put(pid, (grandTotal.get(pid) == null ? 0 : grandTotal.get(pid)) + amount * unit);
        }

        List<Purchase__c> toUpdate = [
                SELECT Id, TotalItems__c, GrandTotal__c
                FROM Purchase__c
                WHERE Id IN :purchaseIds
        ];

        for (Purchase__c p : toUpdate) {
            p.TotalItems__c = totalItems.containsKey(p.Id) ? totalItems.get(p.Id) : 0;
            p.GrandTotal__c = grandTotal.containsKey(p.Id) ? grandTotal.get(p.Id) : 0;
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }
}