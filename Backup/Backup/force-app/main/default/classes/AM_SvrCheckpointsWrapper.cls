public with sharing class AM_SvrCheckpointsWrapper {
    public Integer slNo             { get; set; }
    public String checkPoint        { get; set; }
    public String parameter         { get; set; }
    public String evaluationMethod  { get; set; }
    public Boolean status           { get; set; }
    public Boolean statusRlc        { get; set; }
    public String remarks           { get; set; }
    public Boolean idleLoad         { get; set; }
    public Boolean stopCondition    { get; set; }
    public Boolean driveArrangement { get; set; }
    public Boolean others           { get; set; }
    public AM_SvrCheckpointsWrapper() {

    }
}