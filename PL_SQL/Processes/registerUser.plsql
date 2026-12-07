DECLARE
  v_n          NUMBER;
  v_user_id    ma_t_users.user_id%TYPE;
  v_nick_promo ma_t_users.name_user%TYPE;
  v_key        ma_t_users.key%TYPE;
  v_date_from  DATE;
  v_date_to    DATE;
  v_blob       BLOB;
BEGIN
  v_date_from := to_date(trim(:P21_DATE_FROM), :APP_NLS_DATE_FORMAT);
  v_date_to   := to_date(trim(:P21_DATE_TO), :APP_NLS_DATE_FORMAT);

  IF :P21_ID_DEF_AVATAR IS NOT NULL THEN
    SELECT avatar
      INTO v_blob
      FROM ma_t_sys_def_avatars
     WHERE avatar_id = :P21_ID_DEF_AVATAR;
  ELSIF :P21_AVATAR IS NOT NULL THEN
    SELECT blob_content
      INTO v_blob
      FROM apex_application_temp_files
     WHERE name = :P21_AVATAR;

     DELETE FROM apex_application_temp_files 
     WHERE name = :P21_AVATAR;
  END IF;

  INSERT INTO ma_t_users (
    key,
    lang_code,
    pin,
    name_user,
    desc_user,
    avatar
  ) VALUES (
    dbms_random.string('X', 10),
    nvl(upper(substr(:APP_LANG, 1, 2)), 'PL'),
    :P21_PIN,
    :P21_NICK,
    :P21_DESC,
    v_blob
  ) RETURNING user_id, key INTO v_user_id, v_key;

  IF :P21_REGION IS NOT NULL THEN
    INSERT INTO ma_t_guests_room (
      room_id,
      user_id
    ) VALUES (
      :P21_REGION,
      v_user_id
    );
  END IF;

  IF :P21_UNIT IS NOT NULL 
     AND v_date_from IS NOT NULL 
     AND v_date_to IS NOT NULL 
  THEN
    INSERT INTO ma_t_imprisonment (
      user_id,
      unit_code,
      prisoner_from,
      prisoner_to
    ) VALUES (
      v_user_id,
      :P21_UNIT,
      v_date_from,
      v_date_to
    );
  END IF;

    INSERT INTO ma_t_user_logs (
        session_id,
        user_id,
        login_type
    ) VALUES (
        :APP_SESSION,
        v_user_id, 
        'y');
    
    IF :ID_PROMO IS NOT NULL THEN
      SELECT count(user_id) INTO v_n FROM ma_t_users WHERE user_id = :ID_PROMO;
      IF v_n = 1 THEN
        INSERT INTO ma_t_promo_recruits (
          user_id_for,
          user_id_who)
        VALUES (
          v_user_id,
          :ID_PROMO);
      END IF;
    END IF;

  :ID_USER := v_user_id;
  :NICK_USER := :P21_NICK;
  :P21_KEY := v_key;
EXCEPTION
  WHEN OTHERS THEN
    apex_error.add_error (
      p_message          => 'Ups. Coś poszło nie tak. Spróbuj ponownie.',
      p_display_location => apex_error.c_inline_in_notification
    );
END;