import psycopg
from datetime import datetime, date


# ==========================================
# 1. CONEXION A POSTGRESQL
# ==========================================

def conectar():
    return psycopg.connect(
        dbname="Sistema de Renta de Vehiculos 3B",
        user="postgres",
        password="Postgres2026",
        host="localhost",
        port=5432
    )


# ==========================================
# 2. MOSTRAR VEHICULOS DISPONIBLES
# ==========================================

def mostrar_vehiculos_disponibles():
    try:
        with conectar() as conexion:
            with conexion.cursor() as cur:

                cur.execute("""
                    SELECT id_vehiculo, marca, modelo, anio,
                           placas, precio_diario
                    FROM vehiculos
                    WHERE disponibilidad = %s
                    ORDER BY id_vehiculo;
                """, ("Disponible",))

                vehiculos = cur.fetchall()

                print("\n--- VEHICULOS DISPONIBLES ---")

                if not vehiculos:
                    print("No hay vehiculos disponibles.")
                    return

                for v in vehiculos:
                    print(
                        f"ID: {v[0]} | {v[1]} {v[2]} | "
                        f"Año: {v[3]} | Placas: {v[4]} | "
                        f"Precio: ${v[5]:.2f}"
                    )

    except psycopg.Error as e:
        print("Error de PostgreSQL:", e)


# ==========================================
# 3. MOSTRAR CATALOGO DE CLIENTES
# ==========================================

def mostrar_clientes():
    try:
        with conectar() as conexion:
            with conexion.cursor() as cur:

                cur.execute("""
                    SELECT id_cliente, nombre, correo, telefono
                    FROM clientes
                    ORDER BY id_cliente;
                """)

                clientes = cur.fetchall()

                print("\n--- CATALOGO DE CLIENTES ---")

                if not clientes:
                    print("No hay clientes registrados.")
                    return

                for c in clientes:
                    print(
                        f"ID: {c[0]} | {c[1]} | "
                        f"{c[2]} | {c[3]}"
                    )

    except psycopg.Error as e:
        print("Error de PostgreSQL:", e)


# ==========================================
# 4. REGISTRAR UNA NUEVA RESERVACION
# ==========================================

def registrar_reservacion():

    try:
        print("\n--- REGISTRAR NUEVA RESERVACION ---")

        id_cliente = int(input("ID del cliente: "))
        id_vehiculo = int(input("ID del vehiculo: "))

        fecha_inicio = datetime.strptime(
            input("Fecha de inicio (AAAA-MM-DD): "),
            "%Y-%m-%d"
        ).date()

        fecha_devolucion = datetime.strptime(
            input("Fecha de devolucion (AAAA-MM-DD): "),
            "%Y-%m-%d"
        ).date()

        # Validar fechas

        if fecha_devolucion < fecha_inicio:
            print("Error: la fecha de devolucion no puede ser anterior al inicio.")
            return

        with conectar() as conexion:
            with conexion.cursor() as cur:

                # Verificar cliente

                cur.execute("""
                    SELECT id_cliente
                    FROM clientes
                    WHERE id_cliente = %s;
                """, (id_cliente,))

                cliente = cur.fetchone()

                if cliente is None:
                    print("Error: el cliente no existe.")
                    return

                # Verificar vehiculo y disponibilidad

                cur.execute("""
                    SELECT precio_diario, disponibilidad
                    FROM vehiculos
                    WHERE id_vehiculo = %s;
                """, (id_vehiculo,))

                vehiculo = cur.fetchone()

                if vehiculo is None:
                    print("Error: el vehiculo no existe.")
                    return

                if vehiculo[1] != "Disponible":
                    print("Error: el vehiculo no esta disponible.")
                    return

                precio_diario = vehiculo[0]

                # Insertar reservacion

                cur.execute("""
                    INSERT INTO reservaciones
                    (id_cliente, fecha_inicio,
                     fecha_devolucion, fecha_registro)
                    VALUES (%s, %s, %s, CURRENT_DATE)
                    RETURNING id_reservacion;
                """, (
                    id_cliente,
                    fecha_inicio,
                    fecha_devolucion
                ))

                id_reservacion = cur.fetchone()[0]

                # Insertar detalle de reservacion

                cur.execute("""
                    INSERT INTO detalle_reservacion
                    (id_reservacion, id_vehiculo, precio_acordado)
                    VALUES (%s, %s, %s);
                """, (
                    id_reservacion,
                    id_vehiculo,
                    precio_diario
                ))

        # Confirmacion

        print("\n¡RESERVACION REGISTRADA EXITOSAMENTE!")
        print("Numero de reservacion:", id_reservacion)
        print("ID del cliente:", id_cliente)
        print("ID del vehiculo:", id_vehiculo)
        print("Precio acordado por dia: $", precio_diario)

    except ValueError:
        print("Error: introduce IDs numericos y fechas validas (AAAA-MM-DD).")

    except psycopg.Error as e:
        print("Error de PostgreSQL:", e)

    except Exception as e:
        print("Error inesperado:", e)


# ==========================================
# 5. BUSCAR RESERVACIONES POR CLIENTE
# ==========================================

def buscar_reservaciones_cliente():

    try:
        nombre = input(
            "\nEscribe el nombre completo o una parte del nombre: "
        ).strip()

        if not nombre:
            print("Debes introducir un nombre.")
            return

        with conectar() as conexion:
            with conexion.cursor() as cur:

                cur.execute("""
                    SELECT
                        r.id_reservacion,
                        c.nombre,
                        r.fecha_inicio,
                        r.fecha_devolucion,
                        r.estado,
                        v.marca,
                        v.modelo
                    FROM reservaciones r
                    INNER JOIN clientes c
                        ON r.id_cliente = c.id_cliente
                    INNER JOIN detalle_reservacion d
                        ON r.id_reservacion = d.id_reservacion
                    INNER JOIN vehiculos v
                        ON d.id_vehiculo = v.id_vehiculo
                    WHERE c.nombre ILIKE %s
                    ORDER BY r.id_reservacion;
                """, (f"%{nombre}%",))

                reservaciones = cur.fetchall()

                print("\n--- RESULTADOS DE BUSQUEDA ---")

                if not reservaciones:
                    print("No se encontraron reservaciones.")
                    return

                for r in reservaciones:
                    print("--------------------------------")
                    print("Reservacion:", r[0])
                    print("Cliente:", r[1])
                    print("Fecha de inicio:", r[2])
                    print("Fecha de devolucion:", r[3])
                    print("Estado:", r[4])
                    print("Vehiculo:", r[5], r[6])

    except psycopg.Error as e:
        print("Error de PostgreSQL:", e)


# ==========================================
# 6. CONSULTAR DETALLE DE RESERVACION
# ==========================================

def consultar_detalle_reservacion():

    try:
        id_reservacion = int(
            input("\nIntroduce el ID de la reservacion: ")
        )

        with conectar() as conexion:
            with conexion.cursor() as cur:

                cur.execute("""
                    SELECT
                        r.id_reservacion,
                        c.nombre,
                        v.marca,
                        v.modelo,
                        r.fecha_inicio,
                        r.fecha_devolucion,
                        r.estado,
                        d.precio_acordado,
                        (r.fecha_devolucion - r.fecha_inicio)
                            AS dias_renta,
                        (r.fecha_devolucion - r.fecha_inicio)
                            * d.precio_acordado AS importe_estimado
                    FROM reservaciones r
                    INNER JOIN clientes c
                        ON r.id_cliente = c.id_cliente
                    INNER JOIN detalle_reservacion d
                        ON r.id_reservacion = d.id_reservacion
                    INNER JOIN vehiculos v
                        ON d.id_vehiculo = v.id_vehiculo
                    WHERE r.id_reservacion = %s;
                """, (id_reservacion,))

                detalles = cur.fetchall()

                if not detalles:
                    print("Error: la reservacion no existe.")
                    return

                print("\n--- DETALLE DE RESERVACION ---")

                for d in detalles:
                    print("--------------------------------")
                    print("Numero de reservacion:", d[0])
                    print("Cliente:", d[1])
                    print("Vehiculo:", d[2], d[3])
                    print("Fecha de inicio:", d[4])
                    print("Fecha de devolucion:", d[5])
                    print("Estado:", d[6])
                    print("Precio por dia: $", d[7])
                    print("Dias de renta:", d[8])
                    print("Importe estimado: $", d[9])

    except ValueError:
        print("Error: introduce un ID numerico.")

    except psycopg.Error as e:
        print("Error de PostgreSQL:", e)


# ==========================================
# 7. MENU PRINCIPAL
# ==========================================

def menu_principal():

    while True:

        print("\n================================")
        print(" SISTEMA DE RENTA DE VEHICULOS")
        print("================================")
        print("1. Mostrar vehiculos disponibles")
        print("2. Mostrar catalogo de clientes")
        print("3. Registrar una reservacion nueva")
        print("4. Buscar reservaciones por cliente")
        print("5. Consultar detalle de una reservacion")
        print("6. Salir")
        print("================================")

        opcion = input("Selecciona una opcion: ").strip()

        if opcion == "1":
            mostrar_vehiculos_disponibles()

        elif opcion == "2":
            mostrar_clientes()

        elif opcion == "3":
            registrar_reservacion()

        elif opcion == "4":
            buscar_reservaciones_cliente()

        elif opcion == "5":
            consultar_detalle_reservacion()

        elif opcion == "6":
            print("\nGracias por utilizar el sistema.")
            print("Programa finalizado.")
            break

        else:
            print("Opcion incorrecta. Intenta nuevamente.")


# ==========================================
# 8. EJECUTAR PROGRAMA
# ==========================================

if __name__ == "__main__":
    menu_principal()