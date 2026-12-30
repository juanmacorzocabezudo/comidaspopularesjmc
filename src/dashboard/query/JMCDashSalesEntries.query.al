query 53168 "JMC Dash Sales Entries"
{
    Caption = 'Dashboard Sales Entries', Comment = 'ESP="Dashboard movimientos de ventas"';
    QueryType = API;
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';
    EntityName = 'salesEntry';
    EntitySetName = 'salesEntries';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(CustLedgerEntry; "Cust. Ledger Entry")
        {
            DataItemTableFilter = "Document Type" = filter(Invoice | "Credit Memo");

            column(entryNo; "Entry No.")
            {
            }
            column(customerNo; "Customer No.")
            {
            }
            column(customerName; "Customer Name")
            {
            }
            column(salespersonCode; "Salesperson Code")
            {
            }
            column(postingDate; "Posting Date")
            {
            }
            column(documentDate; "Document Date")
            {
            }
            column(dueDate; "Due Date")
            {
            }
            column(documentType; "Document Type")
            {
            }
            column(documentNo; "Document No.")
            {
            }
            column(externalDocumentNo; "External Document No.")
            {
            }
            column(description; Description)
            {
            }
            column(currencyCode; "Currency Code")
            {
            }
            column(salesLcy; "Sales (LCY)")
            {
            }
            column(open; Open)
            {
            }
            column(reversed; Reversed)
            {
            }
            column(businessLineCode; "Global Dimension 1 Code")
            {
            }
            // LINEA is the global dimension 1; the unique key of Dimension Value avoids duplicated rows
            dataitem(BusinessLineValue; "Dimension Value")
            {
                DataItemLink = Code = CustLedgerEntry."Global Dimension 1 Code";
                DataItemTableFilter = "Global Dimension No." = const(1);
                SqlJoinType = LeftOuterJoin;

                column(businessLineName; Name)
                {
                }
                dataitem(DetailedCustLedgEntry; "Detailed Cust. Ledg. Entry")
                {
                    DataItemLink = "Cust. Ledger Entry No." = CustLedgerEntry."Entry No.";
                    SqlJoinType = LeftOuterJoin;

                    column(remainingAmountInclVatLcy; "Amount (LCY)")
                    {
                        Method = Sum;
                    }
                }
            }
        }
    }
}
