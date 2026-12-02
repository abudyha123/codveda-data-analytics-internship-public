// Power Query (M) for the "Customers" table of the churn dashboard.
// Imports data/processed/churn_dashboard_data.csv, sets every column's data type
// and trims stray spaces from the text columns. The query is named Customers.

let
    // 1. Location of churn_dashboard_data.csv (a local copy of data/processed/).
    FilePath = "C:\Projects\codveda-data-analytics-internship\data\processed\churn_dashboard_data.csv",

    Source = Csv.Document(
        File.Contents(FilePath),
        [Delimiter = ",", Columns = 32, Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),

    // 2. Data types, read with the en-US locale so decimals parse the same in any Windows language.
    //    Area Code is text on purpose: it is a label, not a quantity.
    #"Set Data Types" = Table.TransformColumnTypes(
        #"Promoted Headers",
        {
            {"Customer ID", type text}, {"Dataset", type text}, {"State", type text},
            {"State Name", type text}, {"Country", type text}, {"Area Code", type text},
            {"Account Length", Int64.Type}, {"International Plan", type text}, {"Voice Mail Plan", type text},
            {"Voice Mail Messages", Int64.Type},
            {"Day Minutes", type number}, {"Day Calls", Int64.Type}, {"Day Charge", type number},
            {"Eve Minutes", type number}, {"Eve Calls", Int64.Type}, {"Eve Charge", type number},
            {"Night Minutes", type number}, {"Night Calls", Int64.Type}, {"Night Charge", type number},
            {"Intl Minutes", type number}, {"Intl Calls", Int64.Type}, {"Intl Charge", type number},
            {"Total Minutes", type number}, {"Total Calls", Int64.Type}, {"Total Charge", type number},
            {"Customer Service Calls", Int64.Type}, {"Service Calls Group", type text},
            {"Service Calls Risk", type text}, {"Total Charge Band", type text},
            {"Day Minutes Band", type text}, {"Churn Status", type text}, {"Churn Flag", Int64.Type}
        },
        "en-US"
    ),

    // 3. Trim stray spaces from every text column (the same fix as in Level 1 · Task 1).
    TextColumns = {
        "Customer ID", "Dataset", "State", "State Name", "Country", "Area Code",
        "International Plan", "Voice Mail Plan", "Service Calls Group", "Service Calls Risk",
        "Total Charge Band", "Day Minutes Band", "Churn Status"
    },
    #"Trimmed Text" = Table.TransformColumns(
        #"Set Data Types",
        List.Transform(TextColumns, each {_, Text.Trim, type text})
    )
in
    #"Trimmed Text"
