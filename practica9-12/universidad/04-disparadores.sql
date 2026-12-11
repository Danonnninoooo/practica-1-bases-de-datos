BEGIN;
DO $$ BEGIN
 IF current_database() <> 'universidad_disparadores' THEN RAISE EXCEPTION 'Base de datos incorrecta'; END IF;
END $$;
UPDATE grupos g SET inscritos=(SELECT COUNT(*) FROM inscripciones i WHERE i.id_grupo=g.id_grupo);
CREATE OR REPLACE FUNCTION actualizar_inscritos() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
 IF TG_OP='INSERT' THEN
  UPDATE grupos SET inscritos=inscritos+1 WHERE id_grupo=NEW.id_grupo;
  RETURN NEW;
 ELSIF TG_OP='DELETE' THEN
  UPDATE grupos SET inscritos=inscritos-1 WHERE id_grupo=OLD.id_grupo;
  RETURN OLD;
 ELSIF TG_OP='UPDATE' THEN
  IF OLD.id_grupo IS DISTINCT FROM NEW.id_grupo THEN
   UPDATE grupos SET inscritos=inscritos-1 WHERE id_grupo=OLD.id_grupo;
   UPDATE grupos SET inscritos=inscritos+1 WHERE id_grupo=NEW.id_grupo;
  END IF;
  RETURN NEW;
 END IF;
 RETURN NULL;
END $$;
CREATE TRIGGER trg_inscripcion_alta AFTER INSERT ON inscripciones FOR EACH ROW EXECUTE FUNCTION actualizar_inscritos();
CREATE TRIGGER trg_inscripcion_baja AFTER DELETE ON inscripciones FOR EACH ROW EXECUTE FUNCTION actualizar_inscritos();
CREATE TRIGGER trg_inscripcion_cambio AFTER UPDATE OF id_grupo ON inscripciones FOR EACH ROW EXECUTE FUNCTION actualizar_inscritos();
COMMIT;
