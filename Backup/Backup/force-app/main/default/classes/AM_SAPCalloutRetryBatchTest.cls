@IsTest
private class AM_SAPCalloutRetryBatchTest {
    @TestSetup
    static void setupData()
    {
        AM_SAP_Callout_Log__c parentLog = new AM_SAP_Callout_Log__c(Sequence__c = 0,
                CalloutCount__c = 3,//.IsParentLog__c
                RequestJSON__c = 'smp' ,
                CalloutFailed__c = true,
                IsParentLog__c = true,
                EndPoint__c = 'xyz/ZAPI_BP_SRV_01/?$format=json'
                );
        insert parentLog;
        AM_SAP_Callout_Log__c childLog = new AM_SAP_Callout_Log__c(Sequence__c = 1,
                CalloutCount__c = 3,//.
                ParentLog__c = parentLog.Id,
                CalloutFailed__c = true,
                RequestJSON__c = 'smp' ,
                EndPoint__c = 'xyz/ZAPI_BP_SRV_01/first'
        );
        insert childLog;

    }
    @IsTest
    static void testExecute() {
        List<AM_SAP_Callout_Log__c> failedCallouts =
                                    [ SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                                                            CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id,
                                                    (SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                                                            CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id FROM AM_SAP_Callout_Logs__r)
                                                    FROM AM_SAP_Callout_Log__c
                                                    WHERE CalloutFailed__c = true
                                                    AND CalloutCount__c < 15 ];
        System.assertEquals(2, failedCallouts.size());
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new AM_CustomerCalloutMock());
        Database.executeBatch(new AM_SAPCalloutRetryBatch());
        Test.stopTest();
        failedCallouts = [ SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                                                CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id,
                                        (SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                                                CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id FROM AM_SAP_Callout_Logs__r)
                                        FROM AM_SAP_Callout_Log__c
                                        WHERE CalloutFailed__c = true
                                        AND CalloutCount__c < 15 ];
        System.assertEquals(0, failedCallouts.size());

    }

    @IsTest
    static void testExecuteOnSecondFailure() {
        List<AM_SAP_Callout_Log__c> failedCallouts =
        [ SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id,
        (SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id FROM AM_SAP_Callout_Logs__r)
        FROM AM_SAP_Callout_Log__c
        WHERE CalloutFailed__c = true
        AND CalloutCount__c < 15 ];
        System.assertEquals(2, failedCallouts.size());
        Test.startTest();
        Database.executeBatch(new AM_SAPCalloutRetryBatch());
        Test.stopTest();
        failedCallouts = [ SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id,
        (SELECT CalloutCount__c, CalloutFailed__c, IsParentLog__c, ParentExternalId__c, ParentLog__c, Error_Message__c, Order__c, Generic_Exception__c, Sequence__c, Callout_Time__c, ResponseJSON__c, RequestJSON__c, Status__c, Account__c, Callout_Name__c, Successful__c, EndPoint__c,
                CreatedById, CreatedDate, CurrencyIsoCode, Name, IsDeleted, OwnerId, Id FROM AM_SAP_Callout_Logs__r)
        FROM AM_SAP_Callout_Log__c
        WHERE CalloutFailed__c = true
        AND CalloutCount__c < 15 ];
        System.assertEquals(2, failedCallouts.size());

    }
}