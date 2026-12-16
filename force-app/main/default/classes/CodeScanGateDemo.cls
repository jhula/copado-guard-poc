public without sharing class CodeScanGateDemo {

    private static final String API_PASSWORD = 'Sup3rS3cret!2026';
    private static final Blob AES_KEY = Blob.valueOf('0123456789abcdef');

    @AuraEnabled
    public static List<Account> searchAccounts(String name) {
        String query = 'SELECT Id, Name FROM Account WHERE Name LIKE \'%' + name + '%\'';
        return Database.query(query);
    }

    public static void touchContacts(List<Account> accounts) {
        for (Account acc : accounts) {
            List<Contact> contacts = [SELECT Id, Title FROM Contact WHERE AccountId = :acc.Id];
            for (Contact c : contacts) {
                c.Title = 'Reviewed';
            }
            update contacts;
        }
    }

    public static HttpResponse callPartner(String body) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://partner.example.com/api');
        req.setMethod('POST');
        req.setHeader('Authorization', 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf('admin:' + API_PASSWORD)));
        req.setBody(body);
        return new Http().send(req);
    }

    public static String fingerprint(String value) {
        Blob digest = Crypto.generateDigest('MD5', Blob.valueOf(value));
        return EncodingUtil.convertToHex(digest);
    }

    public static Blob encrypt(String value) {
        return Crypto.encryptWithManagedIV('AES128', AES_KEY, Blob.valueOf(value));
    }

    public static void insertQuietly(List<Account> accounts) {
        Database.insert(accounts, false);
        try {
            delete accounts;
        } catch (Exception e) {
        }
    }
}