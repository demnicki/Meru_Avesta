DECLARE
    v_n            NUMBER;
    v_key          ma_t_users.key%TYPE;
    v_pin          ma_t_users.pin%TYPE;
    v_key_file     BLOB; 
    v_token        CLOB;
    v_dest_offset  INTEGER := 1;
    v_src_offset   INTEGER := 1;
    v_lang_context INTEGER := dbms_lob.default_lang_ctx;
    v_warning      INTEGER;
    v_nr_attempts  INTEGER := 3;
BEGIN
    SELECT blob_content
    INTO v_key_file
    FROM apex_application_temp_files
    WHERE name = :P9999_KEY;

    DELETE FROM apex_application_temp_files 
    WHERE name = :P9999_KEY;

    dbms_lob.createtemporary(v_token, true, dbms_lob.call);

    dbms_lob.converttoclob(
        dest_lob     => v_token,
        src_blob     => v_key_file,
        amount       => 90,
        dest_offset  => v_dest_offset,
        src_offset   => v_src_offset,
        blob_csid    => nls_charset_id('AL32UTF8'),
        lang_context => v_lang_context,
        warning      => v_warning
    );
    v_key := substr(v_token, 1, 10);

    SELECT count(key) INTO v_n FROM ma_t_users WHERE key = v_key;

    IF v_n = 1 THEN
        SELECT user_id, pin, it_is_paid, name_user INTO :ID_USER, v_pin, :P9999_PAY, :NICK_USER FROM ma_t_users WHERE key = v_key;

        SELECT (v_nr_attempts - count(*)) INTO v_nr_attempts FROM ma_t_user_logs
        WHERE session_id = :APP_SESSION
        AND user_id = :ID_USER
        AND login_type = 'n';

        IF v_pin = :P9999_PIN AND v_nr_attempts > 0 THEN
            INSERT INTO ma_t_user_logs (session_id, user_id, login_type) VALUES (:APP_SESSION, :ID_USER, 'y');

        ELSE
            INSERT INTO ma_t_user_logs (session_id, user_id, login_type) 
            VALUES (:APP_SESSION, :ID_USER, 'n');
                
            COMMIT;
            :ID_USER := 0;

            apex_error.add_error (
            p_message          => 'Podano zły PIN. Masz jeszcze ' ||v_nr_attempts|| ' próby.',
            p_display_location => apex_error.c_inline_in_notification);
        END IF;

    ELSE
        apex_error.add_error (
            p_message          => 'Plik z tokenem jest nieprawidłowy.',
            p_display_location => apex_error.c_inline_in_notification);
    END IF;

END;