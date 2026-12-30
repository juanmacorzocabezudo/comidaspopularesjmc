query 53202 "JMC Dash Event Receivables"
{
    Caption = 'Dashboard Event Receivables', Comment = 'ESP="Dashboard cobros de eventos"';
    QueryType = API;
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';
    EntityName = 'eventReceivable';
    EntitySetName = 'eventReceivables';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(CustLedgerEntry; "Cust. Ledger Entry")
        {
            DataItemTableFilter = "Document Type" = const(Invoice);

            column(entryNo; "Entry No.")
            {
            }
            column(customerNo; "Customer No.")
            {
            }
            column(customerName; "Customer Name")
            {
            }
            column(postingDate; "Posting Date")
            {
            }
            column(dueDate; "Due Date")
            {
            }
            column(invoiceNo; "Document No.")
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
            // Inner join: only invoices linked to an event
            dataitem(SalesInvoiceHeader; "Sales Invoice Header")
            {
                DataItemLink = "No." = CustLedgerEntry."Document No.";
                DataItemTableFilter = NoEvento = filter(<> '');
                SqlJoinType = InnerJoin;

                column(eventNo; NoEvento)
                {
                }
                dataitem(Evento; Evento)
                {
                    DataItemLink = "Codigo Evento" = SalesInvoiceHeader.NoEvento;
                    SqlJoinType = LeftOuterJoin;

                    column(eventDate; "Fecha Evento")
                    {
                    }
                    column(eventStatus; Estado)
                    {
                    }
                    column(eventDescription; Descripcion)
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
    }
}
