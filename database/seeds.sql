-- =============================================
-- DATOS INICIALES / SEMILLA (SEED DATA)
-- =============================================
USE centro_medico;

-- Las fechas relativas (NOW()) de estos datos se calculan en hora de Argentina (GMT-3), que es la
-- que usa el backend, sin importar en qué zona horaria esté configurado el servidor MySQL.
SET time_zone = '-03:00';

-- 1. Coberturas
INSERT INTO coberturas (nombre_cobertura) VALUES 
('Particular'),
('OSDE'),
('Swiss Medical'),
('Galeno');

-- 2. Especialidades
INSERT INTO especialidades (nombre_especialidad) VALUES 
('Cardiología'),
('Clínica Médica'),
('Dermatología'),
('Pediatría'),
('Traumatología');

-- 3. Consultorios
INSERT INTO consultorios (numero_consultorio, piso) VALUES 
('101', 'Planta Baja'),
('102', 'Planta Baja'),
('201', '1er Piso'),
('202', '1er Piso');

-- 4. Usuarios de prueba
INSERT INTO usuarios (rol_usuario, nombre_usuario, apellido_usuario, dni_usuario, email_usuario, password_hash, telefono_usuario, id_cobertura) VALUES
('paciente',      'Juan',   'García',     '12345678', 'paciente1@test.com',   'scrypt:32768:8:1$YpTksgYT2XI14arx$6639353b1bad077b432b72b59289ecf4a745e2d33ab771cc6e268969829ae1c52892b5a3cb1d2018d506640959145a1703e44a245aab1ce252bc94fb84d51d3b', '1155551234', 1),
('medico',        'Carlos', 'Pérez',      '87654321', 'medico1@test.com', 'scrypt:32768:8:1$JIn3C18qqBOXKsZC$d8e6974f0f16e5f326f9e1f0f12408167041f201bb55b32c4087da21c90ea4be363259fdfb922e2e19ca84baf728cb39fb81b5ca3b545a0979b444314961b9b9', '1155555678', NULL),
('recepcionista', 'Ana',    'López',      '11223344', 'recepcionista@test.com',    'scrypt:32768:8:1$y1noT8CNV2drega1$99cda200edd4941ba7a7c9e0d33cef7aee3c272fdb2847bdad7ce31d0704d5cbd224afb85f8863973447375bdd0d9b32196a92ea681d816a82a29507c287668c', '1155559012', NULL),
('admin',         'María',  'Rodríguez',  '44332211', 'admin@test.com',  'scrypt:32768:8:1$jJoHLfHSdv7U1L9v$df151298820128a2a5188af12ff40464a74403aa2d109cea1fadcd6e45b3ae3eba6945e165d94a2604d86baf45103e6174d2856daaa27d3c74fd320940a6b075', '1155553456', NULL),
('paciente',      'Laura',  'Martínez',   '55667788', 'paciente2@test.com',  'scrypt:32768:8:1$tkiF8Li42Qcb7lcV$fa023dc4c9c041832d029242cf95d7229ccf60f58a043940a546a4b1d159f3ab0280d15e2e85e4dbe5ea5e2683c463b8feee975bc5c7c8fd1543e72c4c63e539', '1155557890', 2),
('medico',        'Jose', 'Gonzalez',     '11335577', 'medico2@test.com', 'scrypt:32768:8:1$I1hcVptpONvQjEJM$957911a2a41e7fd694a81a938d13362df3f7a75c22c7e03905c5523a21d6e15b38644d036c953f3fc52b486fc640f3203477694517407ac8617710f0df6f243c', '1145555678', NULL),
('paciente',      'Pedro',  'Sánchez',    '66778899', 'paciente3@test.com',  'scrypt:32768:8:1$a4vp1JGvlmAGDCZi$48e66629fafa126ce011b364974cbfc34d43fa37e8f642b323cd9c43e57b9dfd165efae4d5098f25dbb69da969a4ed399d1f9d7f32d15b0a371b55d7a19e9137', '1155554321', 4);

-- 5. Médicos de prueba
INSERT INTO medicos (id_usuario, id_especialidad, matricula) VALUES
((SELECT id_usuario FROM usuarios WHERE email_usuario = 'medico1@test.com'), (SELECT id_especialidad FROM especialidades WHERE nombre_especialidad = 'Cardiología'), 'MN-12345'),
((SELECT id_usuario FROM usuarios WHERE email_usuario = 'medico2@test.com'), (SELECT id_especialidad FROM especialidades WHERE nombre_especialidad = 'Dermatología'), 'MN-67890');


-- 6. Turnos de prueba

-- Turno 1: reservado, dentro de la ventana de check-in
INSERT INTO turnos (id_medico, id_paciente, id_consultorio, fecha_hora, estado, token_qr, fecha_hora_checkin)
VALUES (1, 1, 1, DATE_ADD(NOW(), INTERVAL 10 MINUTE), 'reservado', 'qr_valido_123', NULL);

-- Turno 2: reservado, dentro de la ventana de check-in
INSERT INTO turnos (id_medico, id_paciente, id_consultorio, fecha_hora, estado, token_qr, fecha_hora_checkin)
VALUES (2, 5, 2, DATE_ADD(NOW(), INTERVAL 20 MINUTE), 'reservado', 'qr_confirmado_456', NULL);

-- Turno 3: ausente
INSERT INTO turnos (id_medico, id_paciente, id_consultorio, fecha_hora, estado, token_qr, fecha_hora_checkin)
VALUES (1, 1, 1, DATE_ADD(NOW(), INTERVAL -2 HOUR), 'ausente', 'qr_ausente_789', NULL);

-- Turno 4: reservado fuera de ventana 
INSERT INTO turnos (id_medico, id_paciente, id_consultorio, fecha_hora, estado, token_qr, fecha_hora_checkin)
VALUES (1, 5, 1, DATE_ADD(NOW(), INTERVAL 3 HOUR), 'reservado', 'qr_laura_101', NULL);

-- Turnos disponibles de prueba (para probar la reserva), de mañana y pasado en hora de Argentina.
-- Carlos y Jose tienen un turno a las 09:00 de mañana: sirve para probar el solapamiento de horario.
INSERT INTO turnos (id_medico, id_consultorio, fecha_hora, estado) VALUES
(1, 1, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '09:00:00'), 'disponible'),
(1, 1, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '09:30:00'), 'disponible'),
(1, 1, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '10:00:00'), 'disponible'),
(2, 2, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '09:00:00'), 'disponible'),
(2, 2, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '10:30:00'), 'disponible'),
(2, 2, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '11:00:00'), 'disponible');


-- =============================================
-- DATOS EXTRA PARA LA DEMO
-- (se agregan al final para no cambiar los id de los turnos 1 a 10 de arriba)
-- =============================================

-- 7. Médicos nuevos: Pediatría y Traumatología (clave de los dos: Prueba1234)
INSERT INTO usuarios (rol_usuario, nombre_usuario, apellido_usuario, dni_usuario, email_usuario, password_hash, telefono_usuario, id_cobertura) VALUES
('medico', 'Sofía', 'Fernández', '22446688', 'medico3@test.com', 'scrypt:32768:8:1$I1hcVptpONvQjEJM$957911a2a41e7fd694a81a938d13362df3f7a75c22c7e03905c5523a21d6e15b38644d036c953f3fc52b486fc640f3203477694517407ac8617710f0df6f243c', '1155550001', NULL),
('medico', 'Diego', 'Romero',    '33557799', 'medico4@test.com', 'scrypt:32768:8:1$I1hcVptpONvQjEJM$957911a2a41e7fd694a81a938d13362df3f7a75c22c7e03905c5523a21d6e15b38644d036c953f3fc52b486fc640f3203477694517407ac8617710f0df6f243c', '1155550002', NULL);

INSERT INTO medicos (id_usuario, id_especialidad, matricula) VALUES
((SELECT id_usuario FROM usuarios WHERE email_usuario = 'medico3@test.com'), (SELECT id_especialidad FROM especialidades WHERE nombre_especialidad = 'Pediatría'), 'MN-24680'),
((SELECT id_usuario FROM usuarios WHERE email_usuario = 'medico4@test.com'), (SELECT id_especialidad FROM especialidades WHERE nombre_especialidad = 'Traumatología'), 'MN-13579');

-- 8. Agendas de mañana (los turnos disponibles de cada médico salen de estas franjas)
INSERT INTO agendas (id_medico, id_consultorio, agenda_fecha_hora_inicio, agenda_fecha_hora_fin) VALUES
(1, 1, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '10:00:00')),
(2, 2, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '11:00:00')),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-24680'), 3, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '10:00:00'), TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '12:00:00')),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-13579'), 4, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '14:00:00'), TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '16:00:00'));

-- 9. Turnos disponibles de los médicos nuevos
INSERT INTO turnos (id_medico, id_consultorio, fecha_hora, estado) VALUES
((SELECT id_medico FROM medicos WHERE matricula = 'MN-24680'), 3, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '10:00:00'), 'disponible'),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-24680'), 3, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '10:30:00'), 'disponible'),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-24680'), 3, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '10:00:00'), 'disponible'),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-13579'), 4, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '14:00:00'), 'disponible'),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-13579'), 4, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '14:30:00'), 'disponible'),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-13579'), 4, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '15:00:00'), 'disponible');

-- 10. Turnos reservados para los próximos días (se ven en "Mis turnos" con su QR y en la semana del médico)
INSERT INTO turnos (id_medico, id_paciente, id_consultorio, fecha_hora, estado, token_qr) VALUES
(1, (SELECT id_usuario FROM usuarios WHERE email_usuario = 'paciente1@test.com'), 1, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '11:00:00'), 'reservado', 'qr_demo_carlos_01'),
(2, (SELECT id_usuario FROM usuarios WHERE email_usuario = 'paciente3@test.com'), 2, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '12:00:00'), 'reservado', 'qr_demo_jose_02'),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-24680'), (SELECT id_usuario FROM usuarios WHERE email_usuario = 'paciente2@test.com'), 3, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '11:00:00'), 'reservado', 'qr_demo_sofia_03'),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-13579'), (SELECT id_usuario FROM usuarios WHERE email_usuario = 'paciente3@test.com'), 4, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '15:00:00'), 'reservado', 'qr_demo_diego_04');

-- 11. Historial: turnos atendidos (para la pantalla de informes) y uno cancelado
INSERT INTO turnos (id_medico, id_paciente, id_consultorio, fecha_hora, estado, token_qr, fecha_hora_checkin) VALUES
(1, (SELECT id_usuario FROM usuarios WHERE email_usuario = 'paciente1@test.com'),  1, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -1 DAY), '10:00:00'), 'atendido', 'qr_hist_01', TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -1 DAY), '09:55:00')),
(2, (SELECT id_usuario FROM usuarios WHERE email_usuario = 'paciente2@test.com'), 2, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -1 DAY), '11:00:00'), 'atendido', 'qr_hist_02', TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -1 DAY), '10:50:00')),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-24680'), (SELECT id_usuario FROM usuarios WHERE email_usuario = 'paciente3@test.com'), 3, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -2 DAY), '09:00:00'), 'atendido', 'qr_hist_03', TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -2 DAY), '08:50:00')),
((SELECT id_medico FROM medicos WHERE matricula = 'MN-13579'), (SELECT id_usuario FROM usuarios WHERE email_usuario = 'paciente1@test.com'), 4, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -1 DAY), '15:00:00'), 'atendido', 'qr_hist_04', TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -1 DAY), '14:55:00'));

INSERT INTO turnos (id_medico, id_paciente, id_consultorio, fecha_hora, estado, token_qr, fecha_hora_cancelacion) VALUES
(1, (SELECT id_usuario FROM usuarios WHERE email_usuario = 'paciente3@test.com'), 1, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -3 DAY), '14:00:00'), 'cancelado', 'qr_hist_05', TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -4 DAY), '18:00:00'));
