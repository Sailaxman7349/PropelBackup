public with sharing class AM_FormatRevoPagesWrapper {
    public String pdfDate {get; set;}
    public String month {get; set;}
    public Integer week {get; set;}
    public Boolean lastPage {get; set;}
    public List<TonnageDetailsWrapper> tonnageWrapper {get; set;}
    public List<HoursReadingsWrapper> hoursWrapper {get; set;}
    public List<RemarksWrapper> remarksWrapper {get; set;}
    public List<OtherRemarksWrapper> otherRemarksWrapper {get; set;}

    public AM_FormatRevoPagesWrapper() {
        tonnageWrapper = new List<TonnageDetailsWrapper>();
        hoursWrapper = new List<HoursReadingsWrapper>();
        remarksWrapper = new List<RemarksWrapper>();
        otherRemarksWrapper = new List<OtherRemarksWrapper>();
    }

    public class TonnageDetailsWrapper{
        public string description {get; set;}
        public String unit { get; set; }
        public Decimal qtyForTheDay { get; set; }
        public Decimal cumForTheMonth { get; set; }
        public Decimal cumTillDate { get; set; }
        public String remarks { get; set; }
    }

    public class HoursReadingsWrapper {
        public String description { get; set; }
        public String unit { get; set; }
        public Decimal hmrForTheDay { get; set; }
        public Decimal cumHmrForTheMonth { get; set; }
        public Decimal cumHmrTillDate { get; set; }
        public String remarks { get; set; }
    }

    public class RemarksWrapper {
        public String name { get; set; }
        public String remarks { get; set; }
    }

    public class OtherRemarksWrapper {
        public String name { get; set; }
        public String remarks { get; set; }
    }


}