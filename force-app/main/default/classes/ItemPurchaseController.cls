/**
 * Created by hprxkbrd on 1/31/26.
 */

public with sharing class ItemPurchaseController {
    @AuraEnabled(Cacheable=true)
    public static List<Item__c> getAllItems(){
        return [
                SELECT Id, Name, Description__c, Family__c, Image__c, Price__c, Type__c
                FROM Item__c
                ORDER BY Name
                LIMIT 50
        ];
    }

    public static Id createItem(CreateItemRequest req){
        if (req==null) throw new AuraHandledException('request is null');
        if (String.isBlank(req.name)) throw new AuraHandledException('name is required');

        Item__c item = new Item__c(
                Name=req.name,
                Description__c=req.description,
                Type__c=req.type,
                Family__c=req.family,
                Price__c=req.price
        );

        insert item;
        return item.Id;
    }

    public class CreateItemRequest {
        @AuraEnabled public String name;
        @AuraEnabled public String description;
        @AuraEnabled public String type;
        @AuraEnabled public String family;
        @AuraEnabled public Decimal price;
    }
}