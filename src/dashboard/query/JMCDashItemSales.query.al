query 53169 "JMC Dash Item Sales"
{
    Caption = 'Dashboard Item Sales', Comment = 'ESP="Dashboard ventas de productos"';
    QueryType = API;
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';
    EntityName = 'itemSale';
    EntitySetName = 'itemSales';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(ValueEntry; "Value Entry")
        {
            DataItemTableFilter = "Item Ledger Entry Type" = const(Sale), "Source Type" = const(Customer);

            column(postingDate; "Posting Date")
            {
            }
            column(itemNo; "Item No.")
            {
            }
            column(customerNo; "Source No.")
            {
            }
            column(invoicedQuantity; "Invoiced Quantity")
            {
                Method = Sum;
            }
            column(salesAmountActual; "Sales Amount (Actual)")
            {
                Method = Sum;
            }
            column(costAmountActual; "Cost Amount (Actual)")
            {
                Method = Sum;
            }
            dataitem(Customer; Customer)
            {
                DataItemLink = "No." = ValueEntry."Source No.";
                SqlJoinType = LeftOuterJoin;

                column(customerName; Name)
                {
                }
                dataitem(Item; Item)
                {
                    DataItemLink = "No." = ValueEntry."Item No.";
                    SqlJoinType = LeftOuterJoin;

                    column(itemDescription; Description)
                    {
                    }
                    column(itemCategoryCode; "Item Category Code")
                    {
                    }
                    dataitem(ItemCategory; "Item Category")
                    {
                        DataItemLink = Code = Item."Item Category Code";
                        SqlJoinType = LeftOuterJoin;

                        column(itemCategoryName; Description)
                        {
                        }
                    }
                }
            }
        }
    }
}
