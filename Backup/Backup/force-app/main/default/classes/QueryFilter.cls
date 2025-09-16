public with sharing class QueryFilter {
	private static final String WHITE_SPACE = ' ';
	private static final String COMMA_SEPRATOR = ', ';
	private static final String QUOTE_SEPRATOR = '\'';
	private static final String OPEN_PARANTHESIS = '(';
	private static final String CLOSE_PARANTHESIS = ')';
	private static final String TRUE_LITERAL = 'TRUE';
	private static final String FALSE_LITERAL = 'FALSE';
	private static final String NULL_LITERAL = 'NULL';

	private String field;
	private String operator;
	private Object value;
	private List<Object> values;
	private Boolean isDecimal;
	private Boolean isLiteralVal;
    private Integer intValue;
    private Boolean booleanValue;

	/**
	 * Create Instance of simple expression. LHS of expr is a field and RHS is a simple primitive type.
	 * @field sobject field name
	 * @Operator comparison operator for the expr
	 * @value value of Expr (Expr RHS). Type can be String, Number, Date, DateTime, ID, Boolean
	 **/
	public static QueryFilter newFilter(String field, String operator, Object value) {
		return new QueryFilter(field, operator, value, false);
	}
    
	/**
	 * Create Instance of simple expression. LHS of expr is a field and RHS is a literal value.
	 * @field sobject field name
	 * @Operator comparison operator for the expr
	 * @value Literal value of Expr (Expr RHS). Type can only be literaL TYPEOF String.
	 **/
	public static QueryFilter newLiteralValFilter(String field, String operator, String value) {
		return new QueryFilter(field, operator, value, true);
	}

	/**
	 * Create Instance of simple expression. LHS of expr is a field and RHS is a list of primitive types.
	 * @field sobject field name
	 * @Operator comparison operator for the expr (only valid operators are 'in, not in')
	 * @value List of  primitive values (Expr RHS). Type can only be list of String or ID.
	 **/
	/*public static QueryFilter newListValFilter(String field, String operator, list<Object> values) {
		return new QueryFilter(field, operator, values);
	}*/

	/**
	 * Create Instance of simple expression. LHS of expr is a field and RHS is a instance of NTV_QueryBuilder.
	 * @field sobject field name
	 * @Operator comparison operator for the expr (only valid operators are 'in, not in')
	 * @value value is instnace NTV_QueryBuilder which holds subquery for the main query.
	 **/
	/*public static QueryFilter newSubQueryFilter(String field, String operator, QueryBuilder subQuery) {
		return new QueryFilter(field, operator, 'subQuery.subQueryString', true);
	}*/

	/**
	 * Private constructor
	 **/
	public QueryFilter(String field, String operator, Object value, Boolean isLiteralVal) {
		this.field = field;
		this.operator = operator;
		this.value = value;
		this.isLiteralVal = isLiteralVal;
	}

	/**
	 * Private overloaded constructor for list of LVals
	 **/
	/*private QueryFilter(String field, String operator, list<Object> values) {
		this(field, operator, null, false);
		this.values = values;
	}*/

	/**
	 * @Expr property returns formated string representation of expression.
	 **/
	public override String toString() {
		String Expr = '';
		if (this.values != null)
			Expr = (field + WHITE_SPACE + operator + WHITE_SPACE + format(values));
		else
			Expr = (field + WHITE_SPACE + operator + WHITE_SPACE + format(value));
		return Expr;
	}

	/**
	 * format list of primitive type into string
	 * @vals list of primitive types
	 **/
	private String format(list<Object> vals) {
		String strVal = OPEN_PARANTHESIS;
		String valSeprator = WHITE_SPACE;

		for (Object val : vals) {
			strVal += valSeprator + format(val);
			valSeprator = COMMA_SEPRATOR;
		}
		strVal += CLOSE_PARANTHESIS;
		return strVal;
	}

	/**
	 * format primitive type into string
	 * @val primtive type
	 **/
		private String format(Object val) {
		String strVal;
		if (val != null) {
			if (val instanceof Boolean) {
				Boolean bval = (Boolean) val;
				strVal = bval ? TRUE_LITERAL : FALSE_LITERAL;
			} else if (val instanceof Date) {
				DateTime dtVal = DateTime.newInstance(Date.valueOf(val), Time.newInstance(0, 0, 0, 0));
				strVal = dtVal.format('yyyy-MM-dd');
			} else if (val instanceof DateTime) {
				DateTime dtVal = DateTime.valueOf(val);
				strVal = dtVal.format('yyyy-MM-dd HH:mm:ss').replace(WHITE_SPACE, 'T') + 'z';
            } 
            else if (((val instanceof String) || (val instanceof ID)) && !isLiteralVal) {
				strVal = String.valueOf(val);
				strVal = QUOTE_SEPRATOR + strVal + QUOTE_SEPRATOR;
			}else {
				strVal = String.valueOf(val);
			}
		} else {
			strVal = NULL_LITERAL;
            system.debug('Null Literal :' + strVal);
           
		}
            system.debug('Value from Format :' + strVal);
        return strVal;
	} 
}