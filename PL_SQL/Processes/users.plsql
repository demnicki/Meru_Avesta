DECLARE
  v_user_id ma_t_users.user_id%TYPE;  
  v_if_work BOOLEAN := false;
BEGIN
  SAVEPOINT a;
  INSERT INTO ma_t_users (
    key,
    lang_code,
    pin,
    name_user,
    desc_user,
    avatar
  ) VALUES (
    dbms_random.string('X', 10),
    nvl(lower(:APP_LANG), 'pl'),
    apex_application.g_x01, -- P2_PIN_1
    apex_application.g_x02, -- P2_NICK
    apex_application.g_x08, -- P2_DESC
    EMPTY_BLOB()
  )
  RETURNING user_id INTO v_user_id;
  COMMIT;
  INSERT INTO ma_t_guests_room (
    room_id,
    user_id
  ) VALUES (
  :P2_REGION,
  v_user_id);
  COMMIT;
  v_if_work := true;
  apex_json.open_object;
  apex_json.write('v_if_work', v_if_work);
  apex_json.write('user_id', v_user_id);
  apex_json.close_object;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO a;
      apex_json.open_object;
      apex_json.write('v_if_work', v_if_work);
      apex_json.close_object;
END;
