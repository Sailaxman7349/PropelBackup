import { LightningElement, track } from 'lwc';
import getMaterialStock from '@salesforce/apex/AM_GetStockDetails.getMaterialStock';

export default class GetSAPMaterialStockDetails extends LightningElement {
    @track showData = false;
    @track newMaterialCode = '';
    @track materialCodesList = [];
    @track selectedPlants = [];
    @track selectedStorageLocations = [];
    @track data;
    @track errorMessage = '';
    @track columns = [
        { label: 'Material Code', fieldName: 'MATNR',initialWidth: 150 },
        { label: 'Plant', fieldName: 'WERKS',initialWidth: 100 },
        { label: 'Storage Location', fieldName: 'SLOC',initialWidth: 150 },
        { label: 'Batch', fieldName: 'BATCH',initialWidth: 100 },
        { label: 'UNRESSTK', fieldName: 'UNRESSTK',initialWidth: 150 },
        { label: 'QLTSTK', fieldName: 'QLTSTK',initialWidth: 100 },
        { label: 'TRASTK', fieldName: 'TRASTK',initialWidth: 100 },
        { label: 'BLKSTK', fieldName: 'BLKSTK',initialWidth: 100 },
        { label: 'BLKSTKRET', fieldName: 'BLKSTKRET',initialWidth: 150 }
    ];

    plantOptions = [
        { label: '1000', value: '1000' }
    ];

    storageLocationOptions = [
        { label: '1404', value: '1404' },
        { label: '1700', value: '1700' },
        { label: '2100', value: '2100' }
    ];

    handleMaterialCodeChange(event) {
        this.newMaterialCode = event.target.value;
    }

    addMaterialCode() {
        if (this.newMaterialCode && !this.materialCodesList.includes(this.newMaterialCode.trim())) {
            this.materialCodesList = [...this.materialCodesList, this.newMaterialCode.trim()];
            this.newMaterialCode = '';
        }
    }

    removeMaterialCode(event) {
        const codeToRemove = event.target.dataset.id;
        this.materialCodesList = this.materialCodesList.filter(code => code !== codeToRemove);
    }

    handlePlantsChange(event) {
        this.selectedPlants = event.detail.value;
        console.log('this.selectedPlants'+this.selectedPlants);
    }

    handleStorageLocationsChange(event) {
        this.selectedStorageLocations = event.detail.value;
        console.log('this.selectedStorageLocations'+this.selectedStorageLocations);
    }

    clearAll() {
        this.newMaterialCode = '';
        this.materialCodesList = [];
        this.selectedStorageLocations = [];
        this.selectedPlants = [];
        this.data = [];
        this.errorMessage = '';
        this.showData = false;
    }

    fetchDetails() {
        getMaterialStock({
            matnrList: this.materialCodesList,
            plant: this.selectedPlants[0],
            slocList: this.selectedStorageLocations
        })
        .then(result => {
            if (result && result.result && result.result.length > 0) {
                this.data = result.result;
                this.showData = true;
                this.errorMessage = '';
                console.log('this.data :'+ JSON.stringify(this.data));
                console.log('(result && result.result && result.result.length > 0) :', (result && result.result && result.result.length > 0));
            } else {
                this.showData = false;
                this.errorMessage = 'No Details Found';
                console.log('this.showData :'+ this.showData);
                console.log('this.errorMessage :'+ this.errorMessage);
            }
        })
        .catch(error => {
            console.error('Error fetching details:'+ error);
            this.errorMessage = 'Error retrieving data';
        });
    }
}