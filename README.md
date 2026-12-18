# Avance General Educativo

Proyecto interdisciplinario EVA · Unidad Educativa Diez de Enero  
1.º Bachillerato Técnico en Seguridad Informática  
Asignatura eje: Ética, Legislación y Ciudadanía Digital.

## Objetivo
Construir un Entorno Virtual de Aprendizaje accesible desde navegador, adaptable a celular y computadora, con catálogo de 15 asignaturas y seis unidades por asignatura.

## Herramientas previstas
- GitHub: repositorio y control de versiones.
- Supabase: autenticación, base de datos y almacenamiento.
- Vercel Hobby: publicación web.
- ChatGPT: apoyo al diseño y revisión; las decisiones y comprobaciones son responsabilidad del estudiante.

## Estructura actual
- `index.html`: interfaz del campus y catálogo.
- `supabase/schema.sql`: esquema inicial de tablas, roles y políticas Row Level Security.
- 15 asignaturas / 90 unidades listadas en el catálogo.

## Configurar Supabase
1. Abre el proyecto Supabase desde el navegador.
2. Entra a SQL Editor.
3. Abre `supabase/schema.sql` desde GitHub, copia el contenido y ejecútalo en SQL Editor.
4. En Authentication > Providers, configura Email.
5. En Authentication > URL Configuration, agrega la URL del sitio publicado y la URL de redirección.
6. No coloques una clave secreta o service_role en HTML, JavaScript público ni en GitHub. En el navegador solo se puede usar la publishable key y la base debe estar protegida por RLS.
7. Los perfiles se crean con rol inicial estudiante. Los roles docente/administrador deben asignarse de forma segura desde un entorno administrativo; nunca desde un formulario público.

Documentación oficial:
- Auth: https://supabase.com/docs/guides/auth
- JavaScript client: https://supabase.com/docs/reference/javascript/initializing
- Row Level Security: https://supabase.com/docs/guides/database/postgres/row-level-security
- API keys: https://supabase.com/docs/guides/getting-started/api-keys

## Publicar en Vercel Hobby
1. Inicia sesión en Vercel desde el navegador.
2. Selecciona Add New > Project e importa este repositorio de GitHub.
3. Para este sitio HTML estático, selecciona Other si Vercel no detecta framework.
4. Deja Build Command y Output Directory vacíos si el panel lo permite para servir el HTML de la raíz.
5. Pulsa Deploy y espera el resultado.
6. Abre la URL asignada y prueba en móvil y computadora.

Documentación: https://vercel.com/docs/git

## Estado honesto de implementación
La interfaz actual es un prototipo académico de frontend. El formulario de acceso informa que Supabase todavía no está conectado; no debe utilizarse para contraseñas reales. El progreso actual usa almacenamiento local del navegador. Las funciones de autenticación real, recuperación por correo, roles seguros, persistencia multiusuario, entregas de tareas, anuncios internos, estadísticas administrativas y certificados institucionales todavía requieren integración y pruebas con Supabase.

El archivo SQL prepara tablas y controles RLS, pero **crear el esquema no conecta automáticamente el HTML**. La política de preguntas evita exponer las respuestas correctas directamente al navegador; para evaluar de forma segura debe añadirse una función confiable que calcule la nota.

## Lista de comprobación según la guía institucional
- [x] Catálogo de 15 asignaturas y estructura de seis unidades.
- [x] Esquema inicial de datos y roles con RLS.
- [ ] Conectar registro, inicio de sesión y recuperación de contraseña con Supabase Auth.
- [ ] Asignar y comprobar permisos reales de estudiante, docente y administrador.
- [ ] Conectar cursos, módulos y contenidos a la base de datos.
- [ ] Banco de preguntas aleatorias y corrección segura en servidor.
- [ ] Tareas, entregas y retroalimentación docente.
- [ ] Anuncios internos.
- [ ] Panel administrativo con estadísticas reales.
- [ ] Certificados PDF descargables tras cumplir requisitos.
- [ ] Despliegue Vercel publicado y probado.
- [ ] Evidencias: URL, repositorio, capturas, prompts, pruebas y reflexión ética.

## Ética, privacidad y propiedad intelectual
Utilizar cuentas y datos ficticios durante las pruebas. No publicar datos personales, contraseñas, tokens ni claves secretas. Atribuir los recursos educativos externos y respetar sus licencias. Revisar el contenido generado con IA antes de publicarlo.
