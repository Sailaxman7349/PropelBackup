@isTest
private class NumberToWordConvertionTest {

    @isTest
    static void testGetNumberTOWordConvertion() {
        NumberToWordConvertion converter = new NumberToWordConvertion();

        String positiveNumber = NumberToWordConvertion.getValuesInWords(123456789);
        Assert.AreEqual('Twelve Crore Thirty Four Lakh Fifty Six Thousand Seven Hundred and Eighty Nine Rupees Only', positiveNumber.trim());

        String decimalNumber = converter.getNumberTOWordConvertion(1234.56);
        Assert.AreEqual('One Thousand Two Hundred and Thirty Four Rupees And  Fifty Six Paisa Only', decimalNumber.trim());
        
        
        
        String croreAmount = converter.getNumberTOWordConvertion(10000000);
        Assert.AreEqual('One Crore Rupees Only', croreAmount.trim());
        
        String multiDecimalValue = converter.getNumberTOWordConvertion(10.009);
        Assert.AreEqual('Ten Rupees And  One Paisa Only',multiDecimalValue.trim());
        
        String multiCurrenyValue = NumberToWordConvertion.getValuesInWordsForMultipleCurrencies(860,'USD');
        Assert.AreEqual('eight hundred sixty dollars only',multiCurrenyValue.trim());
        
        String multiCurrenyValueForEuro = NumberToWordConvertion.getValuesInWordsForMultipleCurrencies(860,'EUR');
        Assert.AreEqual('eight hundred sixty euros only',multiCurrenyValueForEuro.trim());
        
        String passOneDollar = NumberToWordConvertion.getValuesInWordsForMultipleCurrencies(1,'USD');
        Assert.AreEqual('one dollar only',passOneDollar.trim());
        
        String passOneEURO = NumberToWordConvertion.getValuesInWordsForMultipleCurrencies(1,'EUR');
        Assert.AreEqual('one euro only',passOneEURO.trim());
        

    }

}