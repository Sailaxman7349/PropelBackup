@IsTest
private class AM_ProformaDiscountCalculationTest {
    @testSetup
    static void setupTestData() {
        List<System_Configuration_Values__c> configList = new List<System_Configuration_Values__c>();
        System_Configuration_Values__c config1 = new System_Configuration_Values__c(Name = 'Environment',Value__c = System.Label.SAP_Environment);
        configList.add(config1);
        System_Configuration_Values__c config2 = new System_Configuration_Values__c(Name = 'DontRunTriggers',Value__c = 'false');
        configList.add(config2);
        System_Configuration_Values__c config3 = new System_Configuration_Values__c(Name = 'DontRunBatches',Value__c = 'false');
        configList.add(config3);
        insert configList;
        
        Account acc = TestDataFactory.buildAccount('Test Account');
        insert acc;

        Contact con = TestDataFactory.buildContact('Test Contact FirstName', 'Test Contact LastName', 'Test@gmail.com', acc.Id);
        insert con;

        PriceBook2 pb = TestDataFactory.buildPriceBook();

        Opportunity opp = TestDataFactory.buildOpportunity('Test Opportunity', System.today().addDays(5), acc.Id, 'New');
        opp.Country__c='India';
        opp.Product_Group__c='Combination';
        insert opp;

        Quote qu = TestDataFactory.buildQuoteWithPriceBook('Test Quote', opp.Id, pb.Id);
        insert qu;

        Order testOrder = TestDataFactory.buildOrderWithPricebook(acc.Id, opp.Id, qu.Id, System.Today(), 'Draft', pb.Id);
        insert testOrder;

        Product2 pr = TestDataFactory.buildProduct('Test Product', 1800, 'Equipment');
        insert pr;

        Product2 pr2 = TestDataFactory.buildProduct('Test Product2', 1800, 'Electrical');
        insert pr2;

        PriceBookEntry pbEntry = TestDataFactory.buildPriceBookEntry(pr.Id, pb.Id);
        insert pbEntry;

        PriceBookEntry pbEntry2 = TestDataFactory.buildPriceBookEntry(pr2.Id, pb.Id);
        insert pbEntry2;

        OrderItem orderProduct = TestDataFactory.buildOrderItem(testOrder.Id, 12000, 1, pr.Id, pbEntry.Id);
        insert orderProduct;

        OrderItem orderProduct2 = TestDataFactory.buildOrderItem(testOrder.Id, 10000, 1, pr2.Id, pbEntry2.Id);
        insert orderProduct2;
    }
    
    @IsTest
    static void testGetOrderItemsToApplyMaxDiscountAndFoundExactDiscount(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];

        Decimal customerAskingPrice = 10000;
        Decimal gst = 18.00;
        Decimal tcs = 0.01;

        Test.startTest();
        List<AM_ProformaDiscountCalculationController.OrderItemWrapper> itemsWrapper = AM_ProformaDiscountCalculationController.getOrderItems(orderList[0].Id,customerAskingPrice,gst,tcs,orderList[0].Grand_Total__c);
        AM_ProformaDiscountCalculationController.OrderTotalAmountWrapper total = AM_ProformaDiscountCalculationController.getTaxValuesForOrder(customerAskingPrice,gst,tcs,itemsWrapper);
        Test.stopTest();
        
        Assert.AreEqual(10000,total.grandTotal);
    }
    @IsTest
    static void testGetOrderItemsToApplyMinDiscountAndFoundExachDiscount(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];

        Decimal customerAskingPrice = 22000;
        Decimal gst = 18.00;
        Decimal tcs = 0.01;

        Test.startTest();
        List<AM_ProformaDiscountCalculationController.OrderItemWrapper> itemsWrapper = AM_ProformaDiscountCalculationController.getOrderItems(orderList[0].Id,customerAskingPrice,gst,tcs,orderList[0].Grand_Total__c);
        AM_ProformaDiscountCalculationController.OrderTotalAmountWrapper total = AM_ProformaDiscountCalculationController.getTaxValuesForOrder(customerAskingPrice,gst,tcs,itemsWrapper);
        Test.stopTest();
        
        Assert.AreEqual(22000,total.grandTotal);
        
    }
    @IsTest
    static void testGetOrderItemsToApplyExactDiscount(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];

        Decimal customerAskingPrice = 25000;
        Decimal gst = 18.00;
        Decimal tcs = 0.01;

        Test.startTest();
        List<AM_ProformaDiscountCalculationController.OrderItemWrapper> itemsWrapper = AM_ProformaDiscountCalculationController.getOrderItems(orderList[0].Id,customerAskingPrice,gst,tcs,orderList[0].Grand_Total__c);
        AM_ProformaDiscountCalculationController.OrderTotalAmountWrapper total = AM_ProformaDiscountCalculationController.getTaxValuesForOrder(customerAskingPrice,gst,tcs,itemsWrapper);
        Test.stopTest();
        
        Assert.AreEqual(25000,total.grandTotal);
    }
    
    @IsTest
    static void testGetOrderItemsToPassSameCategoryExactDiscount(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];

        Decimal customerAskingPrice = 17560;
        Decimal gst = 18.00;
        Decimal tcs = 0.01;

        Test.startTest();
        List<AM_ProformaDiscountCalculationController.OrderItemWrapper> itemsWrapper = AM_ProformaDiscountCalculationController.getOrderItems(orderList[0].Id,customerAskingPrice,gst,tcs,orderList[0].Grand_Total__c);
        AM_ProformaDiscountCalculationController.OrderTotalAmountWrapper total = AM_ProformaDiscountCalculationController.getTaxValuesForOrder(customerAskingPrice,gst,tcs,itemsWrapper);
        Test.stopTest();
        
        Assert.AreEqual(17560,total.grandTotal);
    }
    
    @IsTest
    static void testGetOrderItemsToApplyHigherAmountMoreThanListPrice(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];

        Decimal customerAskingPrice = 30000;
        Decimal gst = 18.00;
        Decimal tcs = 0.01;

        Test.startTest();
        List<AM_ProformaDiscountCalculationController.OrderItemWrapper> itemsWrapper = AM_ProformaDiscountCalculationController.getOrderItems(orderList[0].Id,customerAskingPrice,gst,tcs,orderList[0].Grand_Total__c);
        AM_ProformaDiscountCalculationController.OrderTotalAmountWrapper total = AM_ProformaDiscountCalculationController.getTaxValuesForOrder(customerAskingPrice,gst,tcs,itemsWrapper);
        Test.stopTest();
        
        Assert.AreEqual(30000,total.grandTotal);
    }

    @IsTest
    static void testChangeDiscountValues(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];

        Decimal customerAskingPrice = 30000;
        Decimal gst = 18.00;
        Decimal tcs = 0.01;

        Test.startTest();
        List<AM_ProformaDiscountCalculationController.OrderItemWrapper> itemsWrapper = AM_ProformaDiscountCalculationController.getOrderItems(orderList[0].Id,customerAskingPrice,gst,tcs,orderList[0].Grand_Total__c);
        AM_ProformaDiscountCalculationController.getTaxValuesForOrder(customerAskingPrice,gst,tcs,itemsWrapper);
        List<AM_ProformaDiscountCalculationController.AppliedDiscountChangesWrapper> changedValues = new List<AM_ProformaDiscountCalculationController.AppliedDiscountChangesWrapper>();
        AM_ProformaDiscountCalculationController.AppliedDiscountChangesWrapper changedValue = new AM_ProformaDiscountCalculationController.AppliedDiscountChangesWrapper();
        changedValue.id = 'row-0';
        changedValue.appliedDiscount = '12.00';
        changedValues.add(changedValue);
        AM_ProformaDiscountCalculationController.changeDiscountValues(changedValues,itemsWrapper);
        AM_ProformaDiscountCalculationController.OrderTotalAmountWrapper total = AM_ProformaDiscountCalculationController.getTaxValuesForOrder(customerAskingPrice,gst,tcs,itemsWrapper);
        Test.stopTest();
        
        Assert.AreNotEqual(30000,total.grandTotal);
    }

    @IsTest
    static void testApplyDiscountToOrder(){
        List<Order> orderList = [SELECT Id, Grand_Total__c FROM Order LIMIT 1];

        Decimal customerAskingPrice = 20000;
        Decimal gst = 18.00;
        Decimal tcs = 0.01;

        Test.startTest();
        List<AM_ProformaDiscountCalculationController.OrderItemWrapper> itemsWrapper = AM_ProformaDiscountCalculationController.getOrderItems(orderList[0].Id,customerAskingPrice,gst,tcs,orderList[0].Grand_Total__c);
        AM_ProformaDiscountCalculationController.getTaxValuesForOrder(customerAskingPrice,gst,tcs,itemsWrapper);
        AM_ProformaDiscountCalculationController.applyDiscountToOrder(itemsWrapper,orderList[0].Id,customerAskingPrice);
        Test.stopTest();
        
        List<Order> orderList2 = [SELECT Id,Grand_Total__c FROM Order WHERE Id =:orderList[0].Id];
        Assert.AreNotEqual(orderList[0].Grand_Total__c,orderList2[0].Grand_Total__c);
        
        
    }
}