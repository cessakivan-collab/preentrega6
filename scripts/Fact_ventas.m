let
    // 1. Conexión a la hoja de transacciones
    Origen = Excel.Workbook(File.Contents("Pipeline_ETL_Dataset.xlsx"), null, true),
    ventas_Sheet = Origen{[Item="ventas",Kind="Sheet"]}[Data],
    #"Encabezados promovidos" = Table.PromoteHeaders(ventas_Sheet, [PromoteAllScalars=true]),

    // 2. Corrección de tipos de datos transaccionales
    #"Tipo cambiado" = Table.TransformColumnTypes(#"Encabezados promovidos",{
        {"id_venta", Int64.Type}, 
        {"fecha_venta", type date}, 
        {"id_cliente", Int64.Type}, 
        {"id_producto", Int64.Type}, 
        {"cantidad", Int64.Type}, 
        {"total_venta", type number}, 
        {"descuento", type number}
    }),

    // 3. Enriquecimiento dimensional: Merge con Dim_Productos para traer atributos descriptivos
    #"Consultas combinadas" = Table.NestedJoin(#"Tipo cambiado", {"id_producto"}, Dim_Productos, {"id_producto"}, "Dim_Productos", JoinKind.LeftOuter),
    
    // 4. Expansión selectiva de nombre y categoría
    #"Se expandió Dim_Productos" = Table.ExpandTableColumn(#"Consultas combinadas", "Dim_Productos", {"nombre_producto", "categoria"}, {"nombre_producto", "categoria"})
in
    #"Se expandió Dim_Productos"
