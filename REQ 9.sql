DROP PROCEDURE IF EXISTS run_automated_tests;

DELIMITER $$

CREATE PROCEDURE run_automated_tests()
BEGIN
    DECLARE test_result VARCHAR(255);
    DECLARE row_count INT;

    CALL generate_feed('Feed1', 10, 10);
    SELECT COUNT(*) INTO row_count FROM Feed1;
    IF row_count = 11 THEN
        SELECT 'TC-01: Generate Feed-1 - PASSED' AS Test_Result;
    ELSE
        SELECT 'TC-01: Generate Feed-1 - FAILED' AS Test_Result;
    END IF;

    TRUNCATE TABLE duplicates;
    CALL find_and_store_duplicates('Feed1');
    SELECT COUNT(*) INTO row_count FROM duplicates WHERE table_name_source = 'Feed1';
    IF row_count = 1 THEN
        SELECT 'TC-04: Identify Duplicates in Feed-1 - PASSED' AS Test_Result;
    ELSE
        SELECT 'TC-04: Identify Duplicates in Feed-1 - FAILED' AS Test_Result;
    END IF;

    CALL replace_duplicates_with_unique('Feed1');
    SELECT COUNT(*) INTO row_count FROM Feed1;
    IF row_count = 10 THEN
        SELECT 'TC-05: Replace Duplicates in Feed-1 - PASSED' AS Test_Result;
    ELSE
        SELECT 'TC-05: Replace Duplicates in Feed-1 - FAILED' AS Test_Result;
    END IF;

    CALL verify_no_duplicates('Feed1');
    SELECT 'TC-06: Verify No Duplicates in Feed-1 - Check output manually' AS Test_Result;

    CALL generate_feed('Feed2', 15, 15);
    TRUNCATE TABLE comparison_results;
    CALL compare_feeds('Feed2', 'Feed1');
    SELECT COUNT(*) INTO row_count FROM comparison_results;
    IF row_count > 0 THEN
         SELECT 'TC-07: Compare Feed-2 to Feed-1 - PASSED (Results generated)' AS Test_Result;
    ELSE
         SELECT 'TC-07: Compare Feed-2 to Feed-1 - FAILED (No results)' AS Test_Result;
    END IF;

END$$

DELIMITER ;

CALL run_automated_tests();

