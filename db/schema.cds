namespace com.bom;

// ─────────────────────────────────────────────────────────────────────────────
//  Main Entity: BOM Hierarchy Node
// ─────────────────────────────────────────────────────────────────────────────
entity BOMHierarchyNode {

 

  key NodeId : String(20);
  ParentNodeId : String(20);

  parent : Association to BOMHierarchyNode
           on parent.NodeId = ParentNodeId;

  children : Association to many BOMHierarchyNode
             on children.ParentNodeId = NodeId;

  DrilldownState : String(30) default 'leaf';
  DistanceFromRoot : Integer64;
  HierarchyLevel : Integer default 0;

  // ── Identity / Header
  BOMText                      : String(250);
  PlanningVersion              : String(10);
  GraphIcon                    : String(100);
  NodeText                     : String(100);

  // ── Time
  Year                         : String(4);
  Period                       : String(3);

  // ── Organization
  OrganizationUnit             : String(10);
  OrganizationUnitDesc         : String(100);
  ParentOrganizationUnit       : String(10);

  // ── Product
  ProductUnit                  : String(60);
  ProductUnitDesc              : String(100);
  ParentProductUnit            : String(20);
  ParentValuationType          : String(10);

  // ── Classification
  ValuationType                : String(10);
  TransactionType              : String(6);
  BusinessProcess              : String(100);
  ProductHierarchy             : String(20);
  ValuationClass               : String(10);
  MaterialType                 : String(10);

  // ── Quantity
  Quantity                     : Decimal(23, 8);
  QuantityUnit                 : String(5);
  IsLeaf                       : Boolean  default false;

  // ── Lot Size (INTEGER type as required)
  LotSize                      : Integer;

  // ── Currency
  Currency                     : String(5) default 'EUR';

  // ── GVC Variable Cost Columns
  GVC_RawMaterialVar           : Decimal(18, 2) default 0;
  GVC_FreightCustom            : Decimal(18, 2) default 0;
  GVC_ExternalActivity         : Decimal(18, 2) default 0;
  GVC_ProdPersonnelVar         : Decimal(18, 2) default 0;
  GFC_ProdPersonnelFix         : Decimal(18, 2) default 0;
  GVC_MachineCostsVar          : Decimal(18, 2) default 0;
  GFC_MachineCostsFix          : Decimal(18, 2) default 0;
  GVC_OverheadVar              : Decimal(18, 2) default 0;
  GFC_OverheadFix              : Decimal(18, 2) default 0;
  GVCU_SalesReducRolledVar     : Decimal(18, 2) default 0;
  GVC_MiscCosts                : Decimal(18, 2) default 0;
  GFCU_SalesReducRolledFix     : Decimal(18, 2) default 0;
  GVC_BPCoatingV               : Decimal(18, 2) default 0;
  GFC_BPCoatingF               : Decimal(18, 2) default 0;
  GVC_BPFillingV               : Decimal(18, 2) default 0;
  GFC_BPFillingF               : Decimal(18, 2) default 0;
  GVC_BuyBackProfit            : Decimal(18, 2) default 0;

  // ── GVPR Revenue
  GVPR_SalesRevenues           : Decimal(18, 2) default 0;
  GVPR_SalesReductions         : Decimal(18, 2) default 0;
  GVPU_SalesCostsRolledVar     : Decimal(18, 2) default 0;
  GFPU_SalesCostsRolledFix     : Decimal(18, 2) default 0;
  G_ConsolidatedCosts          : Decimal(18, 2) default 0;
  TotalGroupRevenues           : Decimal(18, 2) default 0;
  GroupUPI                     : Decimal(18, 2) default 0;

  // ── HVPR Historical Revenue
  HVPR_SalesRevenues           : Decimal(18, 2) default 0;
  HVPR_SalesReductions         : Decimal(18, 2) default 0;
  HVPU_SalesRedRolledVar       : Decimal(18, 2) default 0;
  HFPU_SalesCostsRolledFix     : Decimal(18, 2) default 0;
  H_TotalCosts                 : Decimal(18, 2) default 0;
  TotalHistRevenues            : Decimal(18, 2) default 0;

  // ── LVC Local Variable Costs
  LVC_RawMaterialVar           : Decimal(18, 2) default 0;
  LVC_FreightCustom            : Decimal(18, 2) default 0;
  LVC_ExternalActivity         : Decimal(18, 2) default 0;
  LVC_ProdPersonnelVar         : Decimal(18, 2) default 0;
  LFC_ProdPersonnelFix         : Decimal(18, 2) default 0;
  LVC_MachineCostsVar          : Decimal(18, 2) default 0;
  LFC_MachineCostsFix          : Decimal(18, 2) default 0;
  LVC_OverheadVar              : Decimal(18, 2) default 0;
  LFC_OverheadFix              : Decimal(18, 2) default 0;
  LVC_MiscCosts                : Decimal(18, 2) default 0;
  LFC_SalesReducRolledFix      : Decimal(18, 2) default 0;
  LVC_BPCoatingV               : Decimal(18, 2) default 0;
  LFC_BPCoatingF               : Decimal(18, 2) default 0;
  LVC_BPFillingV               : Decimal(18, 2) default 0;
  LFC_BPFillingF               : Decimal(18, 2) default 0;
  LVC_BuyBackProfit            : Decimal(18, 2) default 0;

  // ── LVPR Local Revenue
  LVPR_SalesRevenues           : Decimal(18, 2) default 0;
  LVPR_SalesReductions         : Decimal(18, 2) default 0;
  LVPU_SalesRedRolledVar       : Decimal(18, 2) default 0;
  LFPU_SalesCostsRolledFix     : Decimal(18, 2) default 0;
  L_TotalCosts                 : Decimal(18, 2) default 0;
  TotalLocalRevenues           : Decimal(18, 2) default 0;
  LocalUPI                     : Decimal(18, 2) default 0;
}

entity PlanningVersions {
 key PlanningVersion  : String(10);
 Description : String(100);
}

entity Years {
 key Year : Integer;
 PlanningVersion   : String(10);
}

entity Periods {
 key Period : String(3);
 Year       : Integer;
 PlanningVersion     : String(10);
}

entity OrganizationUnits {
 key OrganizationUnit : String(10);
 Description : String(100);
}

entity ProductUnits {
 key ProductUnit  : String(20);
 OrganizationUnit : String(10);
 Description      : String(100);
}

entity ValuationTypes {
 key ValuationType : String(10);
 OrganizationUnit  : String(10);
 ProductUnit       : String(20);
 Description       : String(100);
}

entity TransactionTypes {
 key TransactionType : String(10);
 Description : String(100);
}
