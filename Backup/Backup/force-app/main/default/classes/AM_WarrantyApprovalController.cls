@RestResource(urlMapping='/warrantyApproval/*')
global class AM_WarrantyApprovalController {

    private static ResponseHandler handleRequest(){
      AM_WarrantyApprovalRestService warrantyApprovalObj = new AM_WarrantyApprovalRestService();
      return warrantyApprovalObj.execute();
    }

    @HttpPost
    global static ResponseHandler handlePost(){
        return handleRequest();
    }
    
}