@RestResource(urlMapping='/EquipmentGateDispatch/*')
global class AM_EquipmentGateDispatchController {

    private static ResponseHandler handleRequest(){
        AM_EquipmentGateDispatchHandler egdObj = new AM_EquipmentGateDispatchHandler();
        return egdObj.execute();
      }
  
      @HttpPost
      global static ResponseHandler handlePost() {
          return handleRequest();
      }
}