    DBMS_LOB.CREATETEMPORARY(v_clob, TRUE);
    
    DBMS_LOB.CONVERTTOCLOB(
        dest_lob     => v_clob,
        src_blob     => v_blob,
        amount       => DBMS_LOB.LOBMAXSIZE,
        dest_offset  => v_dest_offset,
        src_offset   => v_src_offset,
        blob_csid    => NLS_CHARSET_ID('AL32UTF8'),
        lang_context => v_lang_context,
        warning      => v_warning
    );

    -- 3. Przepisanie do VARCHAR2 i usunięcie ewentualnych białych znaków (np. Entera na końcu pliku)
    v_key_text := TRIM(BOTH CHR(10) FROM TRIM(BOTH CHR(13) FROM TRIM(DBMS_LOB.SUBSTR(v_clob, 32767, 1))));
    DBMS_LOB.FREETEMPORARY(v_clob);