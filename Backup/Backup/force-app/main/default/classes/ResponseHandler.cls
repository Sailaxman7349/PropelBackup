global class ResponseHandler {
        public String status {get; set;}
        public Integer statusCode {get; set;}
        public String message {get;set;}
    	public String salesforceId {get;set;}
        public String complaintActivityId { get; set; }
        public List<Asset> assets { get; set; }
}