/**
 * QueryBuilder is used to dynamically build and generate Salesforce Object Query Language (SOQL) statements. 
**/
public with sharing class QueryBuilder {
	private static final String ORDERBY_LITERAL = 'ORDER BY';
	private static final String WHERE_LITERAL = 'WHERE';
	private static final String LIMIT_LITERAL = 'LIMIT';
	private static final String SOQL_STATMENT_WITH_WHERE = 'SELECT {0} FROM {1} {2} {3} {4}';

	// class member variables
	private String objectName;
	private String expression;
	private String childRelationShipName;
	private String orderBy;
	private String queryLimit;
	private String whereFilter;
	private list<QueryFilter> exprVariables;
	private list<QueryBuilder> subQueries;
	private set<String> fields;
	
	/**
	 * Create Instance of QueryBuilder .
	 * @objectName sobject name
	 **/
	public static QueryBuilder newQueryBuilder(String objectName) {
		return new QueryBuilder(objectName);
	}

	/**
	 * Create Instance of QueryBuilder for subquery (related child object) on main query.
	 * @objectName sobject name
	 * @childRelationShipName child Relation ship name on main object.
	 *                        e.g. "Contacts" on Account for the query "SELECT ID, (SELECT ID FROM Contacts) FROM Account"
	 **/
	public static QueryBuilder newSubQueryBuilder(String objectName, String childRelationShipName) {
		return new QueryBuilder(objectName, childRelationShipName);
	}

	/**
	 * Private constructor
	 **/
	public QueryBuilder(String objectName) {
		this.objectName = objectName;
		this.subQueries = new List<QueryBuilder>();
		this.orderBy = GlobalConstants.WHITE_SPACE;
		this.queryLimit = GlobalConstants.WHITE_SPACE;
	}

	/**
	 * Private overloaded constructor for sub query
	 **/
	private QueryBuilder(String objectName, String childRelationShipName) {
        this(objectName);
        this.childRelationShipName = childRelationShipName;
	}

	/**
	 * set the child relationship subquery on main query.
	 * @subquery instance QueryBuilder
	 **/
	public QueryBuilder setSubQuery(QueryBuilder subquery) {
		subQueries.add(subquery);
		return this;
	}

	/**
	 * set the child relationship subqueries on main query.
	 * @subquery list of QueryBuilder instances
	 **/
	/*public QueryBuilder setSubQuery(list<QueryBuilder> subquery) {
		subQueries = subquery;
		return this;
	}*/

	/**
	 * set where condition on main query or sub query.
	 * @exprVariables  list of expression components
	 * @expression string representation of index based expression. note that index begins from 1 onwards.
	 *             e.g. (Name = 'Test' AND isActive = True OR (Name = 'Test' AND Status = 'Active'))
	 *                   above filter condition can be represented as "(1 AND 2 OR ( 1 AND 3))"
	 *                   where 1 is filter "Name = 'Test'" and so on.
	 **/
	public QueryBuilder setWhereCondition(list<QueryFilter> exprVariables, String expression) {       
        this.exprVariables= exprVariables;
		this.expression = expression;
        return this;
	}

	/**
	 * set the where condition as string.
	 **/
	public QueryBuilder setWhereCondition(String whereFilter) {
		this.whereFilter = whereFilter;
		return this;
	}

	/**
	 * set simple where condition with only one filter condition on main query.
	 * @exprVariable  simple filter
	 **/
	public QueryBuilder setWhereCondition(QueryFilter exprVariable) {
		this.exprVariables = new List<QueryFilter>{ exprVariable };
		this.expression = '1';
		return this;
	}

	/**
	 * set fields to be quried. this can be set of field in string representation
	 * @fieldset  set of field api names
	 **/
	public QueryBuilder setFields(set<String> fieldset) {
		this.fields = fieldset;
		return this;
	}

	/**
	 * list fields to be quried. Fields are saved under the fieldset
	 * @fieldset  list of field set members
	 **/
	public QueryBuilder setFields(list<Schema.FieldSetMember> fieldsetMembers) {
		this.fields = new Set<String>();
		for (Schema.FieldSetMember fld : fieldsetMembers) {
			this.fields.add(fld.getFieldPath());
		}
		return this;
	}

	/**
	 * list fields to be quried. Fields that seprated by commas that should be queried back in result
	 * @sfields  String of fields that are seprated by commas
	 **/
	public QueryBuilder setFields(String sfields) {
		this.fields = new Set<String>(sfields.split(','));
		return this;
	}

	/**
	 * Sorting order for main query.
	 * @orderBy  sorting order for query in string representation. e.g. "CreatedDate DESC, Name ASC"
	 **/
	public QueryBuilder setOrderBy(String orderBy) {
		this.orderBy = ORDERBY_LITERAL + GlobalConstants.WHITE_SPACE + orderBy;
		return this;
	}

	/**
	 * Limit on Query result
	 * @queryLimit  Query result limit e.g. 1000
	 **/
	public QueryBuilder setQueryLimit(Integer queryLimit) {
		this.queryLimit = LIMIT_LITERAL + GlobalConstants.WHITE_SPACE + queryLimit;
		return this;
	}

	/**
	 * Proper should only be used with subqueries.
	 **/
	public String subQueryString {
		get {
			return GlobalConstants.OPEN_PARANTHESIS + this.QueryString + GlobalConstants.CLOSE_PARANTHESIS;
		}
	}

	/**
	 * Proper returs string representation of your dynamic query.
	 **/
	public String QueryString {
		get {
			String objAPIName = (String.isEmpty(childRelationShipName)) ? objectName : childRelationShipName;
			String soqlStatment = SOQL_STATMENT_WITH_WHERE;
			// set the value in query
			QueryString = String.format(
				soqlStatment,
				new List<String>{ getSelectFields(), objAPIName, getWhereCondition(), this.orderBy, this.queryLimit }
            );
			return QueryString;
		}
		set;
	}

	/**
	 * Query datebase using dynamic build string and return sobject.
	 **/
	/*public list<SObject> query() {
        system.debug('QueryString:'+ this.QueryString);
		return Database.query(this.QueryString);
	}*/

	/**
	 *   Returns string representation of all fields to query and also added with all child relation subqueries.
	 **/
	private String getSelectFields() {
		String sfields;

		if ((this.fields != null) && !this.fields.isEmpty()) {
			sfields = String.join((new List<String>(this.fields)), GlobalConstants.COMMA_SEPRATOR);
		} else {
			sfields = String.join(SObjectUtil.getAllFieldNames(objectName, null), GlobalConstants.COMMA_SEPRATOR);
		}

		// add subquery to select statments
		if (this.subQueries != null) {
			for (QueryBuilder subQuery : this.subQueries) {
				sfields += GlobalConstants.COMMA_SEPRATOR + subQuery.subQueryString;
			}
		}
		return sfields;
	}

	/**
	 * Returns string representation of filter condition
	 **/
	private String getWhereCondition() {
		String whereClause = GlobalConstants.WHITE_SPACE;

		if (String.isNotEmpty(expression) && exprVariables != null && !exprVariables.isEmpty()) {
			list<String> queryVariables = new List<String>{ GlobalConstants.WHITE_SPACE };
                // extract string format of expression compt from expr variables
			for (QueryFilter filter : exprVariables) {
				queryVariables.add(filter.toString());
			}
			whereClause =
				WHERE_LITERAL +
				GlobalConstants.WHITE_SPACE +
				String.format(wrapIndexInCurelyBraces(expression), queryVariables);
		} else if (String.isNotEmpty(whereFilter)) {
			whereClause = WHERE_LITERAL + GlobalConstants.WHITE_SPACE + this.whereFilter;
		}
		return whereClause;
	}

	/**
	 * function will add barces to string expression. e.g. expression  '1 AND 2 AND 3 OR (4 AND 1)'
	 * will be converted to '{1} AND {2} AND {3} OR ( {4} AND {1} )'
	 */
    	public String wrapIndexInCurelyBraces(String expression) {
		// parse the expression and wrapp the index with delimiters
		String parsedExpr = expression;
		Pattern pat = Pattern.compile('\\d+');
		Matcher mat = pat.matcher(expression);
		set<Integer> indexset = new Set<Integer>();
		// collect all integer index in expression and remove duplicates using
		// set
		while (mat.find()) {
			Integer matchedVal = Integer.valueOf(mat.group());
			if (!indexset.contains(matchedVal)) {
				indexset.add(matchedVal);
			}
		}

		list<Integer> indexList = new List<Integer>(indexset);
        // sort the integers
		indexList.sort();
		// from reverse start replacing all integers
		for (Integer i = indexList.size() - 1; i >= 0; --i) {
			String target = String.valueOf(indexList[i]);
			String replacement = String.valueOf(indexList[i]);
			parsedExpr = parsedExpr.replace(
				target,
				GlobalConstants.OPEN_BRACE +
				replacement +
				GlobalConstants.CLOSE_BRACE
			);
			//For 2 digit number replace  {{1} with {1
			parsedExpr = parsedExpr.replace(
				GlobalConstants.OPEN_BRACE +
				GlobalConstants.OPEN_BRACE +
				target +
				GlobalConstants.CLOSE_BRACE,
				GlobalConstants.OPEN_BRACE + target
			);
			//For 2 digit number replace  {1}} with 1}
			parsedExpr = parsedExpr.replace(
				GlobalConstants.OPEN_BRACE +
				target +
				GlobalConstants.CLOSE_BRACE +
				GlobalConstants.CLOSE_BRACE,
				replacement + GlobalConstants.CLOSE_BRACE
			);
		}
		return parsedExpr;
	}
}