/* ============================================================================
   BASE DE DATOS: Rubio-semana9
   Esquema de ONG (Voluntarios, Beneficiarios, Actividades, Donaciones)
   Relaciones y cardinalidades:
     1) voluntarios 1 ────< actividades (responsable opcional)
     2) voluntarios 1 ────< donaciones
     3) actividades M ────< asistencias >──── M beneficiarios
     4) donaciones  M ────< entrega_donaciones >──── M beneficiarios
   ============================================================================ */

-- Crear base de datos y seleccionarla
CREATE DATABASE IF NOT EXISTS `Rubio-semana9`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;
USE `Rubio-semana9`;

/* =========================
   TABLA: voluntarios
   ========================= */
CREATE TABLE IF NOT EXISTS voluntarios (
  id_voluntario INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK interna del voluntario',
  cedula VARCHAR(13) NOT NULL COMMENT 'Documento de identidad (único)',
  nombres VARCHAR(120) NOT NULL COMMENT 'Nombres y apellidos',
  direccion_voluntarios VARCHAR(180) NULL COMMENT 'Dirección',
  telefono_voluntarios  VARCHAR(30)  NULL COMMENT 'Teléfono',
  correo_voluntarios    VARCHAR(120) NULL COMMENT 'Correo (único)',
  PRIMARY KEY (id_voluntario),
  UNIQUE KEY uq_vol_cedula (cedula),
  UNIQUE KEY uq_vol_correo (correo_voluntarios)
) ENGINE=InnoDB COMMENT='Catálogo de voluntarios de la ONG';

/* =========================
   TABLA: beneficiarios
   ========================= */
CREATE TABLE IF NOT EXISTS beneficiarios (
  cedula_ruc VARCHAR(13) NOT NULL COMMENT 'Documento del beneficiario (cédula o RUC)',
  nombres          VARCHAR(120) NOT NULL COMMENT 'Nombre completo',
  fecha_nacimiento DATE NULL COMMENT 'Fecha de nacimiento',
  direccion        VARCHAR(180) NULL COMMENT 'Dirección de contacto',
  telefono         VARCHAR(30)  NULL COMMENT 'Teléfono de contacto',
  correo           VARCHAR(120) NULL COMMENT 'Correo electrónico (único)',
  PRIMARY KEY (cedula_ruc),
  UNIQUE KEY uq_ben_correo (correo)
) ENGINE=InnoDB COMMENT='Beneficiarios de las actividades y donaciones';

/* =========================
   TABLA: actividades
   ========================= */
CREATE TABLE IF NOT EXISTS actividades (
  id_actividad INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK interna de la actividad',
  tipo_act     VARCHAR(80)  NOT NULL COMMENT 'Tipo de actividad',
  fecha        DATE         NOT NULL COMMENT 'Fecha de la actividad',
  lugar        VARCHAR(150) NOT NULL COMMENT 'Lugar de realización',
  cupo_max     INT          NOT NULL COMMENT 'Capacidad máxima',
  id_responsable INT UNSIGNED NULL COMMENT 'Voluntario responsable (FK)',
  PRIMARY KEY (id_actividad),
  KEY idx_act_responsable (id_responsable),
  CONSTRAINT fk_act_responsable
    FOREIGN KEY (id_responsable)
    REFERENCES voluntarios (id_voluntario)
    ON UPDATE CASCADE
    ON DELETE SET NULL
) ENGINE=InnoDB COMMENT='Actividades organizadas por la ONG';

/* =========================
   TABLA: asistencias
   ========================= */
CREATE TABLE IF NOT EXISTS asistencias (
  id_asistencia INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK del registro de asistencia',
  cedula_beneficiario VARCHAR(13) NOT NULL COMMENT 'FK beneficiarios.cedula_ruc',
  id_actividad  INT UNSIGNED NOT NULL COMMENT 'FK actividades.id_actividad',
  presente      TINYINT(1)  NOT NULL DEFAULT 0 COMMENT '1=Presente, 0=Ausente',
  PRIMARY KEY (id_asistencia),
  UNIQUE KEY uq_asistencia (cedula_beneficiario, id_actividad),
  KEY idx_asist_beneficiario (cedula_beneficiario),
  KEY idx_asist_actividad (id_actividad),
  CONSTRAINT fk_asist_benef
    FOREIGN KEY (cedula_beneficiario)
    REFERENCES beneficiarios (cedula_ruc)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_asist_act
    FOREIGN KEY (id_actividad)
    REFERENCES actividades (id_actividad)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB COMMENT='Asistencia de beneficiarios a actividades';

/* =========================
   TABLA: donaciones
   ========================= */
CREATE TABLE IF NOT EXISTS donaciones (
  id_donacion INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK de la donación',
  fecha       DATE        NOT NULL COMMENT 'Fecha de registro',
  tipo_item   VARCHAR(80) NOT NULL COMMENT 'Tipo de bien o recurso',
  descripcion VARCHAR(200) NULL COMMENT 'Descripción',
  cantidad    DECIMAL(12,2) NOT NULL COMMENT 'Cantidad o valor',
  entregado   TINYINT(1)  NOT NULL DEFAULT 0 COMMENT '1=Entregado, 0=No entregado',
  id_voluntario INT UNSIGNED NULL COMMENT 'Voluntario que registra (FK)',
  PRIMARY KEY (id_donacion),
  KEY idx_don_voluntario (id_voluntario),
  CONSTRAINT fk_don_vol
    FOREIGN KEY (id_voluntario)
    REFERENCES voluntarios (id_voluntario)
    ON UPDATE CASCADE
    ON DELETE SET NULL
) ENGINE=InnoDB COMMENT='Donaciones registradas';

/* =========================
   TABLA: entrega_donaciones
   ========================= */
CREATE TABLE IF NOT EXISTS entrega_donaciones (
  id_entrega   INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK de la entrega',
  id_donacion  INT UNSIGNED NOT NULL COMMENT 'FK donaciones.id_donacion',
  cedula_beneficiario VARCHAR(13) NOT NULL COMMENT 'FK beneficiarios.cedula_ruc',
  fecha_entrega DATE NOT NULL COMMENT 'Fecha de entrega',
  PRIMARY KEY (id_entrega),
  UNIQUE KEY uq_entrega (id_donacion, cedula_beneficiario),
  KEY idx_entrega_donacion (id_donacion),
  KEY idx_entrega_beneficiario (cedula_beneficiario),
  CONSTRAINT fk_entrega_don
    FOREIGN KEY (id_donacion)
    REFERENCES donaciones (id_donacion)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_entrega_ben
    FOREIGN KEY (cedula_beneficiario)
    REFERENCES beneficiarios (cedula_ruc)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB COMMENT='Entregas de donaciones a beneficiarios';
