public without sharing  class AM_ProformaDiscountCalculationController {
    
    @AuraEnabled
    public static List<OrderItemWrapper> getOrderItems(String recordId,Decimal customerAskingPrice,Decimal gst,Decimal tcs,Decimal TotalPrice){
        Map<String, DiscountCategoryInfo__mdt> itemCategoryMap = new Map<String, DiscountCategoryInfo__mdt>();
        Map<String,Decimal> categoryTotalAmountMap = new Map<String,Decimal>();
        Map<String,Decimal> categoryDiscountMap = new Map<String,Decimal>();
        List<OrderItemWrapper> orderItemWrapperList = new List<OrderItemWrapper>();
        Integer rowNum = 0;
        try {
            List<DiscountCategoryInfo__mdt> itemCategoryDiscounts = DiscountCategoryInfo__mdt.getAll().values();
            for (DiscountCategoryInfo__mdt discountCategory : itemCategoryDiscounts) {
                String itemCategory = discountCategory.Item_Category__c;
                itemCategoryMap.put(itemCategory, discountCategory);
            }
            system.debug('itemCategoryMap'+itemCategoryMap);
            Decimal postGstAmount = customerAskingPrice / (1 + (tcs / 100));
            Decimal tcsAmount = postGstAmount * (tcs / 100);
            Decimal postLineItemTotalAmount = postGstAmount / (1 + (gst / 100));
            Decimal gstAmount =  postLineItemTotalAmount * (gst / 100);

            Decimal roundedExpectedLineItemTotal = customerAskingPrice - tcsAmount - gstAmount.setScale(2);

            List<OrderItem> lineItems = [SELECT Id,Product2.Name,Product2.Description,Discount__c,Grand_Total__c,Overall_Total__c,Quantity,TotalPrice,Product2.HSN_Code__c,Product2.Category__c FROM OrderItem WHERE OrderId = :recordId AND Product2.Parent_Product__c = FALSE];

        if(TotalPrice > roundedExpectedLineItemTotal){
            for(OrderItem orderItem : lineItems){
                if(!categoryTotalAmountMap.containsKey(orderItem.Product2.Category__c)){
                    categoryTotalAmountMap.put(orderItem.Product2.Category__c,orderItem.Overall_Total__c);
                }else{
                    Decimal totalAmount = categoryTotalAmountMap.get(orderItem.Product2.Category__c) + orderItem.Overall_Total__c;
                    categoryTotalAmountMap.put(orderItem.Product2.Category__c,totalAmount);
                }
            }
            List<DiscountCategoryInfo__mdt> discountCategoryMeta = [SELECT Id, Item_Category__c, Min_Discount__c, Max_Discount__c, Priority__c FROM DiscountCategoryInfo__mdt WHERE Item_Category__c IN :categoryTotalAmountMap.keyset() ORDER BY Priority__c ];
            Integer totalElements = discountCategoryMeta.size();
            Integer currentIndex = 0;

            for(DiscountCategoryInfo__mdt dci : discountCategoryMeta ){
                Decimal categoryTotalAmount = categoryTotalAmountMap.get(dci.Item_Category__c);
                Decimal maxDiscountAppliedAmount = categoryTotalAmount - (categoryTotalAmount * (dci.Max_Discount__c / 100));
                Boolean isEqualOrLessThanExpected = checkAmountEqualToExpectdedOne(roundedExpectedLineItemTotal,categoryTotalAmountMap,dci.Item_Category__c,maxDiscountAppliedAmount);
                if(isEqualOrLessThanExpected){
                    Decimal appliedDiscount =  getExactDiscountPercentage(roundedExpectedLineItemTotal,categoryTotalAmountMap,dci.Item_Category__c,categoryTotalAmount,categoryDiscountMap);
                    if(appliedDiscount >= dci.Min_Discount__c && appliedDiscount <= dci.Max_Discount__c){
                        categoryDiscountMap.put(dci.Item_Category__c,appliedDiscount);
                        Decimal discountedAmount = categoryTotalAmount - (categoryTotalAmount * (appliedDiscount / 100));
                        categoryTotalAmountMap.put(dci.Item_Category__c,discountedAmount);
                        break;
                    }else{
                        if(currentIndex == totalElements - 1) {
                            categoryDiscountMap.put(dci.Item_Category__c,appliedDiscount);
                            Decimal discountedAmount = categoryTotalAmount - (categoryTotalAmount * (appliedDiscount / 100));
                            categoryTotalAmountMap.put(dci.Item_Category__c,discountedAmount);
                        }else{
                            Decimal minDiscountAppliedAmount = categoryTotalAmount - (categoryTotalAmount * (dci.Min_Discount__c / 100));
                            categoryTotalAmountMap.put(dci.Item_Category__c,minDiscountAppliedAmount);
                            categoryDiscountMap.put(dci.Item_Category__c,dci.Min_Discount__c);
                        }
                    }
                    
                  
                }else{
                    if(currentIndex == totalElements - 1) {
                        Decimal appliedDiscount =  getExactDiscountPercentage(roundedExpectedLineItemTotal,categoryTotalAmountMap,dci.Item_Category__c,categoryTotalAmount,categoryDiscountMap);
                        categoryDiscountMap.put(dci.Item_Category__c,appliedDiscount);
                        Decimal discountedAmount = categoryTotalAmount - (categoryTotalAmount * (appliedDiscount / 100));
                        categoryTotalAmountMap.put(dci.Item_Category__c,discountedAmount);

                    }else{
                        categoryTotalAmountMap.put(dci.Item_Category__c,maxDiscountAppliedAmount);
                        categoryDiscountMap.put(dci.Item_Category__c,dci.Max_Discount__c);
                    }
                    
                }
                currentIndex++;
            }
        }else{
            Decimal amountNeedToBeAdded = TotalPrice - roundedExpectedLineItemTotal;
            Integer lineItemsSize = lineItems.Size();
            Decimal differencePercentage = (roundedExpectedLineItemTotal - TotalPrice) / TotalPrice * 100;

            for (OrderItem item : lineItems) {
                item.Discount__c = 0 - differencePercentage; 
            }
        }
            
            
            for(OrderItem orderItem :lineItems){
                OrderItemWrapper wrap = new OrderItemWrapper();
                wrap.Id = orderItem.Id;
                wrap.productName = orderItem.Product2.Name;
                wrap.itemCategory = orderItem.Product2.Category__c;
                wrap.minDiscount = itemCategoryMap.get(wrap.itemCategory).Min_Discount__c;
                wrap.maxDiscount = itemCategoryMap.get(wrap.itemCategory).Max_Discount__c;
                if (categoryDiscountMap.containsKey(wrap.itemCategory)) {
                    wrap.appliedDiscount =categoryDiscountMap.get(wrap.itemCategory);
                }else{
                    wrap.appliedDiscount = orderItem.Discount__c;
                }
                wrap.totalAmount = orderItem.Overall_Total__c - (orderItem.Overall_Total__c * (wrap.appliedDiscount / 100));
                wrap.rowId = Constants.ROW+rowNum;
                wrap.listPrice = orderItem.TotalPrice;
                orderItemWrapperList.add(wrap);
                rowNum ++;
            }
            return orderItemWrapperList;

        } catch (Exception e) {
            System.debug('error'+e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static OrderTotalAmountWrapper getTaxValuesForOrder(Decimal customerAskingPrice,Decimal gst,Decimal tcs,List<OrderItemWrapper> orderItemWrapper){
        try {
            Decimal lineItemTotal = 0;
            OrderTotalAmountWrapper quoteTotalWrap = new OrderTotalAmountWrapper();
            Decimal postGstAmount = customerAskingPrice / (1 + (tcs / 100));
            quoteTotalWrap.tcsAmount = postGstAmount * (tcs / 100);
            Decimal postLineItemTotalAmount = postGstAmount / (1 + (gst / 100));
            quoteTotalWrap.gstAmount =  postLineItemTotalAmount * (gst / 100);
            for (OrderItemWrapper orderItem : orderItemWrapper ){
                lineItemTotal += orderItem.totalAmount;
            }
            Decimal roundedExpectedLineItemTotal = customerAskingPrice - quoteTotalWrap.tcsAmount - quoteTotalWrap.gstAmount.setScale(2);
            quoteTotalWrap.grandTotal = lineItemTotal +  quoteTotalWrap.gstAmount + quoteTotalWrap.tcsAmount;
            
            quoteTotalWrap.tcsAmount = quoteTotalWrap.tcsAmount.setScale(2);
            quoteTotalWrap.gstAmount= quoteTotalWrap.gstAmount.setScale(2);
            quoteTotalWrap.grandTotal = quoteTotalWrap.grandTotal.setScale(2);
            quoteTotalWrap.expectedLineItemTotal = roundedExpectedLineItemTotal.setScale(2);
            quoteTotalWrap.actuallineItemTotal = lineItemTotal.setScale(2);
            return quoteTotalWrap;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static Boolean checkAmountEqualToExpectdedOne(Decimal askingPrice,Map<String,Decimal> categoryTotal,String category,Decimal totalAmount){
        categoryTotal.put(category,totalAmount);
        Decimal overallTotal = 0;
        for (Decimal value : categoryTotal.values()) {
            overallTotal += value;
        }
        if(askingPrice >= overallTotal){
            return true;
        }else{
            return false;
        }
    }

    private static Decimal getExactDiscountPercentage(Decimal askingPrice,Map<String,Decimal> categoryTotal,String category,Decimal categoryTotalAmount,Map<String,Decimal> categoryDiscountMap){
        
        Decimal expectedAmount = 0;
        for(String itemCategory : categoryTotal.keyset()){
            if(itemCategory != category){
                expectedAmount = expectedAmount +  categoryTotal.get(itemCategory);
            }
        }
        if(expectedAmount == 0){
            expectedAmount = askingPrice;
        }else{
            expectedAmount = askingPrice - expectedAmount;
        }
        Decimal discountPercentage = ((categoryTotalAmount - expectedAmount) / categoryTotalAmount) * 100;
        return discountPercentage;
    }

    @AuraEnabled
    public static List<OrderItemWrapper> changeDiscountValues(List<AppliedDiscountChangesWrapper> records,List<OrderItemWrapper> orderItemWrapper){
        Map<String,Decimal> recordsMap = new Map<String,Decimal>();
        Map<String,Decimal> categoryWithAppliedDiscount = new Map<String,Decimal>();
        try {
            for(AppliedDiscountChangesWrapper wrap : records){
                recordsMap.put(wrap.id,Decimal.ValueOf(wrap.appliedDiscount));
            }
            for(OrderItemWrapper orderItemWrap : orderItemWrapper ){
                if(recordsMap.containsKey(orderItemWrap.rowId)){
                    Decimal originalValue =  orderItemWrap.listPrice;
                    orderItemWrap.appliedDiscount = recordsMap.get(orderItemWrap.rowId);
                    orderItemWrap.totalAmount = originalValue - (originalValue * (orderItemWrap.appliedDiscount/100));
                    categoryWithAppliedDiscount.put(orderItemWrap.itemCategory,orderItemWrap.appliedDiscount);
                }
            }

            for(OrderItemWrapper orderItemWrap : orderItemWrapper ){
                if(categoryWithAppliedDiscount.containsKey(orderItemWrap.itemCategory)){
                    orderItemWrap.appliedDiscount = categoryWithAppliedDiscount.get(orderItemWrap.itemCategory);
                }
            }


            return orderItemWrapper;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }


    @AuraEnabled
    public static void applyDiscountToOrder(List<OrderItemWrapper> orderItemWrapper,String recordId,Decimal askingPrice){
        List<OrderItem> orderItemList = new List<OrderItem>();
        try {
            for(OrderItemWrapper orderItem : orderItemWrapper){
                OrderItem q = new OrderItem();
                q.Id = orderItem.Id;
                q.Discount__c = orderItem.appliedDiscount;
                q.Overall_Total__c = orderItem.totalAmount;
                q.ForceUpdate__C = true;
                orderItemList.add(q);
            }
            update orderItemList;

            Order o = new Order();
            o.Id = recordId;
            o.Price_Recalculated__c = true;
            o.Asking_Price__c = askingPrice;

            update o;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public without sharing class OrderTotalAmountWrapper{
        @AuraEnabled
        public Decimal gstAmount { get; set; }
        @AuraEnabled
        public Decimal tcsAmount { get; set; }
        @AuraEnabled
        public Decimal expectedLineItemTotal { get; set; }
        @AuraEnabled
        public Decimal actuallineItemTotal { get; set; }
        @AuraEnabled
        public Decimal grandTotal { get; set; }
    }
    
    public without sharing class OrderItemWrapper {
        @AuraEnabled
        public String Id { get; set; }
        @AuraEnabled
        public String productName { get; set; }
        @AuraEnabled
        public String itemCategory { get; set; }
        @AuraEnabled
        public Decimal minDiscount { get; set; }
        @AuraEnabled
        public Decimal maxDiscount { get; set; }
        @AuraEnabled
        public Decimal appliedDiscount { get; set; }
        @AuraEnabled
        public Decimal totalAmount { get; set; }
        @AuraEnabled
        public String rowId { get; set; }
        @AuraEnabled
        public Decimal listPrice {get;set;}
    }

    public without sharing class AppliedDiscountChangesWrapper{
        @AuraEnabled
        public String appliedDiscount { get; set; }
    
        @AuraEnabled
        public String id { get; set; }
    }
}