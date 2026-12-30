query 53175 "JMC Dash Item Purchases"
{
    Caption = 'Dashboard Item Purchases', Comment = 'ESP="Dashboard compras de productos"';
    QueryType = API;
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';
    EntityName = 'itemPurchase';
    EntitySetName = 'itemPurchases';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(ValueEntry; "Value Entry")
        {
            DataItemTableFilter = "Item Ledger Entry Type" = const(Purchase), "Source Type" = const(Vendor);

            column(postingDate; "Posting Date")
            {
            }
            column(itemNo; "Item No.")
            {
            }
            column(vendorNo; "Source No.")
            {
            }
            column(invoicedQuantity; "Invoiced Quantity")
            {
                Method = Sum;
            }
            column(purchaseAmountActual; "Purchase Amount (Actual)")
            {
                Method = Sum;
            }
            column(costAmountActual; "Cost Amount (Actual)")
            {
                Method = Sum;
            }
            column(businessLineCode; "Global Dimension 1 Code")
            {
            }
            dataitem(Vendor; Vendor)
            {
                DataItemLink = "No." = ValueEntry."Source No.";
                SqlJoinType = LeftOuterJoin;

                column(vendorName; Name)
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
}
