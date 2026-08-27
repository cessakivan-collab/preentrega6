let
    // 1. Conexión al origen de datos Excel
    Origen = Excel.Workbook(File.Contents("Pipeline_ETL_Dataset.xlsx"), null, true),
    clientes_Sheet = Origen{[Item="clientes",Kind="Sheet"]}[Data],
    #"Encabezados promovidos" = Table.PromoteHeaders(clientes_Sheet, [PromoteAllScalars=true]),

    // 2. Tipificación inicial estricta
    #"Tipo cambiado" = Table.TransformColumnTypes(#"Encabezados promovidos",{
        {"id_cliente", Int64.Type}, 
        {"nombre", type text}, 
        {"email", type text}, 
        {"ciudad", type text}, 
        {"pais", type text}, 
        {"fecha_registro", type date}, 
        {"canal", type text}
    }),

    // 3. Unicidad de Clave Primaria: se eliminan duplicados exclusivamente por id_cliente
    // para garantizar una cardinalidad 1:N sólida en el modelo relacional
    #"Duplicados quitados" = Table.Distinct(#"Tipo cambiado", {"id_cliente"}),

    // 4. Tratamiento de nulos: imputación controlada para evitar pérdida de registros
    #"Ciudad reemplazada" = Table.ReplaceValue(#"Duplicados quitados", null, "Sin Dato", Replacer.ReplaceValue, {"ciudad"}),
    #"Email reemplazado" = Table.ReplaceValue(#"Ciudad reemplazada", null, "sin_email@techstore.com", Replacer.ReplaceValue, {"email"})
in
    #"Email reemplazado"
