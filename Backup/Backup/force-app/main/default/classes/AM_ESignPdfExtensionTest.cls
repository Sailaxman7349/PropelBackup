@isTest
public class AM_ESignPdfExtensionTest {
    
    @isTest
    static void testESignPdfExtension() {
        
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New'
        );
        insert testCase;
        
        PageReference pageRef = Page.AM_ESignPage; 
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('imageURL', 'https://example.com/image.png');
        
        ApexPages.StandardController sc = new ApexPages.StandardController(testCase);
        AM_ESignPdfExtension extension = new AM_ESignPdfExtension(sc);
        
        System.assertEquals('https://example.com/image.png', extension.imageURL);
        System.assertEquals(testCase.Id, extension.caseRecord.Id);
    }
}