/**
* @description The SObjectUtil class provides utility methods for working with Salesforce sObjects and their metadata.
* It offers functionalities such as retrieving sObject describe information, field and fieldset mappings,
* getting field values from sObjects, and more.
**/
public class SObjectUtil { 
    /**
    * @description Returns global describe Map
    */
        public static Map<String, Schema.SObjectType> GlobalDescribe {
            get {
                if (GlobalDescribe == null) {
                    GlobalDescribe = Schema.getGlobalDescribe();
                }
                return GlobalDescribe;
            }
            private set;
        }
        
        /**
    * @description Retrieves the sObject type based on the sObject API name.
    * @param sobjectName The sObject API name.
    * @return The sObject type.
    */
        /* public static Schema.SObjectType getSObjectType(String sobjectName) {
    return GlobalDescribe.get(sobjectName);
    }*/
        
        /**
    * @description Retrieves the describe information of an sObject.
    * @param sobjectName The sObject API name.
    * @return The describe result of the sObject.
    */
        public static Schema.DescribeSObjectResult getDescribeSObject(String sobjectName) {
            return GlobalDescribe.get(sobjectName).getDescribe();
        }
        
        /**
    * @description Retrieves the field map of an sObject.
    * Throws a null pointer exception if an invalid sObject API name is passed.
    * @param sObjectName The sObject API name.
    * @return The field map of the sObject.
    */
        public static Map<String, Schema.SObjectField> getSObjectFieldMap(String sObjectName) {
            Map<String, Schema.SObjectField> fieldMap = getDescribeSObject(sObjectName).fields.getMap();
            return fieldMap;
        }
        
        /**
    * @description Retrieves the fieldset map of an sObject.
    * Throws a null pointer exception if an invalid sObject API name is passed.
    * @param sObjectName The sObject API name.
    * @return The fieldset map of the sObject.
    */
        /*public static Map<String, Schema.FieldSet> getSObjectFieldSetMap(String sObjectName) {
    Map<String, Schema.FieldSet> fieldsetMap = getDescribeSObject(sObjectName).fieldSets.getMap();
    return fieldsetMap;
    }*/
        
        /**
    * @description Retrieves a specific field of an sObject.
    * Throws a null pointer exception if an invalid sObject API name or field name is passed.
    * @param sObjectName The sObject API name.
    * @param fieldName The field name.
    * @return The sObject field.
    */
        public static Schema.SObjectField getSObjectField(String sObjectName, String fieldName) {
            Schema.SObjectField sobjectField = getSObjectFieldMap(sObjectName).get(fieldName);
            return sobjectField;
        }
        
        /**
    * @description Retrieves the describe information of a specific field of an sObject.
    * Throws a null pointer exception if an invalid sObject API name or field name is passed.
    * @param sObjectName The sObject API name.
    * @param fieldName The field name.
    * @return The describe result of the field.
    */
        /* public static Schema.DescribeFieldResult getDescribeField(String sObjectName, String fieldName) {
    Schema.DescribeFieldResult describeField = getSObjectField(sObjectName, fieldName).getDescribe();
    return describeField;
    }*/
        
        /**
    * @description Retrieves a specific fieldset of an sObject.
    * Throws a null pointer exception if an invalid sObject API name or fieldset name is passed.
    * @param sObjectName The sObject API name.
    * @param fieldSetName The fieldset name.
    * @return The sObject fieldset.
    */
        /* public static Schema.FieldSet getSObjectFieldSet(String sObjectName, String fieldSetName) {
    Schema.FieldSet sobjectField = getSObjectFieldSetMap(sObjectName).get(fieldSetName);
    return sobjectField;
    }*/
        
        /**
    * @description Retrieves the fieldset members of a specific fieldset of an sObject.
    * Throws a null pointer exception if an invalid sObject API name or fieldset name is passed.
    * @param sObjectName The sObject API name.
    * @param fieldSetName The fieldset name.
    * @return The list of fieldset members.
    */
        /* public static List<Schema.FieldSetMember> getFieldsetMembers(String sObjectName, String fieldSetName) {
    List<Schema.FieldSetMember> fields = getSObjectFieldSet(sObjectName, fieldSetName).getFields();
    return fields;
    }*/
        
        /**
    * @description Retrieves all field names of an sObject.
    * Throws a null pointer exception if an invalid sObject API name is passed.
    * @param sObjectName The sObject API name.
    * @param fieldSetMembers Optional parameter. If passed, any parent fields will be added to the container.
    * @return The list of all field names.
    */
        public static List<String> getAllFieldNames(String sObjectName, List<Schema.FieldSetMember> fieldSetMembers) {
            Map<String, Schema.SObjectField> fieldMap = getSObjectFieldMap(sObjectName);
            
            Set<String> fieldNames = new Set<String>();
            // add all fields from the describe
            for (String field : fieldMap.keySet()) {
                fieldNames.add(field);
            }
            // if fieldSet members are passed as the second parameter, add them to the container
            if (fieldSetMembers != null && !fieldSetMembers.isEmpty()) {
                for (Schema.FieldSetMember field : fieldSetMembers) {
                    if (!fieldNames.contains(field.getFieldPath().toLowerCase())){
                        fieldNames.add(field.getFieldPath().toLowerCase());
                    }
                }
            }
            return new List<String>(fieldNames);
        }
        
        /**
    * @description Retrieves unique lookup Ids from a list of sObjects.
    * @param sobjectList The list of sObjects.
    * @param fieldName The lookup field API name.
    * @return The set of unique lookup Ids.
    */
        /* public static Set<Id> getLookupIds(List<SObject> sobjectList, String fieldName) {
    Set<Id> ids = new Set<Id>();
    
    for (SObject sobj : sobjectList) {
    if (String.isNotBlank((String) sobj.get(fieldName))){
    ids.add((Id) sobj.get(fieldName));
    }
    }
    
    return ids;
    }
    
    /**
    * @description Retrieves unique external Ids from a list of sObjects.
    * @param sobjectList The list of sObjects.
    * @param fieldName The external Id field API name.
    * @return The set of unique external Ids.
    */
        /*public static Set<String> getExternalIds(List<SObject> sobjectList, String fieldName) {
    Set<String> extIds = new Set<String>();
    
    for (SObject sobj : sobjectList) {
    if (String.isNotBlank((String) sobj.get(fieldName))){
    extIds.add((String) sobj.get(fieldName));
    }
    }
    
    return extIds;
    }*/
        
        /**
    * @description Retrieves the API name of an object based on its label.
    * @param objectLabel The label of the object.
    * @return The API name of the object, or null if not found.
    */
        @AuraEnabled
        public static String getObjectApiNameByLabel(String objectLabel) {
            for (Schema.SObjectType objectType : GlobalDescribe.values()) {
                Schema.DescribeSObjectResult objectDescribe = objectType.getDescribe();
                
                if (objectDescribe.getLabel().equalsIgnoreCase(objectLabel)) {
                    return objectDescribe.getName();
                }
            }
            return null;
        }
        /**
     * @description Converts a given value to the specified data type based on the provided field data type string.
     *
     * @param fieldDataTypeString The string representing the data type of the field.
     * @param value The value to be converted.
     * @return The converted value based on the specified data type.
     */
        public static Object castValue(String fieldDataTypeString, Object value) {
            if (value != null && value != ''){
            if (fieldDataTypeString == 'STRING' || fieldDataTypeString == 'TEXTAREA') {
                return String.valueOf(value);
            } else if (fieldDataTypeString == 'INTEGER') {
                return Integer.valueOf(value);
            } else if (fieldDataTypeString == 'PHONE') {
                return String.valueOf(value);
            } else if (fieldDataTypeString == 'URL') {
                return String.valueOf(value);
            } else if (fieldDataTypeString == 'FAX') {
                return String.valueOf(value);
            } else if (fieldDataTypeString == 'DOUBLE') {
                return Double.valueOf(value);
            } else if (fieldDataTypeString == 'DECIMAL' || fieldDataTypeString == 'PERCENT' || fieldDataTypeString == 'CURRENCY') {
                return Decimal.valueOf(String.valueOf(value));
            } else if (fieldDataTypeString == 'ID' || fieldDataTypeString == 'LONG') {
                return value;
            } else if (fieldDataTypeString == 'PICKLIST') {
                return String.valueOf(value);
            } else if (fieldDataTypeString == 'BOOLEAN') {
                String booleanLowerCase = String.valueOf(value).toLowerCase();
                return Boolean.valueOf(booleanLowerCase);
            } else if (fieldDataTypeString == 'DATE') {
                String valueString = String.valueOf(value);
                    return Date.valueOf(valueString); 
            }else if (fieldDataTypeString == 'DATETIME') {
                String valueString = String.valueOf(value);
                    return DateTime.valueOf(valueString); 
            }
            }
            return null;  
        }
    }