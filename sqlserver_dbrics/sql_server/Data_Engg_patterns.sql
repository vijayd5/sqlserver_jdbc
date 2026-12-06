 /*Scenario 6.2 (OPENJSON API payload ingestion) and the Capstone Challenge, 
 just drop a message here.
 */

 use car_insurance

 /* check constraint viewing*/
 SELECT *
FROM sys.check_constraints 
WHERE name = 'CK__orders__customer__6B24EA82';