query 53188 "JMC Dash Inventory Stock"
{
    Caption = 'Dashboard Inventory Stock', Comment = 'ESP="Dashboard existencias"';
    QueryType = API;
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';
    EntityName = 'inventoryStockEntry';
    EntitySetName = 'inventoryStock';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(ItemLedgerEntry; "Item Ledger Entry")
        {
            DataItemTableFilter = Open = const(true);

            column(itemNo; "Item No.")
            {
            }
            column(locationCode; "Location Code")
            {
            }
            column(businessLineCode; "Global Dimension 1 Code")
            {
            }
            column(stockQuantity; "Remaining Quantity")
            {
                Method = Sum;
            }
            dataitem(Item; Item)
            {
                DataItemLink = "No." = ItemLedgerEntry."Item No.";
                SqlJoinType = LeftOuterJoin;

                column(itemDescription; Description)
                {
                }
                column(itemCategoryCode; "Item Category Code")
                {
                }
                column(baseUnitOfMeasure; "Base Unit of Measure")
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
                        DataItemLink = Code = ItemLedgerEntry."Global Dimension 1 Code";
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
