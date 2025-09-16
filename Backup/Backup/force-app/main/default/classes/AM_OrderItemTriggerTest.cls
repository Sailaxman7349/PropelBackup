@IsTest
private class AM_OrderItemTriggerTest {

        @isTest
        static void testOrderItemTrigger() {
		List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
            Product2 testProduct = new Product2(Category__c = 'Equipment', Name='Test Product', IsActive=true);
            insert testProduct;

            Id standardPricebook = Test.getStandardPricebookId();
            PricebookEntry standardPricebookEntry = new PricebookEntry(
                    Pricebook2Id = standardPricebook,
                    Product2Id = testProduct.Id,
                    UnitPrice = 100,
                    IsActive = true
            );
            insert standardPricebookEntry;

            Account oldAccount = new Account(Name = 'Test Account', Phone = '1234567890');
            insert oldAccount;
            Test.startTest();

            Order testOrder = new Order(
                    Name = 'Test Order',
                    AccountId = oldAccount.Id,
                    EffectiveDate = Date.today(),
                    Status = 'Draft',
                    Pricebook2Id = standardPricebook
            );
            insert testOrder;

            OrderItem testOrderItem = new OrderItem(
                    OrderId = testOrder.Id,
                    Quantity = 1,
                    UnitPrice = 100,
                    PricebookEntryId = standardPricebookEntry.Id
            );
            insert testOrderItem;

            try {
                testOrderItem.Quantity = 2;
                update testOrderItem;
             } catch (Exception e) {
                System.assertEquals(true, e.getMessage().contains('edit Order Product'));
            }

            try {
                delete testOrderItem;
            } catch (Exception e) {
                System.assertEquals(true, e.getMessage().contains('Order Product'));
            }
        }
    }