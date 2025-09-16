/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 01-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public without sharing  class Constants {
    public static final String EmailTemplate = 'Quote_Template';
    public static final String QuoteContact = '{!Quote.Contact}';
    public static final String QuoteNumber = '{!Quote.QuoteNumber}';
    public static final String ROW = 'row-';
    public static final String CompanyName = 'Company Name : ';
    public static final String ContactName = 'Contact Name : ';
    public static final String ContactNumber = 'Contact Number : ';
    public static final String ContactEmail = 'Contact Email : ';
    public static final String Opportunity = 'Opportunity: ';
    public static final String Lead = 'Lead: ';
    public static final String ActivityCategory = 'Activity Category: ';
    public static final String ActivityPurpose = 'Activity Purpose: ';
    public static final String ActivityType = 'Activity Type: ';
    public static final String MainCategory = 'Main Category: ';
    public static final String Case_Number = 'Case: ';
    public static final String CallType = 'Call Type: ';
    public static final String CallName = 'Call Name/Purpose of Visit: ';
    public static final String CallCode = 'Call Code: ';

   
    public static final String OrderEmailTemplate = 'Proforma_Email_Template';
   	public static final String OrderContact = '{!Order.Contact__c}';
    public static final String OrderNumber = '{!Order.OrderNumber}';
    public static final String ProformaInvoice = 'Proforma Invoice';
    public static final String ProformaPDF = 'Proforma.pdf';

    public static final String Approver2Role = 'Officer Sales Operation';
    public static final String Approval2ManagerRole = 'Manager Sales Operation';
    public static final String Approver3Role = 'Manager HRD';
    public static final String Approver4Role = 'Manager Finance';
    public static final String OpenStatus = 'Open';
    public static final String RejectedStatus = 'Rejected';
    public static final String SubmittedStatus = 'Submitted';
    public static final String ApprovedbyManagerStatus = 'Approved by Manager';
    public static final String ApprovedbyOsoStatus = 'Approved by Officer Sales Operation';
    public static final String ApprovedbyManagerHRDStatus = 'Approved by Manager HRD';
    public static final String ApprovedbyManagerFinanceStatus = 'Approved by Manager Finance';

    public static final String PiAttachmentsFolderName = 'Proforma Invoice Attachments';
    public static final String QuoteAttachmentsFolderName = 'Quote Attachments';

    public static final String technicalApproval = 'Technical Approval';
    public static final String discountAppproval = 'Discount Approval';
    public static final String noApproval = 'No Approval';
    public static final String techApproval = 'Technical Approved';
    public static final String discApproval = 'Discount Approved';
    public static final String pdfSent = 'PDF Sent';
    public static final String Accepted = 'Accepted';
    public static final String Denied = 'Denied';

    public static final String domesticRecordTypeName = 'Domestic';
    public static final String internationalRecordTypeName = 'International';
    public static final String domesticRecordTypeNameService = 'Service_Domestic';

    public static final String caseEmailTemplate = 'Case_Training_Report_Template';
    public static final String CaseContact = '{!Case.Contact}';
    public static final String CaseNumber = '{!Case.Complaint_Activity_Id__c}';
    public static final String TrainingPdf = 'TrainingReport.pdf';
    public static final String TrainingReport = 'Training Report';
    public static final String svrPdfPathOnClient = 'Service Visit Report.pdf';
    public static final String svrVfPageName = 'AM_ServiceVisitReport';
    public static final String svrPdfType = 'Service Visit Report';
    public static final String svrPdfTitle = 'Service Visit Report';
    public static final String caseSvrEmailTemplate = 'Case_SVR_Template';

    public static final String pprPdfPathOnClient = 'Plant Performance Report.pdf';
    public static final String pprPdfTitle = 'Plant Performance Report';
    public static final String pprVfPageName = 'AM_PlantPerformanceReport';
    public static final String pprPdfType = 'Plant Performance Report';
    public static final String casePprEmailTemplate = 'Case_PPR_Template';

    public static final String rscPdfPathOnClient = 'RockSample Collection Report.pdf';
    public static final String rscPdfTitle = 'Rock Sample Collection Report';
    public static final String rscVfPageName = 'AM_RockSampleReport';
    public static final String rscPdfType = 'Rock Sample Collection Report';
    public static final String caseRscEmailTemplate = 'Case_RSC_Template';

    public static final String crPdfPathOnClient = 'Erection Report.pdf';
    public static final String crPdfTitle = 'Erection Report';
    public static final String crVfPageName = 'AM_CommissioningReport';
    public static final String crPdfType = 'Erection Report';
    public static final String caseCrEmailTemplate = 'Case_CR_Template';

    public static final String pjcPdfPathOnClient = 'Primary Station - Joint Commissioning Report.pdf';
    public static final String pjcPdfTitle = 'Primary Station - Joint Commissioning Report';
    public static final String pjcVfPageName = 'AM_JointCommissioingReport';
    public static final String pjcPdfType = 'Primary Station - Joint Commissioning Report';
    public static final String casePjcEmailTemplate = 'Case_PJC_Template';
    public static final String pjcRecordTypeName = 'Primary_Station';
    public static final String pjcHeaderName = 'PRIMARY STATION - JOINT COMMISSIONING CHECKLIST';

    public static final String sjcPdfPathOnClient = 'Secondary Station - Joint Commissioning Report.pdf';
    public static final String sjcPdfTitle = 'Secondary Station - Joint Commissioning Report';
    public static final String sjcVfPageName = 'AM_JointCommissioingReport';
    public static final String sjcPdfType = 'Secondary Station - Joint Commissioning Report';
    public static final String caseSjcEmailTemplate = 'Case_SJC_Template';
    public static final String sjcRecordTypeName = 'Secondary_Station';
    public static final String sjcHeaderName = 'SECONDARY STATION - JOINT COMMISSIONING CHECKLIST';

    public static final String tjcPdfPathOnClient = 'Tertiary Station - Joint Commissioning Report.pdf';
    public static final String tjcPdfTitle = 'Tertiary Station - Joint Commissioning Report';
    public static final String tjcVfPageName = 'AM_JointCommissioingReport';
    public static final String tjcPdfType = 'Tertiary Station - Joint Commissioning Report';
    public static final String caseTjcEmailTemplate = 'Case_TJC_Template';
    public static final String tjcRecordTypeName = 'Tertiary_Station';
    public static final String tjcHeaderName = 'TERTIARY STATION - JOINT COMMISSIONING CHECKLIST';

    public static final String caseJcEmailTemplate = 'Case_JC_Template';

    public static final String wrcPdfPathOnClient = 'Warranty Registration Certificate.pdf';
    public static final String wrcPdfTitle = 'Warranty Registration Certificate';
    public static final String wrcVfPageName = 'AM_WarrantyRegCertificate';
    public static final String wrcPdfType = 'Warranty Registration Certificate';
    public static final String caseWrcEmailTemplate = 'Case_WRC_Template';
}