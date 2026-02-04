/**
 * Created by hprxkbrd on 2/4/26.
 */

@IsTest
private class ItemControllerTest {

    // --- Callout mock for UnsplashClient (if it performs HTTP callout under the hood) ---
    private class UnsplashMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody(
                    '{' +
                            '  "total": 1,' +
                            '  "total_pages": 1,' +
                            '  "results": [' +
                            '    {' +
                            '      "urls": {' +
                            '        "raw": "https://example.com/raw.jpg",' +
                            '        "full": "https://example.com/full.jpg",' +
                            '        "regular": "https://example.com/regular.jpg",' +
                            '        "small": "https://example.com/small.jpg",' +
                            '        "thumb": "https://example.com/thumb.jpg"' +
                            '      }' +
                            '    }' +
                            '  ]' +
                            '}'
            );
            return res;
        }
    }

    private static String anyPick(Schema.SObjectField f) {
        List<Schema.PicklistEntry> vals = f.getDescribe().getPicklistValues();
        for (Schema.PicklistEntry e : vals) {
            if (e.isActive()) return e.getValue();
        }
        return null; // если пиклисты пустые/все неактивны
    }

    private static ItemController.CreateItemRequest buildReq(String name) {
        ItemController.CreateItemRequest req = new ItemController.CreateItemRequest();
        req.name = name;
        req.description = 'desc ' + name;
        req.family = anyPick(Item__c.Family__c);
        req.type = anyPick(Item__c.Type__c);
        req.price = 10;
        return req;
    }

    // ---------------- createItem ----------------

    @IsTest
    static void createItem_nullRequest_throws() {
        try {
            ItemController.createItem(null);
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException e) {
            System.assertEquals('Script-thrown exception', e.getMessage());
        }
    }

    @IsTest
    static void createItem_blankName_throws() {
        ItemController.CreateItemRequest req = buildReq('   ');
        try {
            ItemController.createItem(req);
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException e) {
            System.assertEquals('Script-thrown exception', e.getMessage());
        }
    }

    @IsTest
    static void createItem_success_insertsItem() {
        Test.setMock(HttpCalloutMock.class, new UnsplashMock());

        ItemController.CreateItemRequest req = buildReq('Test Apple');

        Test.startTest();
        Id itemId = ItemController.createItem(req);
        Test.stopTest();

        System.assertNotEquals(null, itemId);

        Item__c saved = [
                SELECT Name, Description__c, Family__c, Type__c, Image__c, Price__c
                FROM Item__c
                WHERE Id = :itemId
                LIMIT 1
        ];

        System.assertEquals('Test Apple', saved.Name);
        System.assertEquals(req.description, saved.Description__c);
        System.assertEquals(req.family, saved.Family__c);
        System.assertEquals(req.type, saved.Type__c);
        System.assertEquals(req.price, saved.Price__c);

        // Image__c может быть null, если изображение не найдено / клиент вернул null
        // Проверяем только, что поле не "сломано" (не содержит пустую строку после trim, если заполнено)
        if (saved.Image__c != null) {
            System.assertNotEquals('', saved.Image__c.trim(), 'Image__c must not be blank when set');
        }
    }

    // ---------------- searchItems ----------------

    @IsTest
    static void searchItems_nullRequest_returnsAllOrderedByName() {
        String family = anyPick(Item__c.Family__c);
        String type = anyPick(Item__c.Type__c);

        insert new List<Item__c>{
                new Item__c(Name='B item', Family__c=family, Type__c=type, Price__c=1),
                new Item__c(Name='A item', Family__c=family, Type__c=type, Price__c=1),
                new Item__c(Name='C item', Family__c=family, Type__c=type, Price__c=1)
        };

        Test.startTest();
        List<Item__c> res = ItemController.searchItems(null);
        Test.stopTest();

        System.assertEquals(3, res.size());
        System.assertEquals('A item', res[0].Name);
        System.assertEquals('B item', res[1].Name);
        System.assertEquals('C item', res[2].Name);
    }

    @IsTest
    static void searchItems_onlyFilters_noSearch_appliesFamilyType() {
        String family1 = anyPick(Item__c.Family__c);
        String type1 = anyPick(Item__c.Type__c);

        // Нужен второй family/type, если возможно, иначе тестируем хотя бы по одному фильтру.
        String family2 = family1;
        for (Schema.PicklistEntry e : Item__c.Family__c.getDescribe().getPicklistValues()) {
            if (e.isActive() && e.getValue() != family1) { family2 = e.getValue(); break; }
        }
        String type2 = type1;
        for (Schema.PicklistEntry e : Item__c.Type__c.getDescribe().getPicklistValues()) {
            if (e.isActive() && e.getValue() != type1) { type2 = e.getValue(); break; }
        }

        insert new List<Item__c>{
                new Item__c(Name='Match 1', Family__c=family1, Type__c=type1, Price__c=1),
                new Item__c(Name='Match 2', Family__c=family1, Type__c=type1, Price__c=1),
                new Item__c(Name='Other F', Family__c=family2, Type__c=type1, Price__c=1),
                new Item__c(Name='Other T', Family__c=family1, Type__c=type2, Price__c=1)
        };

        ItemController.SearchItemsRequest req = new ItemController.SearchItemsRequest();
        req.searchValue = '   '; // должен трактоваться как null
        req.family = family1;
        req.type = type1;

        Test.startTest();
        List<Item__c> res = ItemController.searchItems(req);
        Test.stopTest();

        System.assertEquals(2, res.size());
        for (Item__c i : res) {
            System.assertEquals(family1, i.Family__c);
            System.assertEquals(type1, i.Type__c);
        }
    }

    @IsTest
    static void searchItems_withSearch_andFilters_returnsOnlyMatchingIdsAndFilters() {
        String family = anyPick(Item__c.Family__c);
        String type = anyPick(Item__c.Type__c);

        // уникальная строка для SOSL
        String token = 'UNIQTOKEN_' + String.valueOf(Crypto.getRandomLong());

        insert new List<Item__c>{
                new Item__c(Name='Has ' + token, Description__c='desc', Family__c=family, Type__c=type, Price__c=1),
                new Item__c(Name='No token', Description__c='none', Family__c=family, Type__c=type, Price__c=1),
                new Item__c(Name='Has ' + token + ' but other family', Description__c='desc', Family__c=null, Type__c=type, Price__c=1)
        };

        ItemController.SearchItemsRequest req = new ItemController.SearchItemsRequest();
        req.searchValue = token;
        req.family = family;
        req.type = type;

        Test.startTest();
        List<Item__c> res = ItemController.searchItems(req);
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].Name.contains(token));
        System.assertEquals(family, res[0].Family__c);
        System.assertEquals(type, res[0].Type__c);
    }

    @IsTest
    static void searchItems_withSearch_noResults_returnsEmptyList() {
        insert new Item__c(Name='Something', Price__c=1);

        ItemController.SearchItemsRequest req = new ItemController.SearchItemsRequest();
        req.searchValue = 'NO_SUCH_TOKEN_123456789';
        req.family = null;
        req.type = null;

        Test.startTest();
        List<Item__c> res = ItemController.searchItems(req);
        Test.stopTest();

        System.assertEquals(0, res.size());
    }
}
