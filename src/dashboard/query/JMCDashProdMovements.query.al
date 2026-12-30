query 53192 "JMC Dash Prod. Movements"
{
    Caption = 'Dashboard Production Movements', Comment = 'ESP="Dashboard salidas y consumos"';
    QueryType = API;
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';
    EntityName = 'productionMovement';
    EntitySetName = 'productionMovements';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(ValueEntry; "Value Entry")
        {
            DataItemTableFilter = "Item Ledger Entry Type" = filter("Assembly Output" | "Assembly Consumption");

            column(postingDate; "Posting Date")
            {
            }
            column(movementType; "Item Ledger Entry Type")
            {
            }
            column(itemNo; "Item No.")
            {
            }
            column(locationCode; "Location Code")
            {
            }
            column(assemblyOrderNo; "Order No.")
            {
            }
            column(businessLineCode; "Global Dimension 1 Code")
            {
            }
            column(quantity; "Item Ledger Entry Quantity")
            {
                Method = Sum;
            }
            column(costAmountActual; "Cost Amount (Actual)")
            {
                Method = Sum;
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
                    // LINEA is the global dimension 1; the unique key of Dimension Value avoids duplicated rows
                    dataitem(BusinessLineValue; "Dimension Value")
                    {
                        DataItemLink = Code = ValueEntry."Global Dimension 1 Code";
                        DataItemTableFilter = "Global Dimension No." = const(1);
                        SqlJoinType = LeftOuterJoin;

                        column(businessLineName; Name)
                        {
                        }
                    }
                }
            }
        }
    }
}
