DECLARE
    l_nick       VARCHAR2(100)  := TRIM(apex_application.g_x01);
    l_pin1       VARCHAR2(10)   := apex_application.g_x02;
    l_pin2       VARCHAR2(10)   := apex_application.g_x03;
    l_region     NUMBER         := TO_NUMBER(apex_application.g_x04 DEFAULT NULL ON CONVERSION ERROR);
    l_unit       NUMBER         := TO_NUMBER(apex_application.g_x05 DEFAULT NULL ON CONVERSION ERROR);
    l_date_from  DATE           := TO_DATE(apex_application.g_x06 DEFAULT NULL ON CONVERSION ERROR, 'YYYY-MM-DD');
    l_date_to    DATE           := TO_DATE(apex_application.g_x07 DEFAULT NULL ON CONVERSION ERROR, 'YYYY-MM-DD');
    l_check      VARCHAR2(1)    := NVL(SUBSTR(apex_application.g_x08, 1, 1), 'N');
    l_desc       VARCHAR2(4000) := apex_application.g_x09;

    l_user_id    NUMBER;
    l_pin_hash   RAW(32);
    e_val_error  EXCEPTION;
    l_err_msg    VARCHAR2(4000);
BEGIN
 
 /*
    INSERT INTO uzytkownicy (
        nick,
        pin_hash,
        wojewodztwo_id,
        jednostka_id,
        data_od,
        data_do,
        brak_osadzenia,
        opis
    ) VALUES (
        l_nick,
        l_pin_hash,
        l_region,
        l_unit,
        l_date_from,
        l_date_to,
        l_check,
        l_desc
    )
    RETURNING id INTO l_user_id; */

    -- 4. Zwrócenie odpowiedzi JSON (sukces)
    apex_json.open_object;
    apex_json.write('status', 'OK');
    apex_json.write('message', 'Konto zostało poprawnie utworzone.');
    apex_json.write('userId', l_user_id);
    apex_json.close_object;

EXCEPTION
    WHEN e_val_error THEN
        apex_json.open_object;
        apex_json.write('status', 'ERROR');
        apex_json.write('message', l_err_msg);
        apex_json.close_object;

    WHEN DUP_VAL_ON_INDEX THEN
        apex_json.open_object;
        apex_json.write('status', 'ERROR');
        apex_json.write('message', 'Podany pseudonim jest już zajęty. Wybierz inny.');
        apex_json.close_object;

    WHEN OTHERS THEN
        -- Zapis błędu technicznego w logach APEX bez ujawniania szczegółów bazy użytkownikowi
        apex_debug.error('Błąd procesu ZAPISZ_REJESTRACJE_MLE: %s', SQLERRM);
        
        apex_json.open_object;
        apex_json.write('status', 'ERROR');
        apex_json.write('message', 'Wystąpił nieoczekiwany błąd podczas zapisu danych.');
        apex_json.close_object;
END;
