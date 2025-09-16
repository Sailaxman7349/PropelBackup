@IsTest
public without sharing  class TestDataFactory {
    
    public static User buildUser(String profileName,String username,String email,String alias,String lastName,String timeZoneSidKey,String localeSidKey
    ,String emailEncodingKey,String languageLocaleKey){
        List<Profile> profileVar = [SELECT Id FROM Profile WHERE Name =:profileName];
        
        return new User (
            ProfileId = profileVar.get(0).Id,
        Username = username,
        Email = email,
        Alias = alias,
        LastName = lastName,
        TimeZoneSidKey = timeZoneSidKey,
        LocaleSidKey = localeSidKey,
        EmailEncodingKey = emailEncodingKey,
        LanguageLocaleKey = languageLocaleKey
            );
    }
    
    public static AM_Travel__c createTravelRecord(String accountId){
        AM_Travel__c teRecord = new AM_Travel__c();
        teRecord.Company_Name__c= accountId;
        // teRecord.Date__c = System.today();
        teRecord.Main_Category__c = 'Others';
        teRecord.From_Date__c = System.today();
        teRecord.To_Date__c = System.today() + 5;
        
        return teRecord;
    }
    
    
    
    public static Account buildAccount(String accName){
        return new Account(Name = accName);
    }
    public static Account buildAccountWithBankAccount(String accName, Id bankId){
        return new Account(Name = accName);
    }
    public static Contact buildContact(String conFirstName,String conLastName,String email,Id accId){
        return new Contact (FirstName = conFirstName,LastName = conLastName,Email = email, AccountId = accId);
    }
    public static Case buildCase(Id accountId, Id contactId, String subject, String description, String status, String priority) {
        return new Case(
            AccountId = accountId,
        ContactId = contactId,
        Subject = subject,
        Description = description,
        Status = status,
        Priority = priority
            );
    }
    public static Case buildCaseWithRecordType(Id recordTypeId){
        return new Case (recordTypeId = recordTypeId);
    }
    
    public static Contact buildContactWithOutEmail(String conFirstName,String conLastName,Id accId){
        return new Contact (FirstName = conFirstName,LastName = conLastName,AccountId = accId);
    }
    public static Opportunity buildOpportunity(String oppName,Date CloseDate,Id accId,String StageName){
        return new Opportunity(Name = oppName,CloseDate = CloseDate,AccountId = accId,StageName = StageName );
    }
    
    public static Quote buildQuote(String quoteName,Id oppId,Id contactId){
        return new Quote(Name = quoteName,OpportunityId = oppId,ContactId = contactId);
    }
    public static Quote buildQuoteWithPriceBook(String quoteName,Id oppId,Id pbId){
        return new Quote(Name = quoteName,OpportunityId = oppId,Pricebook2Id=pbId);
    }
    public static QuoteLineItem buildQLI(Id quoteId,Decimal unitPrice,Integer quantity,Id productId,Id priceBookEntryId){
        return new QuoteLineItem(QuoteId = quoteId,UnitPrice = unitPrice,Quantity=quantity,Product2Id=productId,PricebookEntryId=priceBookEntryId);
    }
    public static Product2 buildProduct(String name,Integer hsnCode,String category){
        return new Product2(Name = name,HSN_Code__c=hsnCode,Category__c = category);
    }
    public static Pricebook2 buildPriceBook(){
        return  new Pricebook2(
            Id = Test.getStandardPricebookId(),
        IsActive = true
            );
    }
    public static PriceBookEntry buildPriceBookEntry(Id productId,Id PricebookId){
        return new PricebookEntry(
            Pricebook2Id = PricebookId,
        Product2Id = productId,
        UnitPrice = 100,
        IsActive = true
            );
    }
    public static ContentVersion buildContentVersion(String Title,String PathOnClient,Blob VersionData){
        return new ContentVersion(Title = Title,PathOnClient = PathOnClient,VersionData = VersionData);
    }
    
    public static ContentDocumentLink buildContentDocumentLink(Id LinkedEntityId,Id ContentDocumentId){
        return new ContentDocumentLink(LinkedEntityId = LinkedEntityId,ContentDocumentId = ContentDocumentId);
    }
    
    public static EmailTemplate buildEmailTemplate(String Name,String devName,String Body,String Subject,Id FolderId,String TemplateType){
        return new EmailTemplate(Name = Name,DeveloperName = Name,Body = Body,Subject = Subject,FolderId = FolderId,TemplateType = TemplateType);
    }
    public static Quote buildQuoteWithAccount(String quoteName,Id oppId,Id accountId){
        return new Quote(Name = quoteName,OpportunityId = oppId,Customer__c =accountId);
    }
    public static DiscountCategoryInfo__mdt buildDiscountCategoryMeta(String category,Decimal minDiscount,Decimal maxDiscount,Integer priority){
        return new DiscountCategoryInfo__mdt (DeveloperName = category,Item_Category__c = category,Min_Discount__c = minDiscount,Max_Discount__c = maxDiscount,Priority__c = priority );
    }
    
    public static AM_Travel__c buildTravel(Date travelDate){
        return new AM_Travel__c (From_Date__c = travelDate);
    }
    
    public static AM_Expense__c buildExpense(String expenseName){
        return new AM_Expense__c(Name = expenseName);
    }
    
    public static AM_Claim__c buildClaim(String claimName, String claimPeriod){
        return new AM_Claim__c(Name = claimName, Period__c = claimPeriod);
    }
    
    public static AM_Expense_Policy__c buildExpensePolicy(String cader){
        return new AM_Expense_Policy__c(Name = cader);
    }
    
    public static UserRole buildRole(String roleName){
        return new UserRole(Name = roleName);
    }
    
    public static List<OrderItem> createTestOrderItems2(Id orderId) {
        List<OrderItem> testOrderItems = new List<OrderItem>();
        
        Product2 testProduct = new Product2(Category__c = 'Equipment',
        Name = 'Test Product');
        insert testProduct;
        
        //List<Pricebook2> standardPricebook = [SELECT Id FROM Pricebook2 WHERE IsStandard = true];
        PricebookEntry testPricebookEntry = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
        Product2Id = testProduct.Id,
        UnitPrice = 10.00,
        IsActive = true
            );
        insert testPricebookEntry;
        system.debug('testPricebookEntry: '+testPricebookEntry);
        
        OrderItem testOrderItem = new OrderItem(
            OrderId = orderId,
        Product2Id = testProduct.Id,
        PricebookEntryId = testPricebookEntry.Id,
        Quantity = 5,
        Overall_Total__c =5,
        UnitPrice = 5);
        testOrderItems.add(testOrderItem);
        insert testOrderItems;
        return testOrderItems;
    }
    
    public static Order buildOrder(Id accId,Id OppId, Id quoteId, Date startDate, String status){
        return new Order(AccountId = accId,OpportunityId = OppId,QuoteId = quoteId, Status = status, EffectiveDate = startDate);
    }
    
    public static OrderItem buildOrderItem(Id orderId,Decimal unitPrice,Integer quantity,Id productId,Id priceBookEntryId){
        return new OrderItem(OrderId = orderId,UnitPrice = unitPrice,Overall_Total__c =unitPrice, Quantity=quantity,Product2Id=productId,PricebookEntryId=priceBookEntryId);
    }
    
    public static Order buildOrderWithPricebook(Id accId,Id OppId, Id quoteId, Date startDate, String status,id priceBookId){
        return new Order(AccountId = accId,OpportunityId = OppId,QuoteId = quoteId, Status = status, EffectiveDate = startDate,Pricebook2Id=priceBookId);
    }
    
    public static ContentWorkspace buildContentWorkspace(String name){
        return new ContentWorkspace(Name = name);
    }
    
    public static Flowsheet__c buildFlowSheet(String oppId){
        return new Flowsheet__c(Opportunity__c = oppId);
    }
    
    public static Layout__c buildLayout(String oppId){
        return new Layout__c(Opportunity__c = oppId);
    }
    public static Quote buildQuoteWithContact(String quoteName,Id oppId,Id accountId,Id contactId){
        return new Quote(Name = quoteName,OpportunityId = oppId,Customer__c =accountId,ContactId = contactId );
    }
    public static Equipment_Gate_Dispatch__c buildEGD(String district,String state,String name,String postCode,String documentType){
        return new Equipment_Gate_Dispatch__c(SH_District__c=district,SH_State__c=state,SH_Name__c=name,SH_Post_Code__c=postCode,Document_Type__c=documentType);
    }
    public static Trainee_Details__c buildTraineeDetails(Id caseId,String traineeName,String designation,String phone,String email){
        return new Trainee_Details__c(Case__c = caseId,Trainee_Name__c=traineeName,Designation__c=designation,Phone__c=phone,Email__c=email);
    }
    
    public static Service_Visit_Report__c buildSVR(Id caseId){
        return new Service_Visit_Report__c(Case__c = caseId);
    }
    
    public static UE_and_MP_Service_Report__c buildueMpServiceReport(Id svrId){
        return new UE_and_MP_Service_Report__c(Service_Visit_Report__c = svrId);
    }
    
    public static Jaw_Crusher__c buildJawCrusherRecord(String name){
        return new Jaw_Crusher__c(Name = name);
    }
    
    public static Cone_AVC_and_Sand_Master__c buildConeAvcSandMasterRecord(String name){
        return new Cone_AVC_and_Sand_Master__c(Name = name);
    }
    
    public static AVC_and_Sand_Master_Interlocking__c buildAvcSmInterlockingRecord(String name){
        return new AVC_and_Sand_Master_Interlocking__c(Name = name);
    }
    
    public static Cone_QM_and_PM__c buildConeQmPmRecord(String name){
        return new Cone_QM_and_PM__c(Name = name);
    }
    
    public static QM_and_PM_Interlocking__c buildQmPInterlockingRecord(String name){
        return new QM_and_PM_Interlocking__c(Name = name);
    }
    
    public static VSI__c buildvsiRecord(String name){
        return new VSI__c(Name = name);
    }
    
    public static Feeder__c buildfeederRecord(String name){
        return new Feeder__c(Name = name);
    }
    
    public static Screen_1__c buildscreen1Record(String name){
        return new Screen_1__c(Name = name);
    }
    
    public static Sand_Washer__c buildsandWasherRecord(String name){
        return new Sand_Washer__c(Name = name);
    }
    
    public static Ecowash__c buildecowashRecord(String name){
        return new Ecowash__c(Name = name);
    }
    
    public static Prowash__c buildprowashRecord(String name){
        return new Prowash__c(Name = name);
    }
    public static AM_Travel__c buildServiceDAR(Id recordTypeId,DateTime fromDate,DateTime to,String address1,
    String country,String state,String city,String districtClass,String postalCode){
        return new AM_Travel__c(RecordTypeId = recordTypeId,From_Date__c =fromDate,To_Date__c =to,Address_1__c =address1,Country__c =country,
        State__c =state,District__c =city,Postal_Code__c =postalCode,District_Class__c =districtClass );
    }
    public static AM_Travel__c buildServiceDARWithCase(Id recordTypeId,DateTime fromDate,DateTime to,String address1,
    String country,String state,String city,String districtClass,String postalCode,Id caseId){
        return new AM_Travel__c(RecordTypeId = recordTypeId,From_Date__c =fromDate,To_Date__c =to,Address_1__c =address1,Country__c =country,
        State__c =state,District__c =city,Postal_Code__c =postalCode,District_Class__c =districtClass,Case__c = caseId );
    }
    public static AM_Expense_Policy__c buildServiceExpensePolicy(Id recordTypeId,String cader,
    Decimal aHotel,Decimal aDaily,Decimal bHotel,Decimal bDaily,Decimal cHotel,Decimal cDaily){
        return new AM_Expense_Policy__c(RecordTypeId = recordTypeId,Name =cader,AM_A_Class_Cities_Hotel__c =aHotel,AM_A_Class_Cities_Daily_Allowance__c =aDaily,AM_B_Class_Cities_Hotel__c =bHotel,
        AM_B_Class_Cities_Daily_Allowance__c =bDaily,AM_C_Class_Cities_Hotel__c =cHotel,AM_C_Class_Cities_Daily_Allowance__c =cDaily);
    }
    public static SO_Summary__c buildSOSummary(String soldTo, String salesDocNumber, String complaintActivityId) {
        return new SO_Summary__c(
            Sold_To__c = soldTo,
            Sales_Doc_Number__c = salesDocNumber,
            Complaint_Activity_Id__c = complaintActivityId
        );
    }
    public static List<SO_Summary_Line_Item__c> buildSOSummaryLineItems(Id soSummaryId) {
        return new List<SO_Summary_Line_Item__c>{
            new SO_Summary_Line_Item__c(
                SO_Summary__c = soSummaryId,
                Material__c = 'Material 1',
                Material_Description__c = 'Description 1'
            ),
            new SO_Summary_Line_Item__c(
                SO_Summary__c = soSummaryId,
                Material__c = 'Material 2',
                Material_Description__c = 'Description 2'
            )
        };
    }
    public static Warranty_Approval__c createWarrantyApproval(String saleOrderNumber, String soldToParty) {
        return new Warranty_Approval__c(
            Sale_Order_Number__c = saleOrderNumber,
            Sold_To_Party__c = soldToParty
        );
    }

    public static List<Warranty_Approval_Line_Item__c> createWarrantyApprovalLineItem(Id warrantyApprovalId) {
        return new List<Warranty_Approval_Line_Item__c>{
            new Warranty_Approval_Line_Item__c(
                Warranty_Approval__c = warrantyApprovalId,
                Material__c = 'Material 1',
                Material_Description__c = 'MaterialDescription1'
            ),
            new Warranty_Approval_Line_Item__c(
                Warranty_Approval__c = warrantyApprovalId,
                Material__c = 'Material 2',
                Material_Description__c = 'MaterialDescription 2'
            )
            };
}
}