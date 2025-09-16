public class AM_ESignPdfExtension {
    public String imageURL { get; set; }
    public Case caseRecord { get; set; }
    
    public AM_ESignPdfExtension(ApexPages.StandardController controller) {
        this.caseRecord = (Case)controller.getRecord();
        this.imageURL = ApexPages.currentPage().getParameters().get('imageURL');
    }
}