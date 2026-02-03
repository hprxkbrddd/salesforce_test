/**
 * Created by hprxkbrd on 1/31/26.
 */

public with sharing class ItemController {
    public class CreateItemRequest {
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String description { get; set; }
        @AuraEnabled public String type { get; set; }
        @AuraEnabled public String family { get; set; }
        @AuraEnabled public Decimal price { get; set; }
    }

    public class SearchItemsRequest {
        @AuraEnabled public String searchValue { get; set; }
        @AuraEnabled public String family { get; set; }
        @AuraEnabled public String type { get; set; }
    }

    @AuraEnabled
    public static Id createItem(CreateItemRequest req) {
        if (req == null) {
            throw new AuraHandledException('request is null');
        }

        if (String.isBlank(req.name)) {
            throw new AuraHandledException('name is required');
        }

        String imageUrl = searchImageUrl(req.name);

        Item__c item = new Item__c(
                Name = req.name,
                Description__c = req.description,
                Type__c = req.type,
                Family__c = req.family,
                Image__c = imageUrl,
                Price__c = req.price
        );

        insert item;
        return item.Id;
    }

    @AuraEnabled
    public static List<Item__c> searchItems(SearchItemsRequest req) {
        String search = (req == null || String.isBlank(req.searchValue)) ? null : req.searchValue.trim();
        String family = (req == null || String.isBlank(req.family)) ? null : req.family;
        String type = (req == null || String.isBlank(req.type)) ? null : req.type;

        if (search == null) {
            return queryItemsByFilters(family, type, null);
        }

        List<List<SObject>> res = [
                FIND :search
                IN ALL FIELDS
                RETURNING Item__c(Id)
        ];

        Set<Id> ids = new Set<Id>();
        for (SObject o : res[0]) ids.add((Id) o.get('Id'));

        if (ids.isEmpty()) return new List<Item__c>();

        return queryItemsByFilters(family, type, ids);
    }

    private static List<Item__c> queryItemsByFilters(String family, String type, Set<Id> ids) {
        String soql =
                'SELECT Id, Name, Description__c, Family__c, Type__c, Image__c, Price__c ' +
                        'FROM Item__c';

        List<String> whereParts = new List<String>();

        if (ids != null && !ids.isEmpty()) whereParts.add('Id IN :ids');
        if (family != null) whereParts.add('Family__c = :family');
        if (type != null) whereParts.add('Type__c = :type');

        if (!whereParts.isEmpty()) {
            soql += ' WHERE ' + String.join(whereParts, ' AND ');
        }

        soql += ' ORDER BY Name';

        return Database.query(soql);
    }

    public static String searchImageUrl(String query) {
        HttpRequest req = new HttpRequest();
        req.setMethod('GET');
        req.setEndpoint(
                'callout:unsplash/search/photos?query=' +
                        EncodingUtil.urlEncode(query, 'UTF-8')
        );

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() != 200) {
            throw new CalloutException('Unsplash error: ' + res.getStatus());
        }

        Map<String, Object> body =
                (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

        List<Object> results = (List<Object>) body.get('results');
        if (results.isEmpty()) return null;

        Map<String, Object> first =
                (Map<String, Object>) results[0];

        Map<String, Object> urls =
                (Map<String, Object>) first.get('urls');

        return (String) urls.get('small'); // или 'regular'
    }
}