CREATE TABLE counttotalworkinhours (
    START_DATE DATETIME,
    END_DATE DATETIME,
    NO_OF_HOURS INT
);

CREATE PROCEDURE GetTotalWorkingHours
    @StartDate DATETIME,
    @EndDate DATETIME
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CurrentDate DATE = CAST(@StartDate AS DATE);
    DECLARE @EndDateOnly DATE = CAST(@EndDate AS DATE);
    DECLARE @TotalHours INT = 0;

    WHILE @CurrentDate <= @EndDateOnly
    BEGIN
        DECLARE @IsSunday BIT = CASE WHEN DATENAME(WEEKDAY, @CurrentDate) = 'Sunday' THEN 1 ELSE 0 END;
        DECLARE @IsSaturday BIT = CASE WHEN DATENAME(WEEKDAY, @CurrentDate) = 'Saturday' THEN 1 ELSE 0 END;
        DECLARE @Is1stOr2ndSaturday BIT = 0;

        IF @IsSaturday = 1
        BEGIN
            DECLARE @FirstOfMonth DATE = DATEFROMPARTS(YEAR(@CurrentDate), MONTH(@CurrentDate), 1);
            DECLARE @SaturdayCount INT = 0;
            DECLARE @TempDate DATE = @FirstOfMonth;

            WHILE @TempDate <= @CurrentDate
            BEGIN
                IF DATENAME(WEEKDAY, @TempDate) = 'Saturday'
                    SET @SaturdayCount += 1;

                SET @TempDate = DATEADD(DAY, 1, @TempDate);
            END

            IF @SaturdayCount IN (1, 2)
                SET @Is1stOr2ndSaturday = 1;
        END

        DECLARE @ExcludeDay BIT = 0;

        IF @IsSunday = 1 OR (@IsSaturday = 1 AND @Is1stOr2ndSaturday = 1)
        BEGIN
            IF @CurrentDate NOT IN (CAST(@StartDate AS DATE), CAST(@EndDate AS DATE))
                SET @ExcludeDay = 1;
        END

        IF @ExcludeDay = 0
        BEGIN
           
            IF @CurrentDate = CAST(@StartDate AS DATE) AND @CurrentDate = CAST(@EndDate AS DATE)
                SET @TotalHours += DATEDIFF(HOUR, @StartDate, @EndDate);
            ELSE IF @CurrentDate = CAST(@StartDate AS DATE)
                SET @TotalHours += DATEDIFF(HOUR, @StartDate, DATEADD(DAY, 1, @CurrentDate));
            ELSE IF @CurrentDate = CAST(@EndDate AS DATE)
                SET @TotalHours += DATEDIFF(HOUR, @CurrentDate, @EndDate);
            ELSE
                SET @TotalHours += 24;
        END

        SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
    END

   
    INSERT INTO counttotalworkinhours (START_DATE, END_DATE, NO_OF_HOURS)
    VALUES (@StartDate, @EndDate, @TotalHours);
END

EXEC GetTotalWorkingHours '2023-07-01 00:00:00', '2023-07-17 00:00:00';
EXEC GetTotalWorkingHours '2023-07-12 00:00:00', '2023-07-13 00:00:00';
EXEC GetTotalWorkingHours '2025-06-14 00:00:00', '2025-06-18 00:00:00'; 

SELECT * FROM counttotalworkinhours;
