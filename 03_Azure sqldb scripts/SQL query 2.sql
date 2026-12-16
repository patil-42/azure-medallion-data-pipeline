CREATE TABLE water_table
(
last_load VARCHAR(200)
)

INSERT INTO water_table VALUES('DT00000');

DROP PROCEDURE updatewatermarlTable
CREATE PROCEDURE updatewatermarlTable
   @lastload VARCHAR(200)
AS
   BEGIN
        BEGIN TRANSACTION;

        UPDATE water_table
          SET last_load=@lastload
        COMMIT TRANSACTION;
    END;