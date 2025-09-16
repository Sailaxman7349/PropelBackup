import LightningDatatable from "lightning/datatable";
import customPicklist from './customPicklist.html'
import customPicklistEdit from './customPicklistEdit.html'
import attachments from './fileUpload.html'
import richText from './richText.html'
import richTextEdit from './richTextEdit.html'
import checkBox from './checkBox.html'
import dateWithTotal from './dateWithTotal.html';
export default class CustomTypesGlobal extends LightningDatatable {
    static customTypes = {
        PICKLIST: {
          template: customPicklist,
          editTemplate: customPicklistEdit,
          standardCellLayout: true,
          typeAttributes: ['label','value','options','placeholder','context', 'isTotalRow'],
        },
        ATTACHMENTS: {
          template: attachments,
          standardCellLayout: true,
          typeAttributes: ['recordId','expenseDate','uploadAccess', 'isTotalRow'],
        },
        RICHTEXT: {
          template: richText,
          // editTemplate: richTextEdit,
          standardCellLayout: true,
          typeAttributes: ['context','value'],
        },
        CHECKBOX: {
          template: checkBox,
          standardCellLayout: true,
          typeAttributes: ['value','recordId','column','isDisabled', 'isTotalRow'],
        },
        DATE_WITH_TOTAL: {
            template: dateWithTotal,
            standardCellLayout: true,
            typeAttributes: ['url', 'label', 'isTotalRow']
        }
    }
}