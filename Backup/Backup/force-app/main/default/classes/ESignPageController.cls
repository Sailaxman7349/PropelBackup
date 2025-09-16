global without sharing  class ESignPageController {
    
    public static ID objParentId{get;set;}
    public Static String imageURL{get;set;}
    
    public ESignPageController(){
        Id caseId = apexpages.currentpage().getparameters().get('Id');
            Case serviceCase = new Case();
        	serviceCase = [SELECT Id from Case Where Id =:caseId];
           	objParentId = caseId;
    }
        
        @RemoteAction 
        global static String saveSignature(String signatureBody, id parentId,String headerContent, String bodyContent){
            
            Attachment a = new Attachment();
            a.ParentId = parentId;
            a.Body = EncodingUtil.base64Decode(signatureBody);
            a.ContentType = 'image/png';
            a.Name = 'SampleAttachment';
            a.IsPrivate = False;
            
            try{
                insert a;
            }
            catch(exception e){
                system.debug('Line '+e.getLineNumber() + ' Cause '+e.getCause());
            }
            
            Attachment Signature = [select id,name from Attachment where id = : a.id ];
            return a.id;
        }
        @RemoteAction
        global static String saveAsPDF(String signatureId, id parentId,String headerContent, String bodyContent){
            
            Attachment signature = [select id,name from attachment where id = :signatureId ];
            
            imageURL='/servlet/servlet.FileDownload?file=';
            imageURL=imageURL+signature.id;
            
            PageReference PDf =  Page.ESignPdf;
            PDf.getParameters().put('Id',parentId);
            PDf.getParameters().put('imageURL',imageURL);
            PDf.getParameters().put('headerContent', headerContent);
        	PDf.getParameters().put('bodyContent', bodyContent);
            Attachment attach = new Attachment();
            Blob b ; 
            Try { b = PDf.getContentAsPDF(); }      
            catch (Exception e) {
            System.debug('Exception while generating PDF: ' + e.getMessage());
            return 'failure';
        }
            attach.Body = b;
            attach.Name = 'ESignDocumentpdf.pdf';
            attach.IsPrivate = false;
            attach.ParentId = parentId;
            try{
                insert attach;
                return attach.Id;       
            }
            catch(exception d){
                system.debug(d.getmessage());
                return 'failure';
            }        
            
        }
        
    }