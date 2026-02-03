/**
 * Created by hprxkbrd on 2/3/26.
 */

trigger PurchaseLineTrigger on PurchaseLine__c (after insert, after update, after delete, after undelete) {
    Set<Id> purchaseIds = new Set<Id>();

    if (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete){
        for (PurchaseLine__c pl : Trigger.new){
            purchaseIds.add(pl.PurchaseId__c);
        }
    }

    if (Trigger.isDelete){
        for (PurchaseLine__c pl : Trigger.old){
            purchaseIds.add(pl.PurchaseId__c);
        }
    }

    if (!purchaseIds.isEmpty()){
        PurchaseTriggerService.recalculate(purchaseIds);
    }
}