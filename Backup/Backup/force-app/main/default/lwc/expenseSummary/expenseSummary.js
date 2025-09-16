// import { LightningElement, api, track } from 'lwc';

// export default class ExpenseSummary extends LightningElement {
//     @track totalList = [];

//     labelMap = {
//         travellingBusTrain: 'Travelling (Bus/Train)',
//         privateBus: 'Private Bus',
//         hotel: 'Hotel',
//         gst: 'GST',
//         food: 'Food',
//         fuelFare: 'Fuel Fare',
//         taxiHireTollFee: 'Taxi Hire/Toll Fee',
//         auto: 'Auto',
//         hardshipAllowance: 'Hardship Allowance',
//         courier: 'Courier',
//         scanXerox: 'Scan/Xerox',
//         returnCostforFOCRDC: 'Return Cost for FOC RDC',
//         Others: 'Others',
//         sitePurchase: 'Site Purchase',
//         conveyance: 'Conveyance',
//         total: 'Total',
//         approvedAmount: 'Approved Amount'
//     };

//     columnsToDisplay = Object.keys(this.labelMap);

//     _records;
//     @api
//     set records(value) {
//         this._records = value;
//         if (value) {
//             this.calculateTotals();
//         }
//     }
//     get records() {
//         return this._records;
//     }

//     calculateTotals() {
//         const totals = {};
//         this.columnsToDisplay.forEach(col => totals[col] = 0);

//         this.records?.forEach(row => {
//             if (row.isTotalRow) return;
//             this.columnsToDisplay.forEach(col => {
//                 const val = parseFloat(row[col]);
//                 totals[col] += isNaN(val) ? 0 : val;
//             });
//         });

//         this.totalList = Object.keys(totals).map(key => ({
//             key,
//             label: this.labelMap[key],
//             value: totals[key].toFixed(2)
//         }));
//     }
// }



import { LightningElement, api, track } from 'lwc';

export default class ExpenseSummary extends LightningElement {
    @track highlightList = [];
    @track topList = [];
    @track startDate;
    @track endDate;
    _records;

    labelMap = {
        travellingBusTrain: 'Travelling (Bus/Train)',
        privateBus: 'Private Bus',
        hotel: 'Hotel',
        gst: 'GST',
        food: 'Food',
        fuelFare: 'Fuel Fare',
        taxiHireTollFee: 'Taxi Hire/Toll Fee',
        auto: 'Auto',
        hardshipAllowance: 'Hardship Allowance',
        courier: 'Courier',
        scanXerox: 'Scan/Xerox',
        returnCostforFOCRDC: 'Return Cost for FOC RDC',
        Others: 'Others',
        sitePurchase: 'Site Purchase',
        conveyance: 'Conveyance',
        total: 'Total',
        approvedAmount: 'Approved Amount'
    };

    columnsToDisplay = Object.keys(this.labelMap);

    @api
    set records(value) {
        this._records = value;
        if (value && value.length > 0) {
            this.calculateTotals();
            this.setDateRange();
        }
    }

    get records() {
        return this._records;
    }

    calculateTotals() {
        const totals = {};
        this.columnsToDisplay.forEach(col => totals[col] = 0);

        this.records?.forEach(row => {
            if (row.isTotalRow) return;
            this.columnsToDisplay.forEach(col => {
                const val = parseFloat(row[col]);
                totals[col] += isNaN(val) ? 0 : val;
            });
        });

        const totalList = this.columnsToDisplay.map(key => ({
            key,
            label: this.labelMap[key],
            value: totals[key].toFixed(2)
        }));

        // Top summary = Total + Approved Amount
        this.topList = totalList.filter(
            item => item.key === 'total' || item.key === 'approvedAmount'
        );

        // Other summaries
        this.highlightList = totalList.filter(
            item => item.key !== 'total' && item.key !== 'approvedAmount'
        );
    }

    setDateRange() {
        const parseDDMMYYYY = (str) => {
            if (!str || typeof str !== 'string') return null;
            const parts = str.split('/');
            if (parts.length !== 3) return null;
            const [day, month, year] = parts.map(p => parseInt(p, 10));
            if (isNaN(day) || isNaN(month) || isNaN(year)) return null;
            return new Date(year, month - 1, day);
        };

        const validDates = this._records
            .filter(row => row.expensedate && !row.isTotalRow)
            .map(row => parseDDMMYYYY(row.expensedate))
            .filter(date => date instanceof Date && !isNaN(date));

        if (validDates.length > 0) {
            validDates.sort((a, b) => a - b);
            const format = (date) => {
                const day = String(date.getDate()).padStart(2, '0');
                const month = String(date.getMonth() + 1).padStart(2, '0');
                const year = date.getFullYear();
                return `${day}/${month}/${year}`;
            };
            this.startDate = format(validDates[0]);
            this.endDate = format(validDates[validDates.length - 1]);
        } else {
            this.startDate = null;
            this.endDate = null;
        }
    }
}